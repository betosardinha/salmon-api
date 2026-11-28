# frozen_string_literal: true

require "swagger_helper"

RSpec.describe "Sessions API", type: :request do
  path "/v1/sessions" do
    get "list user sessions" do
      tags "Session"
      operationId "listSessions"
      consumes "application/json"
      produces "application/json"
      security [ bearer_auth: [] ]

      let(:user) { create(:user) }
      let(:current_session) { create(:session, user:) }
      let!(:other_session) { create(:session, user:) }

      let(:Authorization) { "Bearer #{current_session.token}" }

      response "200", "Sessions listed" do
        schema Schemas::V1::Base::ListSchema.build(Schemas::V1::SessionSchema)

        before { create(:session) }

        run_test! do
          ids = response.parsed_body["data"].pluck("id")

          expect(ids).to contain_exactly(current_session.public_id, other_session.public_id)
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
        schema Schemas::V1::Base::RecordSchema.build(Schemas::V1::SessionTokenSchema)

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
  end

  path "/v1/sessions/{id}" do
    delete "Destroy session" do
      tags "Session"
      operationId "destroySession"
      consumes "application/json"
      produces "application/json"
      security [ bearer_auth: [] ]

      parameter name: :id, in: :path, type: :string

      let(:user) { create(:user) }
      let(:current_session) { create(:session, user:) }
      let!(:other_session) { create(:session, user:) }
      let(:id) { other_session.public_id }

      let(:Authorization) { "Bearer #{current_session.token}" }

      response "204", "Session destroyed" do
        run_test! do
         expect(user.sessions.pluck(:id)).to contain_exactly(current_session.id)
        end
      end

      response "401", "Without a valid token" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:Authorization) { "Bearer invalid" }

        run_test! do
          expect(response.parsed_body["code"]).to eq("unauthorized")
        end
      end

      response "404", "Session not found" do
        schema Schemas::V1::Base::ErrorSchema.new.schema

        let(:id) { "sess_123" }

        run_test! do
          expect(response.parsed_body["code"]).to eq("not_found")
        end
      end
    end
  end

  path "/v1/sessions/current" do
    delete "Destroy current session" do
      tags "Session"
      operationId "destroyCurrentSession"
      consumes "application/json"
      produces "application/json"
      security [ bearer_auth: [] ]


      let(:user) { create(:user) }
      let(:current_session) { create(:session, user:) }
      let!(:other_session) { create(:session, user:) }

      let(:Authorization) { "Bearer #{current_session.token}" }

      response "204", "Current session destroyed" do
        run_test! do
         expect(user.sessions.pluck(:id)).to contain_exactly(other_session.id)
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

  path "/v1/sessions/others" do
    delete "Destroy other sessions" do
      tags "Session"
      operationId "destroyOtherSessions"
      consumes "application/json"
      produces "application/json"
      security [ bearer_auth: [] ]

      let(:user) { create(:user) }
      let(:current_session) { create(:session, user:) }

      let(:Authorization) { "Bearer #{current_session.token}" }

      before { create(:session, user:) }

      response "204", "Other session destroyed" do
        run_test! do
         expect(user.sessions.pluck(:id)).to contain_exactly(current_session.id)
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
