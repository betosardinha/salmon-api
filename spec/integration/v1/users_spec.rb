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
          expect(response.parsed_body["data"]).to include(
            "id" => user.public_id,
            "name" => user.name,
          )
        end
      end

      response "404", "User not found" do
        let(:id) { "user_123" }

        schema Schemas::V1::Base::ErrorSchema.new.schema

        run_test! do
          expect(response.parsed_body["code"]).to eq("not_found")
        end
      end
    end
  end

  path "/v1/users" do
    post "creates an user" do
      tags "User"
      operationId "createUser"
      consumes "application/json"
      produces "application/json"

      parameter name: :params, in: :body, schema: Schemas::V1::CreateUserSchema.new.schema

      let(:params) do
        {
          name: "Test User",
          email: "testuser@email.com",
          password: "password123"
        }
      end

      response "201", "Create new user" do
        schema Schemas::V1::Base::RecordSchema.build(Schemas::V1::UserSchema)

        run_test! do
          expect(response.parsed_body["data"]).to include(
            "name" => params[:name]
          )
        end
      end

      response "409", "User created concurrently with same email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        before do
          allow(V1::CreateUser).to receive(:perform).and_raise(ActiveRecord::RecordNotUnique)
        end

        run_test! do
          expect(response.parsed_body["code"]).to eq("conflict")
        end
      end


      response "422", "User without name" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(name: nil) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "name", "code" => "blank") ]
          )
        end
      end

      response "422", "User without email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(email: nil) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "email", "code" => "blank") ]
          )
        end
      end

      response "422", "User without password" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(password: nil) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "password", "code" => "blank") ]
          )
        end
      end

      response "422", "User with invalid email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(email: "test") }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "email", "code" => "invalid") ]
          )
        end
      end

      response "422", "User with already used email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let!(:user) { create(:user) }
        let(:params) { super().merge(email: user.email) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "email", "code" => "taken") ]
          )
        end
      end

      response "422", "User with password too long" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(password: "a" * 100) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "password", "code" => "password_too_long") ]
          )
        end
      end
    end
  end
end
