class CreateProblems < ActiveRecord::Migration[8.1]
  def change
    create_table :problems do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description, null: false
      t.string :category, null: false
      t.boolean :anonymous, null: false, default: true

      t.timestamps
    end
    add_index :problems, :created_at
  end
end
