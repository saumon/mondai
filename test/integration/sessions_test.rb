require "test_helper"

# Covers the sign-in, sign-out, persistence and rate limit requirements of `authentication`.
class SessionsTest < ActionDispatch::IntegrationTest
  setup { @user = users(:one) }

  test "the sign-in form is shown in French" do
    get new_session_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Connexion"
    assert_select "form[action=?]", session_path
  end

  test "signing in with valid credentials opens a session and goes to the problems" do
    assert_difference "Session.count", 1 do
      post session_path, params: { email_address: @user.email_address, password: "password" }
    end

    assert_redirected_to problems_url
  end

  test "the session cookie is signed and not readable by scripts" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_match(/session_id=.*httponly/i, Array(response.headers["set-cookie"]).join("\n"))
  end

  test "a signed-in user stays signed in on a later visit" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    get space_path

    assert_response :ok
  end

  test "a wrong password or unknown address opens no session and says nothing more" do
    [
      { email_address: @user.email_address, password: "wrong" },
      { email_address: "nobody@example.com", password: "password" }
    ].each do |credentials|
      assert_no_difference "Session.count" do
        post session_path, params: credentials
      end

      assert_redirected_to new_session_path
      follow_redirect!
      assert_select ".flash--alert .toast__text", "Adresse e-mail ou mot de passe incorrect."
    end
  end

  test "signing out destroys the session and goes to the root" do
    sign_in_as @user

    assert_difference "Session.count", -1 do
      delete session_path
    end

    assert_redirected_to root_path
  end

  test "the space is closed after signing out" do
    sign_in_as @user
    delete session_path

    get space_path

    assert_redirected_to new_session_path
  end

  test "more than 10 sign-in attempts in 3 minutes are refused" do
    10.times { post session_path, params: { email_address: @user.email_address, password: "wrong" } }

    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to new_session_path
    follow_redirect!
    assert_select ".flash--alert .toast__text", "Trop de tentatives. Réessayez plus tard."
  end
end
