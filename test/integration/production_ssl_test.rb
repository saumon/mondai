require "test_helper"
require "json"
require "open3"

# Boots the application in the production environment (in a subprocess, because the
# test environment is already loaded) to check how it behaves behind the TLS-terminating
# reverse proxy that serves https://mondai.saumon.cc.
class ProductionSslTest < ActiveSupport::TestCase
  SCRIPT = <<~'RUBY'
    get = ->(path) do
      Rack::MockRequest.new(Rails.application).get(path, "REMOTE_ADDR" => "10.0.0.1", "HTTP_HOST" => "mondai.saumon.cc")
    end
    up = get.("/up")
    home = get.("/")
    puts JSON.generate(
      up_status: up.status,
      up_location: up.headers["location"],
      home_status: home.status,
      home_hsts: home.headers["strict-transport-security"],
      mail_url_options: Rails.application.config.action_mailer.default_url_options
    )
  RUBY

  setup do
    env = { "RAILS_ENV" => "production", "SECRET_KEY_BASE_DUMMY" => "1" }
    out, err, status = Open3.capture3(env, Rails.root.join("bin/rails").to_s, "runner", SCRIPT, chdir: Rails.root.to_s)
    assert status.success?, err
    @result = JSON.parse(out.lines.last)
  end

  test "health check answers 200 over plain HTTP without redirect" do
    assert_equal 200, @result["up_status"]
    assert_nil @result["up_location"]
  end

  test "pages are served as HTTPS behind the proxy, with HSTS" do
    assert_equal 200, @result["home_status"]
    assert_match(/max-age=/, @result["home_hsts"])
  end

  test "absolute links use the public https domain" do
    assert_equal({ "host" => "mondai.saumon.cc", "protocol" => "https" }, @result["mail_url_options"])
  end
end
