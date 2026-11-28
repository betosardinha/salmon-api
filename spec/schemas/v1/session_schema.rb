# frozen_string_literal: true

module Schemas
  module V1
    class SessionSchema
      def schema
        {
          type: "object",
          properties: properties,
          required: required,
          additionalProperties: false
        }
      end

      def required
        %w[id ip_address user_agent last_used_at created_at current]
      end

      def properties
        {
          id: { type: "string", description: "Identifier of the session, prefixed with sess_", nullable: false },
          ip_address: { type: "string", description: "IP address the session was created from", nullable: true },
          user_agent: { type: "string", description: "User agent the session was created from", nullable: true },
          last_used_at: { type: "string", format: "date-time", description: "Last time the session was used, updated at most once per hour", nullable: false },
          created_at: { type: "string", format: "date-time", description: "When the session was created", nullable: false },
          current: { type: "boolean", description: "Whether this is the session used to authenticate the request", nullable: false }
        }
      end
    end
  end
end
