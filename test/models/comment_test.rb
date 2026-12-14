require "test_helper"

# Covers the content and tree rules of `problem-discussion` at model level.
class CommentTest < ActiveSupport::TestCase
  def comment(body: "Un avis.", parent: nil, problem: problems(:heating))
    Comment.new(problem:, user: users(:three), parent:, body:)
  end

  test "an empty comment or one made of spaces is refused, in French" do
    [ "", "   \n  " ].each do |body|
      record = comment(body:)

      assert_not record.valid?
      assert_includes record.errors.full_messages, "Commentaire doit être rempli(e)"
    end
  end

  test "spaces around the text are removed" do
    assert_equal "Un avis.", comment(body: "  Un avis. \n").body
  end

  test "2,000 characters are accepted and 2,001 refused" do
    assert comment(body: "a" * 2000).valid?

    record = comment(body: "a" * 2001)
    assert_not record.valid?
    assert_includes record.errors[:body].join, "2000"
  end

  test "a reply whose parent belongs to another problem is refused" do
    record = comment(problem: problems(:vpn), parent: comments(:heating_root))

    assert_not record.valid?
    assert_includes record.errors.full_messages, "Commentaire d'origine n'appartient pas à ce problème"
  end

  test "depth is 0 for a root comment and grows by one per level" do
    root = comment.tap(&:save!)
    assert_equal 0, root.depth

    reply = root
    5.times { reply = comment(parent: reply).tap(&:save!) }
    assert_equal 5, reply.depth
  end

  test "deleting a problem deletes its whole thread" do
    problem = problems(:heating)

    assert_difference -> { Comment.count }, -3 do
      problem.votes.delete_all
      problem.destroy!
    end
  end
end
