class CommentsController < ApplicationController
  include ActionView::RecordIdentifier

  rate_limit to: 10, within: 1.minute, only: :create, with: -> {
    redirect_to problem_path(params[:problem_id], anchor: "discussion"), alert: t("comments.rate_limited"), status: :see_other
  }
  before_action :set_problem

  # With JavaScript, Turbo inserts the comment in the thread and resets its
  # form. Without it, the page is loaded again at the new comment.
  def create
    @comment = @problem.comments.new(comment_params.merge(user: Current.user))

    if @comment.save
      respond_to do |format|
        format.turbo_stream { @comments_count = @problem.comments.count }
        format.html { redirect_to problem_path(@problem, anchor: dom_id(@comment)), status: :see_other }
      end
    else
      respond_to do |format|
        format.turbo_stream { render :refused, status: :unprocessable_entity }
        format.html do
          redirect_to problem_path(@problem, anchor: "discussion"), alert: @comment.errors.full_messages.to_sentence, status: :see_other
        end
      end
    end
  end

  private
    def set_problem
      @problem = Problem.find(params[:problem_id])
    end

    def comment_params
      params.expect(comment: [ :body, :parent_id ])
    end
end
