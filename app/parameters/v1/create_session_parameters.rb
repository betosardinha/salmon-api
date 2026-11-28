# frozen_string_literal: true

module V1
  class CreateSessionParameters < BaseParameters
    attribute :email, :string
    attribute :password, :string

    validates :email, :password, presence: true
    validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  end
end
