# Temporary workaround: remove it once Capybara ships a fix.
#
# Capybara 3.40.0 resets Chrome between tests with
#   Storage.clearDataForOrigin(origin: "*")
# and recent Chrome (159+) rejects "*" with "invalid argument: * is not a valid URL",
# which makes every system test error out in teardown.
#
# This keeps Capybara's behavior (cookies and local storage cleared between tests):
# cookies are cleared for the whole browser, storage for the test server's origin.
#
# To check whether it is still needed: delete this file and its require in
# test/application_system_test_case.rb, then run `bin/rails test:system`.
require "capybara/selenium/driver"

module CapybaraChromeResetPatch
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin: origin)) if origin
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)
