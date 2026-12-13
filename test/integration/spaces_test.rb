require "test_helper"

# Covers the "private page" requirement of `authentication`.
class SpacesTest < ActionDispatch::IntegrationTest
  test "a signed-in user sees the space with their email and a way to sign out" do
    user = users(:one)
    sign_in_as user

    get space_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Mon espace"
    assert_select "p", "Connecté en tant que Alice."
    assert_no_match(/#{Regexp.escape(user.email_address)}/, response.body)
    assert_select "form[action=?] button", session_path, "Se déconnecter"
  end

  test "a visitor is sent to the sign-in form without seeing the page" do
    get space_path

    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "h1", text: "Mon espace", count: 0
  end

  test "after signing in the visitor lands back on the page they asked for" do
    get space_path
    post session_path, params: { email_address: users(:one).email_address, password: "password" }

    assert_redirected_to space_url
  end
end
