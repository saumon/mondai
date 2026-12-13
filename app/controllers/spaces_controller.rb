class SpacesController < ApplicationController
  def show
    @user = Current.user
    @problems = @user.problems.with_scores.order(created_at: :desc, id: :desc).includes(:user)
  end
end
