module ProblemsHelper
  # The only place that decides how a problem's author is shown. Views never
  # read `problem.user` themselves, so an anonymous author cannot leak.
  def problem_author(problem)
    if problem.authored_by?(Current.user)
      problem.anonymous? ? t("problems.author.you_anonymous") : t("problems.author.you")
    elsif problem.anonymous?
      t("problems.author.anonymous")
    else
      problem.user.pseudo
    end
  end

  def problem_category(problem)
    t("problems.categories.#{problem.category}")
  end

  def category_options
    Problem::CATEGORIES.map { |key| [ t("problems.categories.#{key}"), key ] }
  end
end
