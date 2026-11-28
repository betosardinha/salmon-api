# frozen_string_literal: true

module V1
  class SessionsController < ApplicationController
    before_action :authenticate!, except: :create

    rescue_from CreateSession::InvalidCredentials, with: :handle_invalid_credentials

    def index
      render json: current_user.sessions.order(last_used_at: :desc),
        each_serializer: V1::SessionSerializer, current_session: current_session
    end

    def create
      create_session_params = V1::CreateSessionParameters.build!(params)

      session = V1::CreateSession.perform(
        email: create_session_params.email,
        password: create_session_params.password,
        ip_address: request.remote_ip,
        user_agent: request.user_agent
      )

      render status: :created, json: session, serializer: V1::SessionTokenSerializer
    end

    def destroy
      current_user.sessions.find_by_public_id!(params[:id]).destroy!

      head :no_content
    end

    def destroy_current
      current_session.destroy!

      head :no_content
    end

    def destroy_others
      current_user.sessions.where.not(id: current_session.id).destroy_all

      head :no_content
    end

    private def handle_invalid_credentials
      render_error(:unauthorized, code: "invalid_credentials", message: "Invalid email or password")
    end
  end
end
