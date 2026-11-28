# frozen_string_literal: true

module V1
  class SessionsController < ApplicationController
    before_action :authenticate!, only: :destroy

    rescue_from CreateSession::InvalidCredentials, with: :handle_invalid_credentials

    def create
      create_session_params = V1::CreateSessionParameters.build!(params)

      session = V1::CreateSession.perform(
        email: create_session_params.email,
        password: create_session_params.password,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )

      render status: :created, json: session, serializer: V1::SessionSerializer
    end

    def destroy
      current_session.destroy!

      head :no_content
    end

    private def handle_invalid_credentials
      render_error(:unauthorized, code: "invalid_credentials", message: "Invalid email or password")
    end
  end
end
