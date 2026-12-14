require "test_helper"

# Covers publication, content, categories, lists and detail in `problems`.
# Fixtures: `heating` (anonymous, by Alice, score +1), `vpn` (signed by bob_2, score -1).
class ProblemsTest < ActionDispatch::IntegrationTest
  VALID = { title: "Imprimante en panne", description: "L'imprimante du 3e étage est en panne.", category: "resources" }.freeze

  setup { sign_in_as users(:three) }

  def publish(**attributes)
    post problems_path, params: { problem: VALID.merge(attributes) }
  end

  test "the publication form is shown in French with every field" do
    get new_problem_path

    assert_response :ok
    assert_select "h1", "Dénoncer un problème"
    assert_select "input[name=?]", "problem[title]"
    assert_select "textarea[name=?]", "problem[description]"
    assert_select "input[type=radio][name=?]", "problem[category]", count: 9
    assert_select "fieldset legend", "Publication"
    assert_select "label", /Publier anonymement/
    assert_select "label", /Signer de mon pseudo/
  end

  test "the anonymous option is selected by default and says what others will see" do
    get new_problem_path

    assert_select "input[type=radio][name=?][value='1'][checked]", "problem[anonymous]"
    assert_select "input[type=radio][name=?][value='0']:not([checked])", "problem[anonymous]"
    assert_select "label", text: /Publier anonymement.*Les autres salariés verront « Un salarié »\./m
    assert_select "label", text: /Signer de mon pseudo.*Les autres salariés verront « #{users(:three).pseudo} »\./m
  end

  test "the nine categories are offered in order" do
    get new_problem_path

    assert_select ".chips label" do |labels|
      assert_equal [
        "Organisation et processus", "Communication et management", "Charge de travail et effectifs",
        "Moyens et outils", "Locaux et environnement de travail", "Santé, sécurité et conditions de travail",
        "Formation et évolution", "Rémunération et avantages", "Autre"
      ], labels.map { |label| label.text.strip }
    end
  end

  test "the form shows the character counters and a preview of the problem" do
    get new_problem_path

    assert_select "#title_count", "0 / 120"
    assert_select "#description_count", "0 / 5000"
    assert_select ".preview .preview__title", "Le titre de votre problème"
    assert_select ".preview", text: /par Un salarié, aujourd'hui/
  end

  test "after an error the form keeps the entered values, counts them and shows them in the preview" do
    post problems_path, params: { problem: { title: "Trop", description: "", category: "resources", anonymous: "0" } }

    assert_response :unprocessable_entity
    assert_select "input[name=?][aria-invalid=true]", "problem[title]"
    assert_select "#title_count", "4 / 120"
    assert_select "input[type=radio][name=?][value='0'][checked]", "problem[anonymous]"
    assert_select ".preview .preview__title", "Trop"
    assert_select ".preview .problem-meta__category", "Moyens et outils"
    assert_select ".preview", text: /par #{users(:three).pseudo}, aujourd'hui/
  end

  test "the new problem is stamped 受理 right after its publication, and only then" do
    publish
    follow_redirect!

    assert_select ".problem-detail--received .received[aria-hidden=true]", "受理"
    assert_select "[role=status]", text: /Votre problème a été publié\./

    get problem_path(Problem.last)
    assert_select ".received", count: 0
  end

  test "publishing creates the problem for its author and shows it" do
    assert_difference "Problem.count", 1 do
      publish
    end

    problem = Problem.last
    assert_equal users(:three), problem.user
    assert_redirected_to problem_path(problem)
    follow_redirect!
    assert_select ".flash--notice .toast__text", "Votre problème a été publié."
    assert_select "h1", "Imprimante en panne"
  end

  test "a missing field creates nothing and is reported in French" do
    assert_no_difference "Problem.count" do
      publish(title: "", description: "", category: "")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Titre doit être rempli(e)"
    assert_select ".form__errors li", "Description doit être rempli(e)"
    assert_select ".form__errors li", "Catégorie n'est pas valide"
  end

  test "an invalid length creates nothing and gives the expected length" do
    assert_no_difference "Problem.count" do
      publish(title: "abc")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Titre est trop court (au moins 5 caractères)"
  end

  test "an unknown category creates nothing" do
    assert_no_difference "Problem.count" do
      publish(category: "unknown")
    end

    assert_response :unprocessable_entity
    assert_select ".form__errors li", "Catégorie n'est pas valide"
  end

  test "a description is shown as plain text, keeping its line breaks" do
    publish(description: "Première ligne\n<script>alert('x')</script>")

    follow_redirect!
    # The raw text keeps its line break, and the HTML is escaped instead of interpreted.
    assert_equal "Première ligne\n<script>alert('x')</script>", css_select(".problem-detail__description").first.text
    assert_select ".problem-detail__description script", count: 0
    assert_includes response.body, "&lt;script&gt;"
  end

  test "there is no way to edit or delete a problem" do
    problem = problems(:heating)
    sign_in_as users(:one)

    get problem_path(problem)

    assert_select "a[href=?]", "/problems/#{problem.id}/edit", count: 0
    assert_select "form[action=?]", problem_path(problem), count: 0

    assert_no_changes -> { problem.reload.title } do
      patch "/problems/#{problem.id}", params: { problem: { title: "Titre modifié" } }
    end
    assert_response :not_found
    assert_no_difference("Problem.count") { delete "/problems/#{problem.id}" }
    assert_response :not_found
  end

  test "the top lists problems by score, the most recent first on a tie" do
    newer = Problem.create!(user: users(:two), title: "Badge bloqué", description: "Mon badge ne fonctionne plus.", category: "premises")

    get problems_path

    assert_response :ok
    assert_select "h1", "Top des problèmes"
    assert_select ".problem-item__title", count: 3 do |titles|
      assert_equal [ problems(:heating).title, newer.title, problems(:vpn).title ], titles.map(&:text)
    end
  end

  test "the top shows each rank in a Japanese numeral, in digits, and in words for screen readers" do
    get problems_path

    assert_select ".problem-item", text: /Chauffage en panne/ do
      assert_select ".problem-item__rank[aria-hidden=true]", "一"
      assert_select ".problem-item__rank-number[aria-hidden=true]", "1."
      assert_select ".visually-hidden", "Rang 1"
    end
    assert_select ".problem-item", text: /VPN trop lent/ do
      assert_select ".problem-item__rank", "二"
      assert_select ".problem-item__rank-number", "2."
    end

    get problems_path(sort: "recent")
    assert_select ".problem-item__rank, .problem-item__rank-number", count: 0
  end

  test "each item shows title, category, author, date, score and counts" do
    get problems_path

    assert_select ".problem-item", text: /VPN trop lent le matin/ do
      assert_select ".problem-meta__category", "Moyens et outils"
      assert_select ".problem-meta__author", "bob_2"
      assert_select "time"
      assert_select ".vote__score", "-1"
      assert_select ".problem-meta__votes", "0 pour, 1 contre"
    end
  end

  test "the recent list orders by publication date whatever the score" do
    get problems_path(sort: "recent")

    assert_select "h1", "Problèmes récents"
    assert_select ".problem-item__title" do |titles|
      assert_equal [ problems(:vpn).title, problems(:heating).title ], titles.map(&:text)
    end
  end

  test "an unknown sort shows the top" do
    get problems_path(sort: "whatever")

    assert_select "h1", "Top des problèmes"
  end

  test "an empty list says so and offers to report a problem" do
    Comment.delete_all
    Vote.delete_all
    Problem.delete_all

    get problems_path

    assert_select ".page__empty", /Aucun problème n'a encore été signalé/
    assert_select ".page__empty a[href=?]", new_problem_path
  end

  test "the detail page shows every piece of information" do
    get problem_path(problems(:vpn))

    assert_response :ok
    assert_select "h1", "VPN trop lent le matin"
    assert_select ".problem-detail__description", /inutilisable entre 9 h et 10 h/
    assert_select ".problem-meta__category", "Moyens et outils"
    assert_select ".problem-meta__author", "bob_2"
    assert_select "time", I18n.l(problems(:vpn).created_at, format: :long)
    assert_select ".problem-meta__votes", "0 pour, 1 contre"
  end

  test "an unknown problem answers 404" do
    get problem_path(id: 0)

    assert_response :not_found
  end

  test "visitors are sent to sign in and cannot publish" do
    sign_out

    [ problems_path, new_problem_path, problem_path(problems(:vpn)) ].each do |path|
      get path
      assert_redirected_to new_session_path
    end
    assert_no_difference("Problem.count") { publish }
    assert_redirected_to new_session_path
  end
end
