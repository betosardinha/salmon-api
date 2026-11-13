# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Users API", type: :request do
  path "/v1/users/{id}" do
    get "retrieves an user" do
      tags "User"
      operationId "getUser"
      consumes "application/json"
      produces "application/json"

      parameter name: :id, in: :path, type: :string

      response "200", "Valid user" do
        let(:user) { create(:user) }
        let(:id) { user.public_id }

        schema Schemas::V1::Base::RecordSchema.build(Schemas::V1::UserSchema)

        run_test! do
          response_data = JSON.parse(response.body)["data"]

          expect(response_data).to include(
            "id" => user.public_id,
            "name" => user.name
          )
        end
      end
    end
  end
end
