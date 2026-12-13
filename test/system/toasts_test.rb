require "application_system_test_case"

# Confirmation messages appear as toasts and hide themselves after a while.
class ToastsTest < ApplicationSystemTestCase
  test "the publication message appears, then hides itself" do
    visit new_session_path
    fill_in "Adresse e-mail", with: users(:three).email_address
    fill_in "Mot de passe", with: "password"
    click_on "Se connecter"
    assert_selector "h1", text: "Top des problèmes"

    click_on "Dénoncer un problème"
    fill_in "Titre", with: "Imprimante bloquée"
    choose "Moyens et outils"
    fill_in "Description", with: "L'imprimante du deuxième étage bloque chaque matin."
    click_on "Publier"

    assert_selector "[role=status]", text: "Votre problème a été publié."
    assert_no_text "Votre problème a été publié.", wait: 8
    assert_selector "h1", text: "Imprimante bloquée"
  end
end
