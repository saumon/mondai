require "test_helper"

# Covers "Publication sans rechargement de page" in `problem-discussion`,
# server side. Fixtures: on `heating`, carol comments, bob_2 replies, then one
# replies to bob_2. `vpn` (signed, by two) has no comment.
class CommentsTurboStreamTest < ActionDispatch::IntegrationTest
  include ActionView::RecordIdentifier

  setup { sign_in_as users(:three) }

  def stream_publish(problem, body: "Même constat ici.", parent: nil)
    post problem_comments_path(problem), params: { comment: { body:, parent_id: parent&.id }.compact }, as: :turbo_stream
  end

  def assert_stream(action, target, **options, &)
    assert_select "turbo-stream[action=?][target=?]", action, target, **options, &
  end

  test "a first comment is appended to the thread, counted, and confirmed" do
    problem = problems(:vpn)

    stream_publish problem

    assert_response :ok
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    comment = problem.comments.sole
    assert_stream "append", dom_id(problem, :comments) do
      assert_select "template li##{dom_id(comment)} .comment__body", "Même constat ici."
    end
    assert_stream "replace", dom_id(problem, :comments_count) do
      assert_select "template .discussion__count", "1 commentaire"
    end
    assert_stream "remove", dom_id(problem, :discussion_empty)
    assert_stream "replace", dom_id(problem, :comment_form) do
      assert_select "template textarea", text: ""
    end
    assert_select "turbo-stream[target=toasts] template [role=status]", text: /Commentaire publié\./
  end

  test "a reply is appended under its parent and closes its form" do
    parent = comments(:heating_author_reply)

    stream_publish problems(:heating), body: "Quatrième niveau.", parent: comments(:heating_author_reply).then {
      Comment.create!(problem: problems(:heating), user: users(:two), parent: it, body: "Troisième niveau.")
    }

    assert_response :ok
    third = parent.replies.sole
    fourth = third.replies.sole
    assert_stream "append", dom_id(third, :replies) do
      assert_select "template li##{dom_id(fourth)} .comment__context", "en réponse à bob_2"
    end
    assert_stream "replace", dom_id(third, :reply) do
      assert_select "template details:not([open]) textarea", text: ""
    end
    assert_stream "replace", dom_id(problems(:heating), :comments_count) do
      assert_select "template .discussion__count", "5 commentaires"
    end
  end

  test "an invalid comment keeps the text, shows the errors and records nothing" do
    assert_no_difference "Comment.count" do
      stream_publish problems(:heating), body: "a" * 2001
    end

    assert_response :unprocessable_entity
    assert_stream "replace", dom_id(problems(:heating), :comment_form) do
      assert_select "template .form__errors[role=alert]", /2000/
      assert_select "template textarea[aria-invalid=true]", text: "a" * 2001
    end
    assert_select "turbo-stream[action=append]", count: 1
    assert_select "turbo-stream[target=toasts] template [role=alert]", text: /2000/
  end

  test "an invalid reply comes back in its open form" do
    parent = comments(:heating_root)

    stream_publish problems(:heating), body: " ", parent: parent

    assert_response :unprocessable_entity
    assert_stream "replace", dom_id(parent, :reply) do
      assert_select "template details[open] .form__errors"
    end
  end

  test "a reply to a comment of another problem changes nothing on the page" do
    assert_no_difference "Comment.count" do
      stream_publish problems(:vpn), parent: comments(:heating_root)
    end

    assert_response :unprocessable_entity
    assert_select "turbo-stream[action=replace]", count: 0
    assert_select "turbo-stream[target=toasts] template [role=alert]", text: /n'appartient pas à ce problème/
  end
end
