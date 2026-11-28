# frozen_string_literal: true

# == Schema Information
#
# Table name: sessions
#
#  id           :uuid             not null, primary key
#  ip_address   :string
#  last_used_at :datetime         not null
#  token        :string           not null
#  user_agent   :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  user_id      :uuid             not null
#
# Indexes
#
#  index_sessions_on_token    (token) UNIQUE
#  index_sessions_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Session < ApplicationRecord
  include PublicIdentifiable

  LAST_USED_AT_THROTTLE = 1.hour

  public_prefix :sess

  belongs_to :user

  has_secure_token

  validates :token, presence: true

  def track_usage!
    return if last_used_at.after?(LAST_USED_AT_THROTTLE.ago)

    update_column(:last_used_at, Time.current)
  end
end
