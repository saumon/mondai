require "test_helper"

# Covers "Zone réservée aux administrateurs", "Liste des utilisateurs",
# "Anonymat préservé" and "Interface d'administration en français" in `administration`.
class AdminUsersTest < ActionDispatch::IntegrationTest
  test "an administrator gets the users page" do
    sign_in_as users(:one)

    get admin_users_path

    assert_response :ok
    assert_select "html[lang=fr]"
    assert_select "h1", "Utilisateurs"
  end

  test "a signed-in user who is not an administrator gets a 404 that shows nobody" do
    sign_in_as users(:two)

    without_detailed_exceptions { get admin_users_path }

    assert_response :not_found
    assert_equal Rails.public_path.join("404.html").read, response.body
    [ users(:one), users(:three) ].each do |other|
      assert_no_match(/#{Regexp.escape(other.email_address)}/, response.body)
      assert_no_match(/#{Regexp.escape(other.pseudo)}/, response.body)
    end
  end

  test "a visitor is sent to the sign-in form without seeing the page" do
    get admin_users_path

    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "h1", text: "Utilisateurs", count: 0
    assert_no_match(/#{Regexp.escape(users(:two).email_address)}/, response.body)
  end

  test "every account is listed once with its pseudo, email, sign-up date, problem count and role" do
    sign_in_as users(:one)

    get admin_users_path

    assert_select "thead th", 5 do |headers|
      assert_equal [ "Pseudo", "Adresse e-mail", "Inscription", "Problèmes", "Rôle" ], headers.map(&:text)
    end
    assert_select "tr.admin-table__user", User.count
    User.find_each do |user|
      assert_select "tr.admin-table__user", count: 1, text: /#{Regexp.escape(user.email_address)}/ do
        assert_select ".admin-table__pseudo", user.pseudo
        assert_select ".admin-table__email", user.email_address
        assert_select ".admin-table__date", I18n.l(user.created_at.to_date, format: :long)
        assert_select ".admin-table__problems", user.problems.count.to_s
        assert_select ".admin-table__badge", text: "Administrateur", count: user.admin? ? 1 : 0
      end
    end
  end

  test "accounts are listed from the oldest to the newest" do
    users(:one).update_columns(created_at: 3.days.ago)
    users(:two).update_columns(created_at: 1.day.ago)
    users(:three).update_columns(created_at: 2.days.ago)
    sign_in_as users(:one)

    get admin_users_path

    assert_select ".admin-table__pseudo" do |pseudos|
      assert_equal [ "Alice", "carol", "bob_2" ], pseudos.map(&:text)
    end
  end

  test "anonymous and signed problems are both counted" do
    Problem.create!(user: users(:one), title: "Parking plein", description: "Plus aucune place libre le matin.",
                    category: "premises", anonymous: false)
    sign_in_as users(:one)

    get admin_users_path

    assert_select "tr.admin-table__user", text: /#{Regexp.escape(users(:one).email_address)}/ do
      assert_select ".admin-table__problems", "2"
    end
  end

  test "the page shows no problem title and no link to a problem" do
    sign_in_as users(:one)

    get admin_users_path

    Problem.find_each do |problem|
      assert_no_match(/#{Regexp.escape(problem.title)}/, response.body)
      assert_select "a[href=?]", problem_path(problem), count: 0
    end
    assert_select "main a[href^=?]", "/problems", count: 0
  end

  private
    # Renders errors as production does (public/404.html) instead of the
    # detailed debug page the test environment shows by default.
    def without_detailed_exceptions
      env_config = Rails.application.env_config
      previous = env_config["action_dispatch.show_detailed_exceptions"]
      env_config["action_dispatch.show_detailed_exceptions"] = false
      yield
    ensure
      env_config["action_dispatch.show_detailed_exceptions"] = previous
    end
end
