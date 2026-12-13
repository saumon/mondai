require "test_helper"

# Covers "Polices hébergées par l'application" and the decorative ideograms
# of the `visual-identity` capability.
class VisualIdentityTest < ActionDispatch::IntegrationTest
  test "no page loads a font, stylesheet or script from another site" do
    pages = [ root_path, new_session_path, sign_up_path ]
    pages.each do |path|
      get path
      assert_no_third_party_resources(path)
    end

    sign_in_as users(:one)
    [ problems_path, new_problem_path, problem_path(problems(:vpn)), space_path ].each do |path|
      get path
      assert_no_third_party_resources(path)
    end
  end

  test "every decorative ideogram is in the font subset" do
    readme = Rails.root.join("app/assets/fonts/README.md").read
    subset = readme[/```decor-characters\n(.+?)\n```/m, 1]
    assert subset, "the character list is missing from app/assets/fonts/README.md"

    characters = I18n.t("decor").values.flatten.join.chars.uniq
    missing = characters.reject { |character| subset.include?(character) }
    assert_empty missing, "add these ideograms to the font subset: #{missing.join}"
  end

  private
    def assert_no_third_party_resources(path)
      document = Nokogiri::HTML(response.body)
      urls = document.css("link[href], script[src], img[src]").map { |node| node["href"] || node["src"] }
      urls += response.body.scan(/url\(\s*["']?(https?:[^"')]+)/).flatten
      external = urls.select { |url| url.match?(%r{\A(https?:)?//}) }
      assert_empty external, "#{path} loads third-party resources"
    end
end
