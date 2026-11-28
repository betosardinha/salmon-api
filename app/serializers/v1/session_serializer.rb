# frozen_string_literal: true

module V1
  class SessionSerializer < Base::RecordSerializer
    attributes :token
  end
end
