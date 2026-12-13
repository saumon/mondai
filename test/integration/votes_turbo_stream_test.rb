require "test_helper"

# Covers "Vote sans rechargement de page" in `problem-voting`, server side:
# Turbo asks for a turbo-stream response and gets the parts of the page to
# replace, plus a confirmation message. Fixtures: `heating` (by one) has +1
# from two; `vpn` (by two) has -1 from one. users(:three) has not voted.
class VotesTurboStreamTest < ActionDispatch::IntegrationTest
  def stream_vote(problem, value)
    put problem_vote_path(problem), params: { value: }, as: :turbo_stream
  end

  def stream_cancel(problem)
    delete problem_vote_path(problem), as: :turbo_stream
  end

  def assert_stream(action, target)
    assert_select "turbo-stream[action=?][target=?]", action, target
  end

  test "a +1 vote replaces the votes and counts of the problem and confirms it" do
    sign_in_as users(:three)
    problem = problems(:heating)

    stream_vote problem, 1

    assert_response :ok
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_equal 1, problem.votes.find_by(user: users(:three)).value

    assert_stream "replace", "vote_problem_#{problem.id}"
    assert_select "turbo-stream[target=?] template", "vote_problem_#{problem.id}" do
      assert_select ".vote--stamped .vote__button--up.vote__button--active[aria-pressed=true][autofocus]"
      assert_select ".vote__score", "2"
      assert_select ".vote__score[data-count-up-animate-value=false]"
    end
    assert_select "turbo-stream[action=replace][target=?] template", "counts_problem_#{problem.id}",
                  text: "2 pour, 0 contre"
    assert_stream "append", "toasts"
    assert_select "turbo-stream[target=toasts] template [role=status]",
                  text: /Sceau apposé : vous soutenez ce problème\./
  end

  test "a -1 vote is confirmed as a contestation" do
    sign_in_as users(:three)

    stream_vote problems(:heating), -1

    assert_response :ok
    assert_select "turbo-stream[target=?] template .vote__button--down.vote__button--active", "vote_problem_#{problems(:heating).id}"
    assert_select "turbo-stream[target=toasts] template [role=status]", text: /Contestation enregistrée\./
  end

  test "cancelling a vote is confirmed and keeps the focus on the button" do
    sign_in_as users(:two)
    problem = problems(:heating)

    stream_cancel problem

    assert_response :ok
    assert_nil problem.votes.find_by(user: users(:two))
    assert_select "turbo-stream[target=?] template", "vote_problem_#{problem.id}" do
      assert_select ".vote__button--active", count: 0
      assert_select ".vote__button--up[autofocus]"
      assert_select ".vote__score", "0"
    end
    assert_select "turbo-stream[target=toasts] template [role=status]", text: /Vote retiré\./
  end

  test "a vote on one's own problem changes nothing and says why" do
    sign_in_as users(:one)

    assert_no_difference "Vote.count" do
      stream_vote problems(:heating), 1
    end

    assert_response :unprocessable_entity
    assert_select "turbo-stream[action=replace]", count: 0
    assert_select "turbo-stream[target=toasts] template [role=alert]",
                  text: /Vous ne pouvez pas voter sur votre propre problème\./
  end

  test "an invalid value changes nothing and says why" do
    sign_in_as users(:three)

    assert_no_difference "Vote.count" do
      stream_vote problems(:heating), 5
    end

    assert_response :unprocessable_entity
    assert_select "turbo-stream[action=replace]", count: 0
    assert_select "turbo-stream[target=toasts] template [role=alert]"
  end

  test "without JavaScript the vote still redirects back to the page" do
    sign_in_as users(:three)

    put problem_vote_path(problems(:heating)), params: { value: 1 }, headers: { "HTTP_REFERER" => problems_url(sort: "recent") }

    assert_redirected_to problems_url(sort: "recent")
    assert_equal 1, problems(:heating).votes.find_by(user: users(:three)).value
  end

  test "the page shows the scores ready to count up, and a place for messages" do
    sign_in_as users(:three)

    get problems_path

    assert_select "#toasts[aria-live=polite]"
    assert_select ".vote__score[data-controller=count-up][data-count-up-animate-value=true]", minimum: 1
  end
end
