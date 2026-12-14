require "test_helper"

# Covers `problem-voting`. Fixtures: `heating` (by one) has +1 from two;
# `vpn` (by two) has -1 from one. users(:three) has not voted.
class VotesTest < ActionDispatch::IntegrationTest
  def score_of(problem)
    Problem.with_scores.find(problem.id).score
  end

  def vote(problem, value)
    put problem_vote_path(problem), params: { value: }
  end

  test "a first +1 vote is recorded and raises the score by 1" do
    sign_in_as users(:three)

    assert_difference -> { score_of(problems(:heating)) }, 1 do
      vote problems(:heating), 1
    end
    assert_response :see_other
  end

  test "a -1 vote lowers the score by 1" do
    sign_in_as users(:three)

    assert_difference -> { score_of(problems(:heating)) }, -1 do
      vote problems(:heating), -1
    end
  end

  test "voting +1 twice keeps a single vote" do
    sign_in_as users(:two)

    assert_no_difference [ "Vote.count", -> { score_of(problems(:heating)) } ] do
      vote problems(:heating), 1
    end
  end

  test "an invalid value records and changes nothing" do
    sign_in_as users(:two)

    [ 0, 2, "abc" ].each do |value|
      assert_no_changes -> { Vote.order(:id).pluck(:value) } do
        vote problems(:heating), value
      end
    end
  end

  test "visitors are sent to sign in without voting" do
    assert_no_difference "Vote.count" do
      vote problems(:heating), 1
    end
    assert_redirected_to new_session_path
  end

  test "changing from +1 to -1 lowers the score by 2" do
    sign_in_as users(:two)

    assert_difference -> { score_of(problems(:heating)) }, -2 do
      vote problems(:heating), -1
    end
    assert_equal 1, Vote.where(user: users(:two), problem: problems(:heating)).count
  end

  test "cancelling removes the vote and its effect on the score" do
    sign_in_as users(:two)

    assert_difference [ "Vote.count", -> { score_of(problems(:heating)) } ], -1 do
      delete problem_vote_path(problems(:heating))
    end
  end

  test "cancelling without a vote changes nothing and shows no error" do
    sign_in_as users(:three)

    assert_no_difference "Vote.count" do
      delete problem_vote_path(problems(:heating))
    end
    follow_redirect!
    assert_select ".flash--alert .toast__text", count: 0
  end

  test "an author cannot vote on their own problem, anonymous or signed" do
    [ [ users(:one), problems(:heating) ], [ users(:two), problems(:vpn) ] ].each do |user, problem|
      sign_in_as user

      assert_no_changes -> { score_of(problem) } do
        vote problem, 1
      end
      follow_redirect!
      assert_select ".flash--alert .toast__text", "Vous ne pouvez pas voter sur votre propre problème."
    end
  end

  test "an author is not offered vote buttons on their own problem" do
    sign_in_as users(:one)

    get problem_path(problems(:heating))
    assert_select ".vote__button", count: 0

    get problem_path(problems(:vpn))
    assert_select ".vote__button", count: 2
  end

  test "a new problem starts at 0 with no vote" do
    sign_in_as users(:three)
    post problems_path, params: { problem: { title: "Parking plein", description: "Plus aucune place libre le matin.",
                                             category: "premises" } }

    follow_redirect!
    assert_select ".vote__score", "0"
    assert_select ".problem-meta__votes", "0 pour, 0 contre"
  end

  test "the score and the counts are displayed" do
    Vote.where(problem: problems(:vpn)).delete_all
    18.times do |i|
      voter = User.create!(email_address: "voter#{i}@example.com", pseudo: "voter#{i}",
                           password: "a-long-enough-password", password_confirmation: "a-long-enough-password")
      Vote.create!(user: voter, problem: problems(:vpn), value: i < 15 ? 1 : -1)
    end
    sign_in_as users(:three)

    get problem_path(problems(:vpn))

    assert_select ".vote__score", "12"
    assert_select ".problem-meta__votes", "15 pour, 3 contre"
  end

  test "my vote is highlighted in the list and on the detail page" do
    sign_in_as users(:two)

    [ problems_path, problem_path(problems(:heating)) ].each do |path|
      get path
      assert_select ".problem-item, .problem-detail", text: /Chauffage en panne/ do
        assert_select ".vote__button--up.vote__button--active[aria-pressed=true][aria-label=?]", "Soutenir ce problème"
        assert_select ".vote__button--up .vote__thumb--up[aria-hidden=true] svg"
        assert_select ".vote__button--down .vote__thumb--down[aria-hidden=true] svg"
      end
    end
  end

  test "voters are never shown" do
    sign_in_as users(:three)

    get problem_path(problems(:heating))

    # bob_2 voted and also commented: their signed comments are the only place
    # their pseudo may appear, and nothing there tells their vote.
    document = Nokogiri::HTML(response.body)
    document.css(".comment__card").each { |card| card.remove if card.at_css(".comment__author").text == "bob_2" }
    assert_no_match(/bob_2|two@example\.com/, document.to_html)
    assert_select ".comment [class*=vote]", count: 0
  end
end
