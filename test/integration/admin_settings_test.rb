require "test_helper"

# Covers "Écran des réglages" and "Gestion de la restriction d'inscription" in `administration`.
class AdminSettingsTest < ActionDispatch::IntegrationTest
  def update_settings(signup_restricted: "1", allowed_domains_text: "exemple.fr")
    patch admin_settings_path, params: { setting: { signup_restricted:, allowed_domains_text: } }
  end

  test "an administrator sees the danger zone with the current state" do
    Setting.instance.update!(signup_restricted: true, allowed_domains: [ "exemple.fr", "exemple.org" ])
    sign_in_as users(:one)

    get admin_settings_path

    assert_response :ok
    assert_equal "/admin/settings", admin_settings_path
    assert_select "html[lang=fr]"
    assert_select "h1", "Réglages"
    assert_select "section.danger-zone h2", "Zone de danger"
    assert_select "input[type=checkbox][name=?][checked]", "setting[signup_restricted]"
    assert_select "textarea[name=?]", "setting[allowed_domains_text]", "exemple.fr\nexemple.org"
  end

  test "a user who is not an administrator gets a 404 and changes nothing" do
    sign_in_as users(:two)

    without_detailed_exceptions do
      get admin_settings_path
      assert_response :not_found

      update_settings
      assert_response :not_found
    end

    assert_not Setting.instance.signup_restricted?
    assert_empty Setting.instance.allowed_domains
  end

  test "a visitor is sent to the sign-in form and changes nothing" do
    get admin_settings_path
    assert_redirected_to new_session_path

    update_settings
    assert_redirected_to new_session_path
    assert_not Setting.instance.signup_restricted?
  end

  test "the restriction is turned on with normalized domains" do
    sign_in_as users(:one)

    update_settings(allowed_domains_text: "Exemple.fr\nexemple.org")

    assert_redirected_to admin_settings_path
    setting = Setting.instance
    assert setting.signup_restricted?
    assert_equal [ "exemple.fr", "exemple.org" ], setting.allowed_domains
    follow_redirect!
    assert_select ".flash", /Réglages enregistrés\./
  end

  test "a malformed domain is refused with an error in French and nothing changes" do
    sign_in_as users(:one)

    update_settings(allowed_domains_text: "exemple.fr\n@exemple")

    assert_response :unprocessable_entity
    assert_select ".form__errors", /Domaines autorisés contient des noms de domaine invalides : @exemple/
    assert_not Setting.instance.signup_restricted?
    assert_empty Setting.instance.allowed_domains
  end

  test "an administrator can restrict to a list that excludes their own domain and keeps their session" do
    sign_in_as users(:one)

    update_settings(allowed_domains_text: "autre.org")

    assert_redirected_to admin_settings_path
    assert Setting.instance.signup_restricted?
    get admin_settings_path
    assert_response :ok
  end

  test "an empty list with the restriction on is accepted and flagged" do
    sign_in_as users(:one)

    update_settings(allowed_domains_text: "")
    assert_redirected_to admin_settings_path
    follow_redirect!

    assert Setting.instance.signup_restricted?
    assert_select ".danger-zone__warning", /plus aucune nouvelle inscription n'est possible/
  end

  test "the warning is not shown when the restriction is off" do
    sign_in_as users(:one)

    get admin_settings_path

    assert_select ".danger-zone__warning", count: 0
  end

  test "turning the restriction off keeps the list" do
    Setting.instance.update!(signup_restricted: true, allowed_domains: [ "exemple.fr" ])
    sign_in_as users(:one)

    update_settings(signup_restricted: "0", allowed_domains_text: "exemple.fr")

    assert_not Setting.instance.signup_restricted?
    assert_equal [ "exemple.fr" ], Setting.instance.allowed_domains
  end
end
