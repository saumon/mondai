# Every page of the administration area inherits from this controller.
# Visitors are sent to the sign-in form (require_authentication runs first);
# signed-in users who are not administrators get a plain 404, so the area's
# existence is not revealed.
class Admin::BaseController < ApplicationController
  before_action :require_admin

  private
    def require_admin
      raise ActionController::RoutingError, "Not Found" unless Current.user.admin?
    end
end
