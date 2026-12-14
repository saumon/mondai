class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :problem, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.references :parent, foreign_key: { to_table: :comments }
      t.integer :depth, null: false, default: 0
      t.text :body, null: false

      t.timestamps
    end
    add_index :comments, %i[problem_id created_at]
  end
end
