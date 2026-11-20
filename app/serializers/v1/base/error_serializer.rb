# frozen_string_literal: true

module V1
  module Base
    class ErrorSerializer
      def initialize(code:, message:, errors: [])
        @code = code
        @message = message
        @errors = errors
      end

      def as_json(*)
        {
          type: "error",
          code: @code,
          message: @message,
          errors: @errors.map do |error|
            { attribute: error.attribute, code: error.type, message: error.full_message }
          end
        }
      end
    end
  end
end
