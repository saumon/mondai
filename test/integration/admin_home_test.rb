require "test_helper"

# Covers "Page d'accueil de l'administration" in `administration`.
class AdminHomeTest < ActionDispatch::IntegrationTest
  test "an administrator gets the home with a button to the users and a button to the settings" do
    sign_in_as users(:one)

    get admin_root_path

    assert_response :ok
    assert_equal "/admin", admin_root_path
    assert_select "html[lang=fr]"
    assert_select "h1", "Administration"
    assert_select "a[href=?]", "/admin/users", /Utilisateurs/
    assert_select "a[href=?]", "/admin/settings", /Réglages/
  end

  test "a signed-in user who is not an administrator gets a 404" do
    sign_in_as users(:two)

    without_detailed_exceptions { get admin_root_path }

    assert_response :not_found
    assert_equal Rails.public_path.join("404.html").read, response.body
  end

  test "a visitor is sent to the sign-in form" do
    get admin_root_path

    assert_redirected_to new_session_path
  end
end
