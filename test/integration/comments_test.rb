require "test_helper"

# Covers publication and refusals in `problem-discussion`, without JavaScript.
# Fixtures: on `heating` (anonymous, by one), carol comments, bob_2 replies,
# then one replies to bob_2. `vpn` (signed, by two) has no comment.
class CommentsTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:three) }

  def publish(problem, body: "Même constat de mon côté.", parent: nil)
    post problem_comments_path(problem), params: { comment: { body:, parent_id: parent&.id }.compact }
  end

  test "a first comment starts the thread and leads back to it" do
    problem = problems(:vpn)

    assert_difference -> { problem.comments.count }, 1 do
      publish problem
    end

    comment = problem.comments.last
    assert_equal users(:three), comment.user
    assert_nil comment.parent
    assert_response :see_other
    assert_redirected_to problem_path(problem, anchor: "comment_#{comment.id}")
  end

  test "the author can comment on their own problem" do
    sign_in_as users(:two)

    assert_difference -> { problems(:vpn).comments.count }, 1 do
      publish problems(:vpn)
    end
  end

  test "a reply is recorded under its parent comment" do
    parent = comments(:heating_author_reply)

    publish problems(:heating), body: "Bonne nouvelle.", parent: parent

    reply = parent.replies.sole
    assert_equal 3, reply.depth
    assert_redirected_to problem_path(problems(:heating), anchor: "comment_#{reply.id}")
  end

  test "an empty comment creates nothing and says why in French" do
    assert_no_difference "Comment.count" do
      publish problems(:heating), body: "   "
    end

    assert_redirected_to problem_path(problems(:heating), anchor: "discussion")
    assert_equal "Commentaire doit être rempli(e)", flash[:alert]
  end

  test "a too long comment creates nothing and gives the limit" do
    assert_no_difference "Comment.count" do
      publish problems(:heating), body: "a" * 2001
    end

    assert_match(/2000/, flash[:alert])
  end

  test "a reply to a comment of another problem, or to no comment, creates nothing" do
    [ comments(:heating_root).id, 0 ].each do |parent_id|
      assert_no_difference "Comment.count" do
        post problem_comments_path(problems(:vpn)), params: { comment: { body: "Hors sujet.", parent_id: } }
      end
    end
  end

  test "commenting an unknown problem answers 404" do
    assert_no_difference "Comment.count" do
      post problem_comments_path(problem_id: 0), params: { comment: { body: "Perdu." } }
    end

    assert_response :not_found
  end

  test "visitors are sent to sign in without commenting" do
    sign_out

    assert_no_difference "Comment.count" do
      publish problems(:heating)
    end
    assert_redirected_to new_session_path
  end

  test "there is no way to edit or delete a comment" do
    comment = comments(:heating_root)

    get problem_path(problems(:heating))
    assert_select "a[href*=?]", "/comments/#{comment.id}", count: 0
    assert_select "form[action*=?]", "/comments/#{comment.id}", count: 0

    assert_no_changes -> { comment.reload.body } do
      patch "/problems/#{comment.problem_id}/comments/#{comment.id}", params: { comment: { body: "Modifié" } }
    end
    assert_response :not_found
    assert_no_difference("Comment.count") { delete "/problems/#{comment.problem_id}/comments/#{comment.id}" }
    assert_response :not_found
  end

  test "too many comments in a minute are refused" do
    10.times { publish problems(:vpn) }

    assert_no_difference "Comment.count" do
      publish problems(:vpn)
    end
    assert_redirected_to problem_path(problems(:vpn), anchor: "discussion")
    assert_equal "Trop de commentaires en peu de temps. Réessayez dans une minute.", flash[:alert]
  end
end
