require "test_helper"

# Covers the `authentication` spec: email uniqueness, password rules, storage.
class UserTest < ActiveSupport::TestCase
  PASSWORD = "a-long-enough-password"

  def build_user(**attributes)
    User.new({ email_address: "new@example.com", password: PASSWORD, password_confirmation: PASSWORD }.merge(attributes))
  end

  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "a valid user is accepted" do
    assert build_user.valid?
  end

  test "an email address already used is refused" do
    user = build_user(email_address: users(:one).email_address)

    assert_not user.valid?
    assert_includes user.errors[:email_address], "est déjà utilisée"
  end

  test "email uniqueness ignores case and surrounding spaces" do
    user = build_user(email_address: " ONE@Example.com ")

    assert_not user.valid?
    assert_includes user.errors[:email_address], "est déjà utilisée"
  end

  test "a malformed email address is refused" do
    assert_not build_user(email_address: "not-an-email").valid?
  end

  test "a password shorter than 12 characters is refused" do
    user = build_user(password: "short", password_confirmation: "short")

    assert_not user.valid?
    assert_includes user.errors[:password], "est trop court (au moins 12 caractères)"
  end

  test "a password confirmation that differs is refused" do
    assert_not build_user(password_confirmation: "something-else-entirely").valid?
  end

  test "only a digest of the password is stored" do
    user = build_user
    user.save!

    stored = User.connection.select_value("SELECT password_digest FROM users WHERE id = #{user.id}")
    assert_not_equal PASSWORD, stored
    assert_not_includes stored, PASSWORD
    assert user.authenticate(PASSWORD)
  end

  test "fixtures hold a valid password digest" do
    assert users(:one).authenticate("password")
  end
end
