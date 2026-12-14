class Admin::SettingsController < Admin::BaseController
  before_action :set_setting

  def show
  end

  def update
    if @setting.update(setting_params)
      redirect_to admin_settings_path, notice: t(".updated"), status: :see_other
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def set_setting
      @setting = Setting.instance
    end

    def setting_params
      params.expect(setting: [ :signup_restricted, :allowed_domains_text ])
    end
end
