module CommentsHelper
  # Comments are always signed: the author's pseudo, never the e-mail address.
  def comment_author(comment)
    comment.user.pseudo
  end

  # The only place that decides whether a comment is marked as written by the
  # problem's author. Never on an anonymous problem: the mark would reveal who
  # published it. Views never compare authors themselves.
  def comment_by_problem_author?(comment, problem)
    !problem.anonymous? && comment.user_id == problem.user_id
  end

  # Reminds the author of an anonymous problem that commenting keeps it so.
  def comment_anonymity_notice?(problem)
    problem.anonymous? && problem.authored_by?(Current.user)
  end
end
