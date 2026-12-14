require "test_helper"

# Covers "Commentaires signés" and "Badge de l'auteur du problème" in
# `problem-discussion`. `heating` is anonymous (by one), `vpn` signed (by two).
class CommentsHelperTest < ActionView::TestCase
  def comment_by(user, problem)
    Comment.new(user:, problem:, body: "Un avis.")
  end

  test "a comment is signed with its author's pseudo" do
    assert_equal "bob_2", comment_author(comment_by(users(:two), problems(:heating)))
  end

  test "the author of a signed problem gets the badge, nobody else" do
    assert comment_by_problem_author?(comment_by(users(:two), problems(:vpn)), problems(:vpn))
    assert_not comment_by_problem_author?(comment_by(users(:three), problems(:vpn)), problems(:vpn))
  end

  test "the author of an anonymous problem never gets the badge" do
    assert_not comment_by_problem_author?(comment_by(users(:one), problems(:heating)), problems(:heating))
  end

  test "only the author of an anonymous problem is reminded that commenting keeps it anonymous" do
    Current.session = users(:one).sessions.create!
    assert comment_anonymity_notice?(problems(:heating))

    Current.session = users(:two).sessions.create!
    assert_not comment_anonymity_notice?(problems(:heating))
    assert_not comment_anonymity_notice?(problems(:vpn))
  end
end
