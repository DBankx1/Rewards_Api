# frozen_string_literal: true

# Disabled in test to prevent throttle interference with request specs.
Rack::Attack.enabled = !Rails.env.test?

# Throttle all sign-in attempts by IP (10 per minute — covers credential stuffing at scale)
Rack::Attack.throttle("auth/sign_in/ip", limit: 10, period: 1.minute) do |req|
  req.ip if req.path == "/api/v1/auth/sign_in" && req.post?
end

# Throttle sign-in attempts per email (5 per 20 seconds — limits per-account brute force)
# Handles both JSON and form-encoded bodies so API clients using Content-Type: application/json
# are covered in addition to form-encoded test/curl requests.
Rack::Attack.throttle("auth/sign_in/email", limit: 5, period: 20.seconds) do |req|
  next unless req.path == "/api/v1/auth/sign_in" && req.post?

  email =
    if req.media_type&.include?("application/json")
      begin
        body = req.body.read
        req.body.rewind
        JSON.parse(body).dig("user", "email")
      rescue JSON::ParseError, TypeError
        nil
      end
    else
      req.params.dig("user", "email")
    end

  email.to_s.downcase.strip.presence
end

# Throttle registration attempts by IP (5 per hour — slows account-farming bots)
Rack::Attack.throttle("auth/register/ip", limit: 5, period: 1.hour) do |req|
  req.ip if req.path == "/api/v1/auth/register" && req.post?
end

# Return a consistent JSON error body instead of the plain-text Rack default.
Rack::Attack.throttled_responder = lambda do |req|
  retry_after = (req.env["rack.attack.match_data"] || {})[:period]
  [
    429,
    { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
    [{ success: false, error: { code: "RATE_LIMITED", message: "Too many requests. Please try again later." } }.to_json]
  ]
end
