require "test_helper"

# Covers the sign-up, unique email and rate limit requirements of `authentication`.
class SignUpsTest < ActionDispatch::IntegrationTest
  PASSWORD = "a-long-enough-password"

  def sign_up(pseudo: "newbie", email_address: "new@example.com", password: PASSWORD, password_confirmation: PASSWORD)
    post sign_up_path, params: { user: { pseudo:, email_address:, password:, password_confirmation: } }
  end

  test "the sign-up form is shown in French" do
    get sign_up_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Inscription"
    assert_select "form[action=?]", sign_up_path
    assert_select "label", "Pseudo"
    assert_select "input[name=?]", "user[pseudo]"
  end

  test "a valid sign-up creates the account, signs in and goes to the problems" do
    assert_difference [ "User.count", "Session.count" ], 1 do
      sign_up
    end

    assert_redirected_to problems_path
    assert_equal "new@example.com", User.last.email_address
    assert_equal "newbie", User.last.pseudo
    follow_redirect!
    assert_response :ok
  end

  test "the very first sign-up gets the administrator role" do
    [ Comment, Vote, Problem, Session, User ].each(&:delete_all)

    sign_up

    assert_redirected_to problems_path
    assert User.find_by!(email_address: "new@example.com").admin?
  end

  test "a sign-up when accounts already exist is not an administrator" do
    sign_up

    assert_redirected_to problems_path
    assert_not User.find_by!(email_address: "new@example.com").admin?
  end

  # Covers "Restriction d'inscription par nom de domaine", "Premier compte exempté
  # de la restriction" and "Comptes existants non affectés" in `authentication`.
  def restrict_sign_up_to(*domains)
    Setting.instance.update!(signup_restricted: true, allowed_domains: domains)
  end

  test "a restricted sign-up accepts an allowed domain, whatever the case" do
    restrict_sign_up_to "exemple.fr"

    assert_difference "User.count", 1 do
      sign_up(email_address: "Alice@Exemple.fr")
    end

    assert_redirected_to problems_path
  end

  test "a restricted sign-up refuses another domain with a message that lists no domain" do
    restrict_sign_up_to "exemple.fr"

    assert_no_difference [ "User.count", "Session.count" ] do
      sign_up(email_address: "alice@autre.org")
    end

    assert_response :unprocessable_entity
    assert_select ".toast.flash--alert[role=alert] .toast__text", "Nom de domaine non autorisé pour l'inscription"
    assert_select ".form__errors", count: 0
    assert_select "input[name=?][aria-invalid=true]", "user[email_address]"
    assert_no_match(/exemple\.fr/, response.body)
  end

  test "a restricted sign-up refuses a sub-domain of an allowed domain" do
    restrict_sign_up_to "exemple.fr"

    assert_no_difference "User.count" do
      sign_up(email_address: "alice@mail.exemple.fr")
    end

    assert_response :unprocessable_entity
  end

  test "a restricted sign-up accepts any of several allowed domains" do
    restrict_sign_up_to "exemple.fr", "exemple.org"

    assert_difference "User.count", 1 do
      sign_up(email_address: "bob@exemple.org")
    end
  end

  test "an unrestricted sign-up accepts any domain, even with domains listed" do
    Setting.instance.update!(signup_restricted: false, allowed_domains: [ "exemple.fr" ])

    assert_difference "User.count", 1 do
      sign_up(email_address: "alice@autre.org")
    end
  end

  test "a restricted sign-up with no allowed domain refuses everybody" do
    restrict_sign_up_to

    assert_no_difference "User.count" do
      sign_up(email_address: "alice@exemple.fr")
    end

    assert_response :unprocessable_entity
  end

  test "the very first account signs up whatever its domain, as the administrator" do
    [ Comment, Vote, Problem, Session, User ].each(&:delete_all)
    restrict_sign_up_to "exemple.fr"

    assert_difference "User.count", 1 do
      sign_up(email_address: "alice@autre.org")
    end

    assert_redirected_to problems_path
    assert User.find_by!(email_address: "alice@autre.org").admin?
  end

  test "an account outside the allowed domains keeps signing in after the restriction is turned on" do
    user = users(:two)
    restrict_sign_up_to "autre.org"

    post session_path, params: { email_address: user.email_address, password: "password" }

    assert_redirected_to problems_path
    assert_equal user, Session.order(:id).last.user
  end

  test "asking for the administrator role in the form is ignored" do
    post sign_up_path, params: { user: { pseudo: "newbie", email_address: "new@example.com",
                                         password: PASSWORD, password_confirmation: PASSWORD, admin: "1" } }

    assert_redirected_to problems_path
    assert_not User.find_by!(email_address: "new@example.com").admin?
  end

  test "an invalid email address, short password or different confirmation creates nothing" do
    [
      { email_address: "not-an-email" },
      { password: "short", password_confirmation: "short" },
      { password_confirmation: "something-else-entirely" }
    ].each do |attributes|
      assert_no_difference "User.count" do
        sign_up(**attributes)
      end

      assert_response :unprocessable_entity
      assert_select ".form__errors li"
    end
  end

  test "an email address already used is reported explicitly" do
    assert_no_difference "User.count" do
      sign_up(email_address: users(:one).email_address)
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Adresse e-mail est déjà utilisée"
    assert_select "input[name=?][aria-invalid=true]", "user[email_address]"
    assert_select "input[name=?][aria-invalid]", "user[pseudo]", count: 0
    assert_select ".field_with_errors", count: 0
  end

  test "the uniqueness check ignores case and spaces" do
    assert_no_difference "User.count" do
      sign_up(email_address: " ONE@Example.com ")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Adresse e-mail est déjà utilisée"
  end

  test "a missing pseudo creates nothing and is reported in French" do
    assert_no_difference "User.count" do
      sign_up(pseudo: "")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Pseudo doit être rempli(e)"
  end

  test "a pseudo too short or too long creates nothing" do
    [ "ab", "a" * 21 ].each do |pseudo|
      assert_no_difference "User.count" do
        sign_up(pseudo:)
      end

      assert_response :unprocessable_entity
      assert_select ".form__errors li", /\APseudo est (trop court|trop long)/
    end
  end

  test "a pseudo with an accent, a space or another character creates nothing" do
    [ "Élodie", "two words", "name!" ].each do |pseudo|
      assert_no_difference "User.count" do
        sign_up(pseudo:)
      end

      assert_response :unprocessable_entity
      assert_select ".form__errors li", "Pseudo ne peut contenir que des lettres sans accent, des chiffres, _ et -"
    end
  end

  test "spaces around the pseudo are removed" do
    sign_up(pseudo: "  alice_01  ")

    assert_redirected_to problems_path
    assert_equal "alice_01", User.find_by!(email_address: "new@example.com").pseudo
  end

  test "a pseudo already used is reported explicitly" do
    assert_no_difference "User.count" do
      sign_up(pseudo: users(:one).pseudo)
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Pseudo est déjà pris"
  end

  test "the pseudo uniqueness check ignores case" do
    assert_no_difference "User.count" do
      sign_up(pseudo: "alice")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Pseudo est déjà pris"
  end

  test "two sign-ups with different emails but the same pseudo: only the first succeeds" do
    sign_up(pseudo: "twin", email_address: "first@example.com")
    assert_redirected_to problems_path

    assert_no_difference "User.count" do
      sign_up(pseudo: "twin", email_address: "second@example.com")
    end

    assert_response :unprocessable_entity
  end

  test "a too short password message gives the minimum length in French" do
    sign_up(password: "short", password_confirmation: "short")

    assert_select ".form__errors li", "Mot de passe est trop court (au moins 12 caractères)"
  end

  test "more than 10 sign-up attempts in 3 minutes are refused" do
    10.times { sign_up(email_address: "not-an-email") }
    assert_response :unprocessable_entity

    sign_up(email_address: "not-an-email")

    assert_redirected_to sign_up_path
    follow_redirect!
    assert_select ".flash--alert .toast__text", "Trop de tentatives. Réessayez plus tard."
  end
end
