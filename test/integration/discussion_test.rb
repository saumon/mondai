require "test_helper"

# Covers how `problem-discussion` shows a thread on the problem page.
# Fixtures: on `heating` (anonymous, by one), carol comments, bob_2 replies,
# then one replies to bob_2. `vpn` (signed, by two) has no comment.
class DiscussionTest < ActionDispatch::IntegrationTest
  include ActionView::RecordIdentifier

  setup { sign_in_as users(:three) }

  def reply_chain(problem, from:, levels:, author: users(:three))
    (1..levels).reduce(from) do |parent, level|
      Comment.create!(problem:, user: author, parent:, body: "Réponse #{level}", created_at: (10 - level).minutes.ago)
    end
  end

  test "the problem page has a Discussion section with the count and the form" do
    get problem_path(problems(:heating))

    assert_select "section#discussion" do
      assert_select "h2", "Discussion"
      assert_select ".discussion__count", "3 commentaires"
      assert_select "form[id=?][action=?]", dom_id(problems(:heating), :comment_form), problem_comments_path(problems(:heating)) do
        assert_select "textarea[name=?][required][maxlength='2000']", "comment[body]"
        assert_select ".form__hint", /Votre commentaire sera signé de votre pseudo\./
      end
    end
  end

  test "replies are shown under their parent, oldest first" do
    root = comments(:heating_root)
    later = Comment.create!(problem: problems(:heating), user: users(:three), parent: root, body: "Plus tard.")

    get problem_path(problems(:heating))

    assert_select "##{dom_id(root, :replies)} > li" do |items|
      assert_equal [ dom_id(comments(:heating_reply)), dom_id(later) ], items.map { it["id"] }
    end
    assert_select "##{dom_id(comments(:heating_reply), :replies)} > li##{dom_id(comments(:heating_author_reply))}"
  end

  test "root comments are listed oldest first" do
    newer = Comment.create!(problem: problems(:heating), user: users(:two), body: "Nouveau fil.")

    get problem_path(problems(:heating))

    assert_select "##{dom_id(problems(:heating), :comments)} > li" do |items|
      assert_equal [ dom_id(comments(:heating_root)), dom_id(newer) ], items.map { it["id"] }
    end
  end

  test "each comment shows its author's pseudo and its date in Paris time, never an e-mail" do
    comment = comments(:heating_root)
    comment.update_columns(created_at: Time.utc(2026, 12, 1, 13, 5))

    get problem_path(problems(:heating))

    assert_select "##{dom_id(comment)} .comment__meta" do
      assert_select ".comment__author", "carol"
      assert_select "time[datetime=?]", "2026-12-01T14:05:00+01:00", text: "1 déc. 2026 à 14:05"
    end
    assert_no_match(/@example\.com/, response.body)
  end

  test "a comment is plain text and keeps its line breaks" do
    Comment.create!(problem: problems(:vpn), user: users(:three), body: "<b>Gras</b>\nDeuxième ligne")

    get problem_path(problems(:vpn))

    assert_select ".comment__body b", count: 0
    assert_equal "<b>Gras</b>\nDeuxième ligne", css_select(".comment__body").first.text
    assert_includes response.body, "&lt;b&gt;Gras"
  end

  test "the author of a signed problem is marked, nobody else" do
    author_comment = Comment.create!(problem: problems(:vpn), user: users(:two), body: "Merci pour vos retours.")
    other = Comment.create!(problem: problems(:vpn), user: users(:three), parent: author_comment, body: "De rien.")

    get problem_path(problems(:vpn))

    assert_select "##{dom_id(author_comment)} > .comment__card .comment__badge", "Auteur"
    assert_select "##{dom_id(other)} > .comment__card .comment__badge", count: 0
  end

  test "the author of an anonymous problem is reminded that commenting keeps it anonymous" do
    sign_in_as users(:one)
    get problem_path(problems(:heating))
    assert_select "##{dom_id(problems(:heating), :comment_form)} .form__hint", /ne révèle pas que vous en êtes l'auteur/

    sign_in_as users(:three)
    get problem_path(problems(:heating))
    assert_no_match(/ne révèle pas que vous en êtes l'auteur/, response.body)
  end

  test "every comment can be answered from a closed reply form" do
    get problem_path(problems(:heating))

    assert_select "details.comment__reply:not([open])", count: 3
    assert_select "##{dom_id(comments(:heating_root), :reply)}" do
      assert_select "summary", "Répondre"
      assert_select "input[type=hidden][name=?][value=?]", "comment[parent_id]", comments(:heating_root).id.to_s
      assert_select "label", "Votre réponse à carol"
    end
  end

  test "a third level reply does not say what it answers, a fourth level one does" do
    third = comments(:heating_author_reply).then { reply_chain(problems(:heating), from: it, levels: 1, author: users(:two)) }
    fourth = Comment.create!(problem: problems(:heating), user: users(:three), parent: third, body: "Quatrième niveau.")

    get problem_path(problems(:heating))

    assert_equal [ 3, 4 ], [ third.depth, fourth.depth ]
    assert_select "##{dom_id(third)} > .comment__card .comment__context", count: 0
    assert_select "##{dom_id(fourth)} > .comment__card .comment__context", "en réponse à bob_2"
  end

  test "a thread can go as deep as its users want" do
    deepest = reply_chain(problems(:vpn), from: nil, levels: 7)

    get problem_path(problems(:vpn))

    assert_equal 6, deepest.depth
    assert_select ".discussion__count", "7 commentaires"
    assert_select "##{dom_id(deepest)} .comment__context", "en réponse à carol"
  end

  test "in both lists, a problem with a thread shows a bubble leading to it, others none" do
    [ problems_path, problems_path(sort: "recent") ].each do |path|
      get path

      assert_select ".problem-item", text: /Chauffage en panne/ do
        assert_select "a.comments-bubble[href=?][aria-label=?]", problem_path(problems(:heating), anchor: "discussion"),
                      "3 commentaires", text: "3" do
          assert_select "svg[aria-hidden=true]"
        end
      end
      assert_select ".problem-item", text: /VPN trop lent/ do
        assert_select ".comments-bubble", count: 0
      end
    end
  end

  test "a single comment is announced in the singular" do
    Comment.create!(problem: problems(:vpn), user: users(:three), body: "Premier !")

    get problems_path

    assert_select "a.comments-bubble[aria-label=?]", "1 commentaire"
  end

  test "without comments, the section says the discussion has not started" do
    get problem_path(problems(:vpn))

    assert_select ".discussion__count", "Aucun commentaire"
    assert_select ".discussion__empty", /Aucune discussion n'a encore commencé/
    assert_select "##{dom_id(problems(:vpn), :comments)} li", count: 0
  end
end
