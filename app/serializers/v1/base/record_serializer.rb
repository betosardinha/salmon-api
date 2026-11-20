# frozen_string_literal: true

module V1
  module Base
    class RecordSerializer < ActiveModel::Serializer
      attribute :id

      def id
        object.public_id
      end

      def type
        object.model_name.element
      end
    end
  end
end
