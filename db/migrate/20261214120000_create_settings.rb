class CreateSettings < ActiveRecord::Migration[8.1]
  # One row for the whole application (see Setting.instance).
  def change
    create_table :settings do |t|
      t.boolean :signup_restricted, null: false, default: false
      t.json :allowed_domains, null: false, default: []

      t.timestamps
    end
  end
end
