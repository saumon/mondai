require "application_system_test_case"

# Covers "Aide à la saisie d'un problème" in `problems` in a real browser.
class ProblemFormTest < ApplicationSystemTestCase
  setup do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"
    click_on "Dénoncer un problème"
    assert_selector "h1", text: "Dénoncer un problème"
  end

  test "the counters follow what is typed" do
    fill_in "Titre", with: "Wifi instable"
    assert_selector "#title_count", exact_text: "13 / 120"

    fill_in "Titre", with: "Wifi coupé!"
    assert_selector "#title_count", exact_text: "11 / 120"

    fill_in "Description", with: "Il coupe sans arrêt."
    assert_selector "#description_count", exact_text: "20 / 5000"
  end

  test "the preview shows the title, the category and the author as others will see them" do
    within(".preview") do
      assert_text "Le titre de votre problème"
      assert_text "par Un salarié, aujourd'hui"
    end

    fill_in "Titre", with: "Wifi instable"
    choose "Moyens et outils"
    within(".preview") do
      assert_selector ".preview__title", exact_text: "Wifi instable"
      assert_selector ".problem-meta__category", exact_text: "Moyens et outils"
    end

    choose "Signer de mon pseudo"
    within(".preview") { assert_text "par #{users(:three).pseudo}, aujourd'hui" }

    choose "Publier anonymement"
    within(".preview") { assert_text "par Un salarié, aujourd'hui" }
  end
end
