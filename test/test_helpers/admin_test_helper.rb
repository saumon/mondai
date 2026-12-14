module AdminTestHelper
  # Renders errors as production does (public/404.html) instead of the
  # detailed debug page the test environment shows by default.
  def without_detailed_exceptions
    env_config = Rails.application.env_config
    previous = env_config["action_dispatch.show_detailed_exceptions"]
    env_config["action_dispatch.show_detailed_exceptions"] = false
    yield
  ensure
    env_config["action_dispatch.show_detailed_exceptions"] = previous
  end
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include AdminTestHelper
end
