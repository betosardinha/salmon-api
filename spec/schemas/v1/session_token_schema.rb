# frozen_string_literal: true

module Schemas
  module V1
    class SessionTokenSchema < SessionSchema
      def required
        super | %w[token]
      end

      def properties
        super.merge(
          token: { type: "string", description: "Session token, used for authenticated requests", nullable: false }
        )
      end
    end
  end
end
