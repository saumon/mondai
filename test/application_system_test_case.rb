require "test_helper"
require_relative "support/capybara_chrome_reset_patch"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Chrome's password manager checks signed-in passwords against known breaches.
  # With the fixtures' weak password it opens an alert that swallows the next
  # clicks and keystrokes at random, so it is turned off for system tests.
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_preference("credentials_enable_service", false)
    options.add_preference("profile.password_manager_enabled", false)
    options.add_preference("profile.password_manager_leak_detection", false)
  end
end
