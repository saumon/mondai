class ProblemsController < ApplicationController
  def index
    @sort = params[:sort] == "recent" ? "recent" : "top"
    @problems = (@sort == "recent" ? Problem.recent : Problem.top).includes(:user)
    @my_votes = my_votes_on(@problems)
  end

  def show
    @problem = Problem.with_scores.includes(:user).find(params[:id])
    @my_votes = my_votes_on([ @problem ])
    # The whole thread in one query, shown as a tree by the views.
    @comments = @problem.comments.includes(:user).order(:created_at, :id).group_by(&:parent_id)
  end

  def new
    @problem = Problem.new
  end

  def create
    @problem = Current.user.problems.new(problem_params)
    if @problem.save
      redirect_to @problem, notice: t(".published"), flash: { stamped: true }
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def problem_params
      params.expect(problem: [ :title, :description, :category, :anonymous ])
    end

    def my_votes_on(problems)
      Current.user.votes.where(problem_id: problems.map(&:id)).pluck(:problem_id, :value).to_h
    end
end
