require "test_helper"

# Covers the "private page" requirement of `authentication`.
class SpacesTest < ActionDispatch::IntegrationTest
  test "a signed-in user sees the space with their pseudo, not their email, and a way to sign out" do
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

  # Covers "Accès à l'administration depuis l'espace personnel" in `administration`.
  test "an administrator's space links to the administration" do
    sign_in_as users(:one)

    get space_path

    assert_select "main a[href=?]", admin_users_path, "Administration"
    assert_select "nav.navigation a[href=?]", admin_users_path, count: 0
    assert_select "nav.tabbar a[href=?]", admin_users_path, count: 0
  end

  test "a user who is not an administrator has no link to the administration" do
    sign_in_as users(:two)

    get space_path

    assert_select "a[href=?]", admin_users_path, count: 0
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

# Covers "Mes problèmes dans Mon espace" and "Navigation" in `problems`.
class SpaceProblemsTest < ActionDispatch::IntegrationTest
  test "my space lists my signed and anonymous problems, and nobody else's" do
    signed = Problem.create!(user: users(:one), title: "Parking plein", description: "Plus aucune place libre le matin.",
                             category: "premises", anonymous: false)
    sign_in_as users(:one)

    get space_path

    assert_select "h2", "Mes problèmes"
    assert_select ".problem-item__title" do |titles|
      assert_equal [ signed.title, problems(:heating).title ], titles.map(&:text)
    end
    assert_select ".problem-item__title", text: problems(:vpn).title, count: 0
  end

  test "my space says so when I have published nothing" do
    sign_in_as users(:three)

    get space_path

    assert_select ".page__empty", /\AVous n'avez encore publié aucun problème\./ do
      assert_select "a[href=?]", new_problem_path, "Dénoncer un problème"
    end
  end

  test "every signed-in page has the navigation bar" do
    sign_in_as users(:three)

    [ problems_path, new_problem_path, problem_path(problems(:vpn)), space_path ].each do |path|
      get path

      assert_select "nav.navigation" do
        assert_select "a[href=?]", problems_path, "Top"
        assert_select "a[href=?]", problems_path(sort: "recent"), "Récents"
        assert_select "a[href=?]", new_problem_path, /Dénoncer un problème/
        assert_select "a[href=?]", space_path, "Mon espace"
        assert_select "form[action=?] button", session_path, "Se déconnecter"
      end

      assert_select "nav.tabbar" do
        assert_select "a[href=?]", problems_path, /Top/
        assert_select "a[href=?]", problems_path(sort: "recent"), /Récents/
        assert_select "a[href=?]", new_problem_path, /Dénoncer un problème/
        assert_select "a[href=?]", space_path, /Mon espace/
      end
    end
  end

  test "the navigation marks the current section" do
    sign_in_as users(:three)

    { problems_path => "Top", problems_path(sort: "recent") => "Récents", space_path => "Mon espace" }.each do |path, label|
      get path

      assert_select "nav.navigation a[aria-current=page]", count: 1, text: label
      assert_select "nav.tabbar a[aria-current=page]", count: 1, text: /#{label}/
    end
  end

  test "the logo seal leads visitors home and signed-in users to the top" do
    get new_session_path
    assert_select "header .brand[href=?]", root_path, /Mondai/
    assert_select ".brand [aria-hidden=true]", text: "問題"

    sign_in_as users(:three)
    get space_path
    assert_select "header .brand[href=?]", problems_path, /Mondai/
  end

  test "visitors do not get the navigation bar" do
    [ root_path, new_session_path, sign_up_path ].each do |path|
      get path

      assert_select "nav.navigation", count: 0
      assert_select "nav.tabbar", count: 0
    end
  end
end
