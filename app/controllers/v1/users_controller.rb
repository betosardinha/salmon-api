# frozen_string_literal: true

module V1
  class UsersController < ApplicationController
    def show
      user = User.find_by_public_id!(params[:id])

      render json: user, serializer: V1::UserSerializer
    end

    def create
      create_user_params = V1::CreateUserParameters.build!(params)

      user = V1::CreateUser.perform(
        name: create_user_params.name,
        email: create_user_params.email,
        password: create_user_params.password
      )

      render status: :created, json: user, serializer: V1::UserSerializer
    end
  end
end
