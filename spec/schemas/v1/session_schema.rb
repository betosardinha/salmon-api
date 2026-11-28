# frozen_string_literal: true

module Schemas
  module V1
    class SessionSchema
      def schema
        {
          type: "object",
          properties: properties,
          required: %w[id token],
          additionalProperties: false
        }
      end

      def properties
        {
          id: { type: "string", description: "Identifier of the session, prefixed with sess_", nullable: false },
          token: { type: "string", description: "Session token, used for authenticated requests", nullable: false }
        }
      end
    end
  end
end
