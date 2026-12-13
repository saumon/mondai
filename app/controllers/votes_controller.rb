class VotesController < ApplicationController
  before_action :set_problem

  def update
    vote = Current.user.votes.find_or_initialize_by(problem: @problem)
    vote.value = Integer(params[:value], exception: false)

    if vote.save
      vote_changed(vote.value.positive? ? "up" : "down", focus: vote.value.positive? ? "up" : "down")
    else
      vote_refused(vote.errors.full_messages.to_sentence)
    end
  end

  def destroy
    vote = Current.user.votes.find_by(problem: @problem)
    vote&.destroy
    vote_changed("removed", focus: vote && (vote.value.positive? ? "up" : "down"))
  end

  private
    def set_problem
      @problem = Problem.find(params[:problem_id])
    end

    # With JavaScript, Turbo replaces the votes and counts of the problem in
    # place and shows a confirmation. Without it, the page is loaded again.
    def vote_changed(outcome, focus:)
      respond_to do |format|
        format.turbo_stream do
          @problem = Problem.with_scores.find(@problem.id)
          @my_vote = Current.user.votes.find_by(problem: @problem)&.value
          @outcome = outcome
          @focus = focus
          render :changed
        end
        format.html { redirect_back_or_to @problem, status: :see_other }
      end
    end

    def vote_refused(message)
      respond_to do |format|
        format.turbo_stream { render :refused, locals: { message: }, status: :unprocessable_entity }
        format.html { redirect_back_or_to @problem, alert: message, status: :see_other }
      end
    end
end
