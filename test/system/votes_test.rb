require "application_system_test_case"

# Covers "Vote sans rechargement de page" in `problem-voting` in a real browser.
class VotesTest < ApplicationSystemTestCase
  def item(title)
    find(".problem-item", text: title)
  end

  setup do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"
  end

  test "voting updates the problem in place, confirms it and keeps the focus" do
    page.execute_script("window.stillTheSamePage = true")

    within(item("Chauffage en panne au bâtiment B")) do
      click_on "Soutenir ce problème"

      assert_selector ".vote__button--up.vote__button--active[aria-pressed=true]"
      assert_selector ".vote__score", exact_text: "2"
      assert_text "2 pour, 0 contre"
    end
    assert_selector "[role=status]", text: "Sceau apposé : vous soutenez ce problème."
    assert page.evaluate_script("window.stillTheSamePage"), "the page was reloaded"
    assert_equal "Soutenir ce problème", page.evaluate_script("document.activeElement.getAttribute('aria-label')")

    within(item("Chauffage en panne au bâtiment B")) do
      click_on "Contester ce problème"

      assert_selector ".vote__button--down.vote__button--active"
      assert_selector ".vote__score", exact_text: "0"
      assert_text "1 pour, 1 contre"
    end
    assert_selector "[role=status]", text: "Contestation enregistrée."

    within(item("Chauffage en panne au bâtiment B")) do
      click_on "Retirer mon vote"

      assert_no_selector ".vote__button--active"
      assert_selector ".vote__score", exact_text: "1"
    end
    assert_selector "[role=status]", text: "Vote retiré."
    assert page.evaluate_script("window.stillTheSamePage"), "the page was reloaded"
  end
end
