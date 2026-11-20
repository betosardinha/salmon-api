# frozen_string_literal: true

module Schemas
  module V1
    class CreateUserSchema
      def schema
        {
          type: "object",
          properties: properties,
          required: %w[name email password],
          additionalProperties: false
        }
      end

      def properties
        {
          name: { type: "string", description: "Name of the new user", nullable: false },
          email: { type: "string", description: "Email of the new user", nullable: false },
          password: { type: "string", description: "Password of the new user", nullable: false }
        }
      end
    end
  end
end
