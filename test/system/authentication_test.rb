require "application_system_test_case"

# Covers the full journey of the `authentication` spec in a real browser.
#
# Each step waits for content rendered by the next page, not only for the URL:
# the URL changes before the page is displayed, and a test ending there lets the
# next one start while the browser is still navigating.
class AuthenticationTest < ApplicationSystemTestCase
  PASSWORD = "a-long-enough-password"

  def sign_in(email_address, password)
    fill_in "Adresse e-mail", with: email_address
    fill_in "Mot de passe", with: password
    click_on "Se connecter"
  end

  test "a visitor signs up, signs out, then signs in again" do
    visit root_path
    click_on "S'inscrire"

    assert_selector "h1", text: "Inscription"
    assert_current_path sign_up_path
    fill_in "Pseudo", with: "alice_01"
    fill_in "Adresse e-mail", with: "alice@example.com"
    fill_in "Mot de passe", with: PASSWORD
    fill_in "Confirmation du mot de passe", with: PASSWORD
    click_on "Créer mon compte"

    assert_selector "h1", text: "Top des problèmes"
    assert_current_path problems_path

    click_on "Se déconnecter"

    assert_selector "h1", text: "Mondai"
    assert_current_path root_path
    assert_link "Se connecter"

    click_on "Se connecter"
    assert_selector "h1", text: "Connexion"
    assert_current_path new_session_path
    sign_in "alice@example.com", PASSWORD

    assert_selector "h1", text: "Top des problèmes"
    assert_current_path problems_path
  end

  test "a signed-in user going to the root lands on the problems" do
    visit new_session_path
    sign_in users(:one).email_address, "password"
    assert_selector "h1", text: "Top des problèmes"

    visit root_path

    assert_selector "h1", text: "Top des problèmes"
    assert_current_path problems_path
  end

  test "a visitor asking for the space is sent to sign in, then back to it" do
    visit space_path

    assert_selector "h1", text: "Connexion"
    assert_current_path new_session_path
    sign_in users(:one).email_address, "password"

    assert_selector "h1", text: "Mon espace"
    assert_current_path space_path
  end
end
