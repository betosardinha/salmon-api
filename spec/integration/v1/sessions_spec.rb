# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Sessions API", type: :request do
  path "/v1/sessions" do
    post "creates a session" do
      tags "Session"
      operationId "createSession"
      consumes "application/json"
      produces "application/json"

      parameter name: :params, in: :body, schema: Schemas::V1::CreateSessionSchema.new.schema

      let!(:user) { create(:user) }
      let(:params) do
        {
          email: user.email,
          password: user.password
        }
      end

      response "201", "Create new session" do
        schema Schemas::V1::Base::RecordSchema.build(Schemas::V1::SessionSchema)

        run_test! do
          token = response.parsed_body.dig("data", "token")

          expect(Session.find_by(token:)).to have_attributes(user:)
        end
      end

      response "401", "Session with invalid credentials" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(password: "pass123") }

        run_test! do
          expect(response.parsed_body["code"]).to eq("invalid_credentials")
        end
      end

      response "422", "Session without email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(email: nil) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "email", "code" => "blank") ]
          )
        end
      end

      response "422", "Session with unformatted email" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(email: "test") }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "email", "code" => "invalid") ]
          )
        end
      end

      response "422", "Session without password" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:params) { super().merge(password: nil) }

        run_test! do
          expect(response.parsed_body).to include(
            "code" => "validation_failed",
            "errors" => [ hash_including("attribute" => "password", "code" => "blank") ]
          )
        end
      end
    end

    delete "Destroy a session" do
      tags "Session"
      operationId "destroySession"
      consumes "application/json"
      produces "application/json"
      security [ bearer_auth: [] ]


      let(:session) { create(:session) }
      let(:Authorization) { "Bearer #{session.token}" }

      response "204", "Session destroyed" do
        run_test! do
          expect(Session.exists?(session.id)).to be(false)
        end
      end

      response "401", "Without a valid token" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:Authorization) { "Bearer invalid" }

        run_test! do
          expect(response.parsed_body["code"]).to eq("unauthorized")
        end
      end
    end
  end
end
