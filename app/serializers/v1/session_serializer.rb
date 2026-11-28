# frozen_string_literal: true

module V1
  class SessionSerializer < Base::RecordSerializer
    attributes :ip_address,
      :user_agent,
      :last_used_at,
      :created_at,
      :current

    def current
      object == instance_options[:current_session]
    end
  end
end
