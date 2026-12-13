require "test_helper"

# Covers the `localization` spec: French only, Rails messages in French,
# Paris time for display and UTC for storage.
class LocalizationTest < ActiveSupport::TestCase
  class Subject
    include ActiveModel::Model

    attr_accessor :name

    validates :name, presence: true
  end

  test "French is the default and only available locale" do
    assert_equal :fr, I18n.default_locale
    assert_equal [ :fr ], I18n.available_locales
  end

  test "a locale other than French cannot be activated" do
    assert_raises(I18n::InvalidLocale) { I18n.locale = :en }
    assert_equal :fr, I18n.locale
  end

  test "a view using a missing translation key fails" do
    error = assert_raises(ActionView::Template::Error) do
      ApplicationController.render(inline: "<%= t('localization_test.missing_key') %>")
    end
    assert_kind_of I18n::MissingTranslationData, error.cause
  end

  test "validation messages are in French" do
    subject = Subject.new
    assert_not subject.valid?
    assert_includes subject.errors.full_messages, "Name doit être rempli(e)"
  end

  test "long dates show the month in French" do
    assert_equal "15 janvier 2026", I18n.l(Date.new(2026, 1, 15), format: :long)
  end

  test "times are displayed in Paris time" do
    stored = Time.utc(2026, 1, 15, 12, 0)
    assert_equal "13:00", I18n.l(stored.in_time_zone, format: "%H:%M")
  end

  test "times are stored in UTC" do
    connection = ActiveRecord::Base.connection
    connection.create_table(:localization_probes, temporary: true) { |t| t.datetime :at }
    probe = Class.new(ActiveRecord::Base) { self.table_name = "localization_probes" }

    probe.create!(at: Time.zone.local(2026, 1, 15, 13, 0))

    raw = connection.select_value("SELECT at FROM localization_probes")
    assert_match(/\A2026-01-15 12:00:00/, raw)
  ensure
    connection&.drop_table(:localization_probes, temporary: true, if_exists: true)
  end
end
