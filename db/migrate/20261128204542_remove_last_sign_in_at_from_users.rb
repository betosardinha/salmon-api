class RemoveLastSignInAtFromUsers < ActiveRecord::Migration[8.1]
  def change
    remove_column :users, :last_sign_in_at, :datetime
  end
end
