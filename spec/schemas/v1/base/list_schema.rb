# frozen_string_literal: true

module Schemas
  module V1
    module Base
      class ListSchema
        def self.build(record_schema)
          {
            type: "object",
            properties: {
              type: { type: "string", enum: [ "list" ] },
              data: { type: "array", items: record_schema.new.schema }
            },
            required: %w[type data],
            additionalProperties: false
          }
        end
      end
    end
  end
end
