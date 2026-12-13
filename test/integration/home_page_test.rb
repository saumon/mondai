require "test_helper"

# Covers the `home-page` spec, plus the "French only" scenario of `localization`.
class HomePageTest < ActionDispatch::IntegrationTest
  test "the root serves the French home page without authentication" do
    get root_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Mondai"
    assert_select "p", "Bienvenue sur Mondai."
  end

  test "the root offers visitors a way to sign in or sign up" do
    get root_path

    assert_select "a[href=?]", new_session_path, "Se connecter"
    assert_select "a[href=?]", sign_up_path, "S'inscrire"
  end

  test "a signed-in user is redirected from the root to the problems" do
    sign_in_as users(:one)

    get root_path

    assert_redirected_to problems_path
  end

  test "asking for another locale still answers in French" do
    get root_path, params: { locale: "en" }, headers: { "Accept-Language" => "en-US,en" }

    assert_response :ok
    assert_select "html[lang=fr]"
  end

  test "the health check answers 200 when the app has booted" do
    get rails_health_check_path

    assert_response :ok
  end
end
