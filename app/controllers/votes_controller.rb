class VotesController < ApplicationController
  before_action :set_problem

  def update
    vote = Current.user.votes.find_or_initialize_by(problem: @problem)
    vote.value = Integer(params[:value], exception: false)

    if vote.save
      redirect_back_or_to @problem, status: :see_other
    else
      redirect_back_or_to @problem, alert: vote.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def destroy
    Current.user.votes.find_by(problem: @problem)&.destroy
    redirect_back_or_to @problem, status: :see_other
  end

  private
    def set_problem
      @problem = Problem.find(params[:problem_id])
    end
end
