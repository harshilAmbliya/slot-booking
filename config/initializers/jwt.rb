require 'securerandom'

module JWT_CONFIG
  class << self
    def secret_key
      @secret_key ||= AppSecrets.jwt_secret_key
    end
  end
end 