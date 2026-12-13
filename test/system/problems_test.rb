require "application_system_test_case"

# Covers the main journey of `problems` and `problem-voting` in a real browser.
# Each step waits for content rendered by the next page, not only for the URL.
class ProblemsTest < ApplicationSystemTestCase
  def sign_in(user)
    visit new_session_path
    fill_in "Adresse e-mail", with: user.email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"
  end

  def item(title)
    find(".problem-item", text: title)
  end

  test "publish anonymously, find it in my space, get voted up and climb the top" do
    sign_in users(:three)

    click_on "Dénoncer un problème"
    assert_selector "h1", text: "Dénoncer un problème"
    fill_in "Titre", with: "Ascenseur en panne"
    choose "Locaux et environnement de travail"
    fill_in "Description", with: "L'ascenseur du bâtiment A est en panne depuis lundi."
    assert_checked_field "Publier anonymement", visible: :all
    click_on "Publier"

    assert_selector "h1", text: "Ascenseur en panne"
    assert_text "Votre problème a été publié."
    assert_text "Vous (publié anonymement)"
    assert_no_selector ".vote__button"

    click_on "Mon espace"
    assert_selector "h1", text: "Mon espace"
    assert_selector ".problem-item__title", text: "Ascenseur en panne"

    click_on "Se déconnecter"
    assert_selector "h1", text: "Mondai"

    # Another user: the new problem starts at 0, below `heating` (+1).
    sign_in users(:two)
    titles = all(".problem-item__title").map(&:text)
    assert_operator titles.index("Chauffage en panne au bâtiment B"), :<, titles.index("Ascenseur en panne")
    within(item("Ascenseur en panne")) { assert_text "Un salarié" }
    assert_no_text "carol"

    within(item("Ascenseur en panne")) { click_on "Soutenir ce problème" }
    within(item("Ascenseur en panne")) do
      assert_selector ".vote__button--up.vote__button--active"
      assert_selector ".vote__score", text: "1"
      assert_text "1 pour, 0 contre"
    end

    # The vote does not reload the page: the order changes on the next visit.
    # Equal scores (+1): the most recent problem now comes first.
    visit problems_path
    assert_selector "h1", text: "Top des problèmes"
    titles = all(".problem-item__title").map(&:text)
    assert_operator titles.index("Ascenseur en panne"), :<, titles.index("Chauffage en panne au bâtiment B")

    within(item("Ascenseur en panne")) { click_on "Retirer mon vote" }
    within(item("Ascenseur en panne")) do
      assert_no_selector ".vote__button--active"
      assert_selector ".vote__score", text: "0"
    end
  end

  test "the recent tab lists the newest problem first" do
    sign_in users(:three)

    click_on "Récents", match: :first
    assert_selector "h1", text: "Problèmes récents"

    assert_equal [ "VPN trop lent le matin", "Chauffage en panne au bâtiment B" ], all(".problem-item__title").map(&:text)
  end
end
