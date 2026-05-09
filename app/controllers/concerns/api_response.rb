module ApiResponse
  extend ActiveSupport::Concern

  # Standard success response
  # @param data [Object] The main data payload
  # @param message [String] Optional success message
  # @param meta [Hash] Optional metadata (e.g., pagination info)
  # @param status [Symbol] HTTP status code (default: :ok)
  def render_success(data: nil, message: nil, meta: nil, status: :ok)
    response = { success: true }
    response[:data] = data if data.present?
    response[:message] = message if message.present?
    response[:meta] = meta if meta.present?
    render json: response, status: status
  end

  # Standard error response
  # @param code [String] Error code for programmatic handling
  # @param message [String] Human-readable error message
  # @param details [Array<String>] Optional detailed error messages
  # @param status [Symbol] HTTP status code (default: :unprocessable_entity)
  def render_error(code: nil, message: nil, details: nil, status: :unprocessable_entity)
    error_hash = {}
    error_hash[:code] = code if code.present?
    error_hash[:message] = message if message.present?
    error_hash[:details] = details if details.present?
    render json: { success: false, error: error_hash }, status: status
  end

  # Convenience methods for common responses

  def render_created(data: nil, message: "Resource created successfully")
    render_success(data: data, message: message, status: :created)
  end

  def render_no_content(message: "Resource deleted successfully")
    render_success(message: message, status: :no_content)
  end

  def render_not_found(message: "Resource not found")
    render_error(code: "NOT_FOUND", message: message, status: :not_found)
  end

  def render_unauthorized(message: "Unauthorized access")
    render_error(code: "UNAUTHORIZED", message: message, status: :unauthorized)
  end

  def render_forbidden(message: "Forbidden access")
    render_error(code: "FORBIDDEN", message: message, status: :forbidden)
  end

  def render_validation_error(model, message: "Validation failed")
    details = model.errors.full_messages
    render_error(code: "VALIDATION_ERROR", message: message, details: details, status: :unprocessable_entity)
  end

  def render_bad_request(message: "Bad request")
    render_error(code: "BAD_REQUEST", message: message, status: :bad_request)
  end

  def render_internal_server_error(message: "Internal server error")
    render_error(code: "INTERNAL_SERVER_ERROR", message: message, status: :internal_server_error)
  end
end
