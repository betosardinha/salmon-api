# frozen_string_literal: true

module Schemas
  module V1
    class UserSchema
      def schema
        {
          type: "object",
          properties: properties,
          required: %w[id name],
          additionalProperties: false
        }
      end

      def properties
        {
          id: { type: "string", description: "Identifier of the user, prefixed with user_", nullable: false },
          name: { type: "string", description: "Name of the user", nullable: false }
        }
      end
    end
  end
end
