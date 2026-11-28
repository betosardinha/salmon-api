class AddLastUsedAtToSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :sessions, :last_used_at, :datetime, null: false, default: -> { "CURRENT_TIMESTAMP" }
  end
end
