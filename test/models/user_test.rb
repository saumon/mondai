require "test_helper"

# Covers the `authentication` spec: email uniqueness, password rules, storage.
class UserTest < ActiveSupport::TestCase
  PASSWORD = "a-long-enough-password"

  def build_user(**attributes)
    User.new({ email_address: "new@example.com", pseudo: "newbie", password: PASSWORD, password_confirmation: PASSWORD }.merge(attributes))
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

  test "a pseudo is required" do
    user = build_user(pseudo: "")

    assert_not user.valid?
    assert_includes user.errors[:pseudo], "doit être rempli(e)"
  end

  test "a pseudo of 3 to 20 characters is accepted" do
    assert build_user(pseudo: "abc").valid?
    assert build_user(pseudo: "a" * 20).valid?
  end

  test "a pseudo shorter than 3 or longer than 20 characters is refused" do
    assert_not build_user(pseudo: "ab").valid?
    assert_not build_user(pseudo: "a" * 21).valid?
  end

  test "a pseudo with a space, an accent or another character is refused" do
    [ "two words", "Élodie", "name!", "a.b.c", "abc\ndef" ].each do |pseudo|
      user = build_user(pseudo:)

      assert_not user.valid?, "#{pseudo.inspect} should be refused"
      assert_includes user.errors[:pseudo], "ne peut contenir que des lettres sans accent, des chiffres, _ et -"
    end
  end

  test "letters, digits, underscore and hyphen are accepted in a pseudo" do
    assert build_user(pseudo: "Ab_c-12").valid?
  end

  test "spaces around a pseudo are removed" do
    user = build_user(pseudo: " alice_01 ")

    assert user.valid?
    assert_equal "alice_01", user.pseudo
  end

  test "a pseudo already used is refused" do
    user = build_user(pseudo: users(:two).pseudo)

    assert_not user.valid?
    assert_includes user.errors[:pseudo], "est déjà pris"
  end

  test "pseudo uniqueness ignores case but keeps the original case" do
    user = build_user(pseudo: "ALICE")

    assert_not user.valid?
    assert_includes user.errors[:pseudo], "est déjà pris"
    assert_equal "Alice", users(:one).pseudo
  end

  test "the database refuses two pseudos that differ only by case" do
    user = build_user(pseudo: "alice")

    assert_raises(ActiveRecord::RecordNotUnique) { user.save!(validate: false) }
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

# Covers "Premier compte administrateur" in `authentication`.
class UserSignUpTest < ActiveSupport::TestCase
  PASSWORD = "a-long-enough-password"

  def sign_up(**attributes)
    User.sign_up({ email_address: "new@example.com", pseudo: "newbie", password: PASSWORD, password_confirmation: PASSWORD }.merge(attributes))
  end

  test "the very first account is an administrator" do
    [ Comment, Vote, Problem, Session, User ].each(&:delete_all)

    user = sign_up

    assert user.persisted?
    assert user.admin?
  end

  test "an account created when others exist is not an administrator" do
    user = sign_up

    assert user.persisted?
    assert_not user.admin?
  end

  test "an invalid first sign-up saves nothing and leaves the role to the next one" do
    [ Comment, Vote, Problem, Session, User ].each(&:delete_all)

    assert_not sign_up(pseudo: "").persisted?
    assert sign_up.admin?
  end

  test "accounts are not administrators by default" do
    assert_not User.new.admin?
  end
end
