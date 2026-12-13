class AddPseudoToUsers < ActiveRecord::Migration[8.1]
  # EXCEPTIONAL DATA LOSS: this migration deletes every session and every user.
  #
  # `users.pseudo` is mandatory from the start (NOT NULL), so existing accounts
  # could not be kept without inventing pseudos for them. Production holds no real
  # account, and the owner explicitly authorized wiping the application data
  # (sessions, then users because of the foreign key). Solid Cache, Queue and
  # Cable tables are untouched.
  #
  # `down` removes the column and its index; the deleted accounts are not restored.
  def up
    execute "DELETE FROM sessions"
    execute "DELETE FROM users"

    add_column :users, :pseudo, :string, null: false
    add_index :users, "lower(pseudo)", unique: true, name: "index_users_on_lower_pseudo"
  end

  def down
    remove_index :users, name: "index_users_on_lower_pseudo"
    remove_column :users, :pseudo
  end
end
