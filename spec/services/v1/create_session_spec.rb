# frozen_string_literal: true

require "rails_helper"

RSpec.describe V1::CreateSession do
  describe ".perform" do
    subject(:new_session) { described_class.perform(email:, password:, ip_address:, user_agent:) }

    let!(:user) { create(:user) }
    let(:email) { user.email }
    let(:password) { user.password }
    let(:ip_address) { Faker::Internet.ip_v4_address }
    let(:user_agent) { Faker::Internet.user_agent }

    it "creates a session" do
      expect { new_session }.to change(Session, :count).by(1)
    end

    it "returns the persisted session" do
      expect(new_session).to be_persisted.and have_attributes(user:, ip_address:, user_agent:)
    end

    it "sets the session to the user" do
      expect(new_session.user).to eq(user)
    end

    context "when the user is not found" do
      let(:email) { "johndoe@email.com" }
      let(:password) { "password123" }

      it "raises a invalid credentials error" do
        expect { new_session }.to raise_error(described_class::InvalidCredentials)
      end
    end

    context "when the user has a different password" do
      let(:password) { "password123" }

      it "raises a invalid credentials error" do
        expect { new_session }.to raise_error(described_class::InvalidCredentials)
      end
    end
  end
end
