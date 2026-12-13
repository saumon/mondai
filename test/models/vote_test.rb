require "test_helper"

# Covers the vote rules of `problem-voting` at model and database level.
class VoteTest < ActiveSupport::TestCase
  test "a user can vote +1 or -1 on someone else's problem" do
    assert Vote.new(user: users(:three), problem: problems(:heating), value: 1).valid?
    assert Vote.new(user: users(:three), problem: problems(:heating), value: -1).valid?
  end

  test "any other value is refused" do
    [ 0, 2, -2, nil ].each do |value|
      assert_not Vote.new(user: users(:three), problem: problems(:heating), value:).valid?, "#{value.inspect} accepted"
    end
  end

  test "the database refuses a value other than +1 or -1" do
    vote = Vote.new(user: users(:three), problem: problems(:heating), value: 5)

    assert_raises(ActiveRecord::StatementInvalid) { vote.save!(validate: false) }
  end

  test "a user has at most one vote per problem" do
    vote = Vote.new(user: users(:two), problem: problems(:heating), value: -1)

    assert_not vote.valid?
    assert_raises(ActiveRecord::RecordNotUnique) { vote.save!(validate: false) }
  end

  test "voting on one's own problem is refused, signed or anonymous" do
    [ [ users(:one), problems(:heating) ], [ users(:two), problems(:vpn) ] ].each do |user, problem|
      vote = Vote.new(user:, problem:, value: 1)

      assert_not vote.valid?
      assert_includes vote.errors[:base], "Vous ne pouvez pas voter sur votre propre problème."
    end
  end
end
