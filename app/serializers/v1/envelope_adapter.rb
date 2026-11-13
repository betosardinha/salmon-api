# frozen_string_literal: true

module V1
  class EnvelopeAdapter < ActiveModelSerializers::Adapter::Attributes
    def serializable_hash(options = nil)
      data = super

      if serializer.respond_to?(:each)
        { type: "list", data: }
      else
        { id: data[:id], type: serializer.type, data: }
      end
    end
  end
end
