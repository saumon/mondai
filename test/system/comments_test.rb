require "application_system_test_case"

# Covers "Publication sans rechargement de page" in `problem-discussion` in a
# real browser. Fixtures: on `heating`, carol comments, bob_2 replies, then
# one replies to bob_2 (third level).
class CommentsTest < ApplicationSystemTestCase
  include ActionView::RecordIdentifier

  setup do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"
  end

  def assert_same_page_and_scroll(scroll)
    assert page.evaluate_script("window.stillTheSamePage"), "the page was reloaded"
    assert_operator page.evaluate_script("window.scrollY"), :>=, scroll - 1, "the page scrolled back up"
  end

  test "a comment then a fourth level reply are published without reloading the page" do
    third = Comment.create!(problem: problems(:heating), user: users(:two), parent: comments(:heating_author_reply),
                            body: "Le technicien passe jeudi.")
    visit problem_path(problems(:heating), anchor: "discussion")
    page.execute_script("window.stillTheSamePage = true")
    scroll = page.evaluate_script("window.scrollY")
    assert_operator scroll, :>, 0

    within "##{dom_id(problems(:heating), :comment_form)}" do
      fill_in "Votre commentaire", with: "Au 1er étage aussi.\nDepuis lundi."
      click_on "Commenter"
    end

    assert_selector "[role=status]", text: "Commentaire publié."
    assert_selector "##{dom_id(problems(:heating), :comments)} > li:last-child .comment__body", text: "Au 1er étage aussi."
    assert_selector ".discussion__count", exact_text: "5 commentaires"
    assert_field "Votre commentaire", with: ""
    assert_same_page_and_scroll scroll

    within "##{dom_id(third)} > .comment__card" do
      find("summary", text: "Répondre").click
      fill_in "Votre réponse à bob_2", with: "Merci pour l'info."
      click_on "Répondre", class: "button"
    end

    within "##{dom_id(third, :replies)}" do
      assert_selector ".comment__context", text: "en réponse à bob_2"
      assert_selector ".comment__body", text: "Merci pour l'info."
    end
    assert_selector "##{dom_id(third, :reply)}:not([open])"
    assert_selector ".discussion__count", exact_text: "6 commentaires"
    assert page.evaluate_script("window.stillTheSamePage"), "the page was reloaded"
  end

  test "an empty comment is refused by the browser before being sent" do
    visit problem_path(problems(:vpn))

    click_on "Commenter"

    assert_selector ".discussion__empty"
    assert_equal 0, problems(:vpn).comments.count
  end
end
