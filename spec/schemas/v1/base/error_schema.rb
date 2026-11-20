# frozen_string_literal: true

module Schemas
  module V1
    module Base
      class ErrorSchema
        def schema
          {
            type: "object",
            properties: properties,
            required: %w[type code message errors],
            additionalProperties: false
          }
        end

        def properties
          {
            type: { type: "string", enum: [ "error" ] },
            code: { type: "string", description: "Machine readable error code, e.g. validation_failed, not_found, conflict" },
            message: { type: "string", description: "Human readable summary of the error" },
            errors: {
              type: "array",
              description: "Field level errors, empty when the error is not tied to specific attributes",
              items: {
                type: "object",
                properties: {
                  attribute: { type: "string", description: "Request field the error refers to" },
                  code: { type: "string", description: "Validation error type, e.g. blank, taken, invalid" },
                  message: { type: "string", description: "Full error message for the field" }
                },
                required: %w[attribute code message],
                additionalProperties: false
              }
            }
          }
        end
      end
    end
  end
end
