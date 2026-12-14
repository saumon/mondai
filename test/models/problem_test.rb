require "test_helper"

# Covers the content, categories and anonymity requirements of `problems`.
class ProblemTest < ActiveSupport::TestCase
  def build_problem(**attributes)
    Problem.new({ user: users(:one), title: "Imprimante en panne", description: "L'imprimante du 3e étage est en panne.",
                  category: "resources" }.merge(attributes))
  end

  test "a complete problem is valid" do
    assert build_problem.valid?
  end

  test "title, description and category are required" do
    problem = build_problem(title: "", description: "", category: nil)

    assert_not problem.valid?
    assert_includes problem.errors[:title], "doit être rempli(e)"
    assert_includes problem.errors[:description], "doit être rempli(e)"
    assert_includes problem.errors[:category], "n'est pas valide"
  end

  test "title must have 5 to 120 characters" do
    assert build_problem(title: "a" * 5).valid?
    assert build_problem(title: "a" * 120).valid?
    assert_not build_problem(title: "a" * 4).valid?
    assert_not build_problem(title: "a" * 121).valid?
  end

  test "description must have 10 to 5000 characters" do
    assert build_problem(description: "a" * 10).valid?
    assert build_problem(description: "a" * 5000).valid?
    assert_not build_problem(description: "a" * 9).valid?
    assert_not build_problem(description: "a" * 5001).valid?
  end

  test "a too short title gives the expected length in French" do
    problem = build_problem(title: "abc")

    problem.valid?
    assert_includes problem.errors[:title], "est trop court (au moins 5 caractères)"
  end

  test "spaces around title and description are removed" do
    problem = build_problem(title: "  Imprimante en panne  ", description: "  Rien ne sort de l'imprimante.  ")

    assert_equal "Imprimante en panne", problem.title
    assert_equal "Rien ne sort de l'imprimante.", problem.description
  end

  test "an unknown category is refused with a French message" do
    problem = build_problem(category: "unknown")

    assert_not problem.valid?
    assert_includes problem.errors[:category], "n'est pas valide"
  end

  test "the nine categories are offered in order with French labels" do
    labels = Problem::CATEGORIES.map { |key| I18n.t("problems.categories.#{key}") }

    assert_equal [
      "Organisation et processus", "Communication et management", "Charge de travail et effectifs",
      "Moyens et outils", "Locaux et environnement de travail", "Santé, sécurité et conditions de travail",
      "Formation et évolution", "Rémunération et avantages", "Autre"
    ], labels
  end

  test "a new problem is anonymous by default" do
    assert Problem.new.anonymous?
  end
end

class ProblemScoreTest < ActiveSupport::TestCase
  def score_of(problem)
    Problem.with_scores.find(problem.id)
  end

  test "a problem without votes has a score of 0" do
    problem = Problem.create!(user: users(:one), title: "Imprimante en panne", description: "Rien ne sort de l'imprimante.",
                              category: "resources")

    scored = score_of(problem)
    assert_equal [ 0, 0, 0 ], [ scored.score, scored.upvotes_count, scored.downvotes_count ]
  end

  test "score is upvotes minus downvotes" do
    Vote.create!(user: users(:three), problem: problems(:heating), value: -1)

    scored = score_of(problems(:heating))
    assert_equal [ 0, 1, 1 ], [ scored.score, scored.upvotes_count, scored.downvotes_count ]
  end

  test "top orders by score, then most recent first" do
    newer = Problem.create!(user: users(:three), title: "Badge bloqué", description: "Mon badge ne fonctionne plus.",
                            category: "premises")
    older_same_score = Problem.create!(user: users(:three), title: "Parking plein", description: "Plus aucune place libre.",
                                       category: "premises", created_at: 10.days.ago)

    assert_equal [ problems(:heating), newer, older_same_score, problems(:vpn) ], Problem.top.to_a
  end

  test "recent orders by publication date, whatever the score" do
    assert_equal [ problems(:vpn), problems(:heating) ], Problem.recent.to_a
  end
end

# Covers the comment count shown by the lists (`problems`, `problem-discussion`).
class ProblemCommentsCountTest < ActiveSupport::TestCase
  def listed(problem, scope: :top)
    Problem.public_send(scope).find { it.id == problem.id }
  end

  test "the count includes replies, and is 0 without comments" do
    %i[top recent].each do |scope|
      assert_equal 3, listed(problems(:heating), scope:).comments_count
      assert_equal 0, listed(problems(:vpn), scope:).comments_count
    end
  end

  test "comments change neither the scores nor the vote counts" do
    Vote.create!(user: users(:three), problem: problems(:heating), value: -1)
    before = listed(problems(:heating))
    2.times { Comment.create!(problem: problems(:heating), user: users(:three), body: "Encore un avis.") }

    after = listed(problems(:heating))
    assert_equal 5, after.comments_count
    assert_equal [ before.score, before.upvotes_count, before.downvotes_count ],
                 [ after.score, after.upvotes_count, after.downvotes_count ]
    assert_equal [ 0, 1, 1 ], [ after.score, after.upvotes_count, after.downvotes_count ]
  end

  test "at equal score, the most recent stays first even if the older one has comments" do
    Vote.delete_all
    Comment.create!(problem: problems(:heating), user: users(:three), body: "Toujours en panne.")

    assert_equal [ problems(:vpn), problems(:heating) ], Problem.top.to_a
  end
end
