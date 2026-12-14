class AddAdminToUsers < ActiveRecord::Migration[8.1]
  # The very first account is the administrator. On a database that already holds
  # accounts (production), that is the one with the smallest id: the owner's.
  # Raw SQL so the migration does not depend on the User class.
  def up
    add_column :users, :admin, :boolean, null: false, default: false

    execute "UPDATE users SET admin = 1 WHERE id = (SELECT MIN(id) FROM users)"
  end

  def down
    remove_column :users, :admin
  end
end
