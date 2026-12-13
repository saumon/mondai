require "application_system_test_case"

class HomePageTest < ApplicationSystemTestCase
  test "a visitor sees the home page in French" do
    visit root_path

    assert_selector "h1", text: "Mondai"
    assert_text "Bienvenue sur Mondai."
  end
end
