class JwtService
  ALGORITHM = "HS256".freeze
  DEFAULT_EXPIRATION = 24.hours

  def self.encode(payload = {}, exp: DEFAULT_EXPIRATION.from_now, **kwargs)
    claims = payload.merge(kwargs)
    claims[:exp] = exp.to_i
    JWT.encode(claims, secret_key, ALGORITHM)
  end

  def self.decode(token)
    decoded = JWT.decode(token, secret_key, true, { algorithm: ALGORITHM })
    HashWithIndifferentAccess.new(decoded.first)
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end

  def self.secret_key
    ENV.fetch("JWT_SECRET_KEY") { Rails.application.secret_key_base }
  end
end