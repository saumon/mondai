require "test_helper"

# Covers the "Publication anonyme ou signée" requirement of `problems`.
# `heating` is published anonymously by Alice (users(:one)).
class ProblemAnonymityTest < ActionDispatch::IntegrationTest
  test "another user sees 'Un salarié' and nothing about the author of an anonymous problem" do
    sign_in_as users(:two)

    [ problems_path, problems_path(sort: "recent"), problem_path(problems(:heating)) ].each do |path|
      get path

      assert_select ".problem-item, .problem-detail", text: /Chauffage en panne/ do
        assert_select ".problem-meta__author", "Un salarié"
      end
      # Alice's own signed reply in the thread (with its reply form) is the only
      # place her pseudo may appear.
      document = Nokogiri::HTML(response.body)
      document.css(".comment__card").each { |card| card.remove if card.at_css(".comment__author").text == "Alice" }
      assert_no_match(/Alice/i, document.to_html, "pseudo leaked on #{path}")
      assert_no_match(/one@example\.com/, response.body, "email leaked on #{path}")
    end
  end

  test "the anonymous author's comment is signed but never marked as the problem's author" do
    sign_in_as users(:two)

    get problem_path(problems(:heating))

    assert_select "##{ActionView::RecordIdentifier.dom_id(comments(:heating_author_reply))}" do
      assert_select ".comment__author", "Alice"
      assert_select ".comment__badge", count: 0
    end
    assert_select ".comment__badge", count: 0
  end

  test "a signed problem shows the author's pseudo, never the email" do
    sign_in_as users(:one)

    get problem_path(problems(:vpn))

    assert_select ".problem-meta__author", "bob_2"
    assert_no_match(/two@example\.com/, response.body)
  end

  test "the author sees 'Vous' and whether the problem was published anonymously" do
    sign_in_as users(:one)

    get problem_path(problems(:heating))
    assert_select ".problem-meta__author", "Vous (publié anonymement)"

    sign_in_as users(:two)
    get problem_path(problems(:vpn))
    assert_select ".problem-meta__author", "Vous"
  end

  test "publishing with the anonymous option unchecked signs the problem" do
    sign_in_as users(:three)

    post problems_path, params: { problem: { title: "Parking plein", description: "Plus aucune place libre le matin.",
                                             category: "premises", anonymous: "0" } }

    assert_not Problem.last.anonymous?
    sign_in_as users(:two)
    get problem_path(Problem.last)
    assert_select ".problem-meta__author", "carol"
  end

  test "publishing with the anonymous option checked keeps the problem anonymous" do
    sign_in_as users(:three)

    post problems_path, params: { problem: { title: "Parking plein", description: "Plus aucune place libre le matin.",
                                             category: "premises", anonymous: "1" } }

    assert Problem.last.anonymous?
  end
end
