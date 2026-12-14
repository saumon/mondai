require "test_helper"

# Covers "Gestion de la restriction d'inscription" in `administration`.
class SettingTest < ActiveSupport::TestCase
  test "the instance is created once, with sign-up open and no domain" do
    assert_difference "Setting.count", 1 do
      2.times { Setting.instance }
    end

    setting = Setting.instance
    assert_not setting.signup_restricted?
    assert_equal [], setting.allowed_domains
  end

  test "domains are lower-cased, stripped and de-duplicated" do
    setting = Setting.instance
    setting.allowed_domains_text = " Exemple.fr\nexemple.org, EXEMPLE.fr ;; "

    assert setting.valid?
    assert_equal [ "exemple.fr", "exemple.org" ], setting.allowed_domains
  end

  test "a malformed domain is refused" do
    [ "exemple", "@exemple.fr", "exemple..fr", "-a.fr", "exemple.f", "ex emple.fr" ].each do |domain|
      setting = Setting.instance
      setting.allowed_domains = [ domain ]

      assert_not setting.valid?, "#{domain.inspect} should be refused"
      assert_predicate setting.errors[:allowed_domains], :any?
    end
  end

  test "the domains are shown one per line" do
    setting = Setting.instance
    setting.allowed_domains = [ "exemple.fr", "exemple.org" ]

    assert_equal "exemple.fr\nexemple.org", setting.allowed_domains_text
  end

  test "an unrestricted setting accepts any address" do
    setting = Setting.instance
    setting.allowed_domains = [ "exemple.fr" ]

    assert setting.allows_sign_up_from?("alice@autre.org")
  end

  test "a restricted setting accepts the exact domain only, whatever the case" do
    setting = Setting.instance
    setting.assign_attributes(signup_restricted: true, allowed_domains: [ "exemple.fr" ])

    assert setting.allows_sign_up_from?("alice@exemple.fr")
    assert setting.allows_sign_up_from?("Alice@Exemple.FR")
    assert_not setting.allows_sign_up_from?("alice@autre.org")
    assert_not setting.allows_sign_up_from?("alice@mail.exemple.fr")
    assert_not setting.allows_sign_up_from?("alice@exemple.fr.evil.org")
  end

  test "a restricted setting without domain is closed" do
    setting = Setting.instance
    setting.signup_restricted = true

    assert_predicate setting, :closed?
    assert_not setting.allows_sign_up_from?("alice@exemple.fr")
  end
end
