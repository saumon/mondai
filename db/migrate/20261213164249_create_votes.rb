class CreateVotes < ActiveRecord::Migration[8.1]
  def change
    create_table :votes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :problem, null: false, foreign_key: true
      t.integer :value, null: false

      t.timestamps
      t.check_constraint "value IN (-1, 1)", name: "votes_value_is_plus_or_minus_one"
    end
    add_index :votes, %i[user_id problem_id], unique: true
  end
end
