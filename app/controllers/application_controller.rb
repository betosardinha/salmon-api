# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Authentication

  rescue_from ActiveModel::ValidationError, with: :handle_validation_error
  rescue_from ActiveRecord::RecordInvalid, with: :handle_record_invalid
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActiveRecord::RecordNotUnique, with: :handle_not_unique

  rescue_from Authentication::Unauthorized, with: :handle_unauthorized

  private def handle_validation_error(exception)
    render_error(
      :unprocessable_content,
      code: "validation_failed",
      message: "Validation failed",
      errors: exception.model.errors
    )
  end

  private def handle_record_invalid(exception)
    render_error(
      :unprocessable_content,
      code: "validation_failed",
      message: "Validation failed",
      errors: exception.record.errors
    )
  end

  private def handle_not_found
    render_error(:not_found, code: "not_found", message: "Resource not found")
  end

  private def handle_not_unique
    render_error(:conflict, code: "conflict", message: "Resource already exists")
  end

  private def handle_unauthorized
    render_error(:unauthorized, code: "unauthorized", message: "Authentication required")
  end

  private def render_error(status, **)
    render status:, json: V1::Base::ErrorSerializer.new(**)
  end
end
