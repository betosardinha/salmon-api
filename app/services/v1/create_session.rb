# frozen_string_literal: true

module V1
  class CreateSession < BaseService
    private attr_reader :email, :password, :ip_address, :user_agent

    class InvalidCredentials < StandardError; end

    def initialize(email:, password:, ip_address:, user_agent:)
      @email = email
      @password = password
      @ip_address = ip_address
      @user_agent = user_agent
    end

    def perform
      raise InvalidCredentials unless user

      user.sessions.create!(ip_address:, user_agent:)
    end

    private def user
      @user ||= User.authenticate_by(email:, password:)
    end
  end
end
