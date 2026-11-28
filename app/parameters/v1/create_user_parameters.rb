# frozen_string_literal: true

module V1
  class CreateUserParameters < BaseParameters
    attribute :name, :string
    attribute :email, :string
    attribute :password, :string

    validates :name, :email, :password, presence: true
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
    validates :password, length: { minimum: 8 }, allow_blank: true
    validate :email_not_taken

    private def email_not_taken
      errors.add(:email, :taken) if User.exists?(email:)
    end
  end
end
