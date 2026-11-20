# frozen_string_literal: true

require "rails_helper"

RSpec.describe PublicIdentifiable do
  describe ".public_prefix" do
    it "stores the prefix as a string" do
      expect(User.public_id_prefix).to eq("user")
    end

    it "keeps prefixes separate per model" do
      expect(Session.public_id_prefix).to eq("sess")
    end
  end

  describe "#public_id" do
    it "is nil for an unsaved record" do
      expect(build(:user).public_id).to be_nil
    end

    it "is different for each record" do
      first, second = create_list(:user, 2)
      expect(first.public_id).not_to eq(second.public_id)
    end
  end

  describe ".find_by_public_id!" do
    subject(:find_user) { User.find_by_public_id!(token) }

    let!(:user) { create(:user) }
    let(:token) { user.public_id }

    it { expect(find_user).to eq(user) }

    context "when the token is nil" do
      let(:token) { nil }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when the token is blank" do
      let(:token) { "" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when the prefix belongs to another model" do
      let(:token) { "sess_123" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when the token has no prefix" do
      let(:token) { "123" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when the encoded part is not valid base64" do
      let(:token) { "user_123!!" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when the encoded part is not a uuid" do
      let(:token) { "user_#{Base64.urlsafe_encode64('invalid', padding: false)}" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end

    context "when no record has that id" do
      let(:token) { "user_123" }

      it { expect { find_user }.to raise_error(ActiveRecord::RecordNotFound) }
    end
  end
end
