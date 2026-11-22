# frozen_string_literal: true

module Authentication
  extend ActiveSupport::Concern

  class Unauthorized < StandardError; end

  included { include ActionController::HttpAuthentication::Token::ControllerMethods }

  private attr_reader :current_session

  private def authenticate!
    @current_session = authenticate_with_http_token do |token, _options|
      Session.find_by(token:)
    end

    raise Unauthorized unless current_session
  end

  private def current_user = current_session&.user
end
