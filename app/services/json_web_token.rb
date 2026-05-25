class JsonWebToken
  ALGORITHM = "HS256"

  def self.encode(payload = {}, expires_at: nil, **claims)
    payload = payload.merge(claims)
    expires_at ||= Time.current + 10.hours
    payload = payload.merge(exp: expires_at.to_i)
    JWT.encode(payload, secret_key, ALGORITHM)
  end

  def self.decode(token)
    JWT.decode(token, secret_key, true, algorithm: ALGORITHM).first
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  def self.secret_key
    ENV.fetch("JWT_SECRET_KEY") { Rails.application.secret_key_base }
  end
end
