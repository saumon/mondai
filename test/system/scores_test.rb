require "application_system_test_case"

# Scores count up when the page is shown and always end on their real value.
# System tests run with reduced motion (see ApplicationSystemTestCase), which
# covers "Réduction des animations" in `visual-identity`.
class ScoresTest < ApplicationSystemTestCase
  test "scores end on their real value" do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"

    within(find(".problem-item", text: "Chauffage en panne au bâtiment B")) do
      assert_selector ".vote__score", exact_text: "1"
    end
    within(find(".problem-item", text: "VPN trop lent le matin")) do
      assert_selector ".vote__score", exact_text: "-1"
    end
  end

  test "with reduced motion nothing is animated and scores are final at once" do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"

    assert page.evaluate_script("matchMedia('(prefers-reduced-motion: reduce)').matches")
    running = page.evaluate_script("document.getAnimations().length")
    assert_equal 0, running, "no animation should run with reduced motion"
    assert_equal [ "1", "-1" ], all(".vote__score", wait: 0).map(&:text)

    within(find(".problem-item", text: "Chauffage en panne au bâtiment B")) { click_on "Soutenir ce problème" }
    assert_selector "[role=status]", text: "Sceau apposé"
    assert_equal 0, page.evaluate_script("document.getAnimations().length")
  end
end
