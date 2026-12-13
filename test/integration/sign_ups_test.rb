require "test_helper"

# Covers the sign-up, unique email and rate limit requirements of `authentication`.
class SignUpsTest < ActionDispatch::IntegrationTest
  PASSWORD = "a-long-enough-password"

  def sign_up(email_address: "new@example.com", password: PASSWORD, password_confirmation: PASSWORD)
    post sign_up_path, params: { user: { email_address:, password:, password_confirmation: } }
  end

  test "the sign-up form is shown in French" do
    get sign_up_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Inscription"
    assert_select "form[action=?]", sign_up_path
  end

  test "a valid sign-up creates the account, signs in and goes to the space" do
    assert_difference [ "User.count", "Session.count" ], 1 do
      sign_up
    end

    assert_redirected_to space_path
    assert_equal "new@example.com", User.last.email_address
    follow_redirect!
    assert_response :ok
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
  end

  test "the uniqueness check ignores case and spaces" do
    assert_no_difference "User.count" do
      sign_up(email_address: " ONE@Example.com ")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Adresse e-mail est déjà utilisée"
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
    assert_select ".flash--alert", "Trop de tentatives. Réessayez plus tard."
  end
end
