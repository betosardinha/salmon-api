# frozen_string_literal: true

module Authentication
  extend ActiveSupport::Concern

  class Unauthorized < StandardError; end

  included { include ActionController::HttpAuthentication::Token::ControllerMethods }

  private def authenticate!
    raise Unauthorized unless current_session

    current_session.track_usage!
  end

  private def current_session
    return @current_session if defined?(@current_session)

    @current_session = authenticate_with_http_token do |token, _options|
      Session.find_by(token:)
    end
  end

  private def current_user
    current_session&.user
  end
end
