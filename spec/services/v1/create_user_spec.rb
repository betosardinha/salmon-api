# frozen_string_literal: true

require "rails_helper"

RSpec.describe V1::CreateUser do
  describe ".perform" do
    subject(:new_user) { described_class.perform(name: name, email: email, password: password) }

    let(:name) { "John Doe" }
    let(:email) { "johndoe@email.com" }
    let(:password) { "password123" }

    it "creates a user" do
      expect { new_user }.to change(User, :count).by(1)
    end

    it "returns the persisted user" do
      expect(new_user).to be_persisted.and have_attributes(name:, email:)
    end

    it "sets the password" do
      expect(new_user.authenticate(password)).to eq(new_user)
    end

    context "when the email is already taken" do
      before { create(:user, email:) }

      it "raises a validation error" do
        expect { new_user }.to raise_error(ActiveRecord::RecordInvalid)
      end
    end
  end
end
