# frozen_string_literal: true

module V1
  class CreateUser < BaseService
    private attr_reader :name, :email, :password

    def initialize(name:, email:, password:)
      @name = name
      @email = email
      @password = password
    end

    def perform
      User.create!(name: name, email: email, password: password)
    end
  end
end
