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
      show_domain_refusal_as_alert
      render :show, status: :unprocessable_entity
    end
  end

  private
    # A refused domain is shown like a refused sign-in: as an alert toast, not
    # in the list of field errors.
    def show_domain_refusal_as_alert
      refusal = @user.errors.where(:base, :domain_not_allowed).first
      return unless refusal

      @domain_refused = true
      flash.now[:alert] = refusal.message
      @user.errors.delete(:base, :domain_not_allowed)
    end

    def sign_up_params
      params.expect(user: [ :pseudo, :email_address, :password, :password_confirmation ])
    end
end
