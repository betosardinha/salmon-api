# frozen_string_literal: true

module V1
  class BaseParameters
    include ActiveModel::Model
    include ActiveModel::Attributes

    def self.build!(params)
      new(params.permit(*attribute_names)).tap(&:validate!)
    end
  end
end
