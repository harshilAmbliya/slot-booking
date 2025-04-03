module JWT_CONFIG
  # Use JWT_SECRET from environment variables
  SECRET_KEY = ENV.fetch('JWT_SECRET') do
    Rails.logger.error("JWT_SECRET is not set in environment variables")
    raise 'JWT_SECRET is not set in environment variables'
  end

  def self.secret_key
    SECRET_KEY
  end
end 