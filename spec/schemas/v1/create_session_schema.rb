# frozen_string_literal: true

module Schemas
  module V1
    class CreateSessionSchema
      def schema
        {
          type: "object",
          properties: properties,
          required: %w[email password],
          additionalProperties: false
        }
      end

      def properties
        {
          email: { type: "string", description: "User email", nullable: false },
          password: { type: "string", description: "User password", nullable: false }
        }
      end
    end
  end
end
