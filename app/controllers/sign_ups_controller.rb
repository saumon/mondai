class SignUpsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to sign_up_path, alert: t("sign_ups.rate_limited") }

  def show
    @user = User.new
  end

  def create
    @user = User.sign_up(sign_up_params)
    if @user.persisted?
      start_new_session_for @user
      redirect_to problems_path
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def sign_up_params
      params.expect(user: [ :pseudo, :email_address, :password, :password_confirmation ])
    end
end
