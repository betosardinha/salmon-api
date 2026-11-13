# frozen_string_literal: true

module Schemas
  module V1
    module Base
      class RecordSchema
        def self.build(record_schema)
          {
            type: "object",
            properties: {
              id: { type: "string" },
              type: { type: "string" },
              data: record_schema.new.schema
            },
            required: %w[id type data],
            additionalProperties: false
          }
        end
      end
    end
  end
end
