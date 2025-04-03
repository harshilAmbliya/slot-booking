module AppSecrets
  class << self
    def jwt_secret_key
      @jwt_secret_key ||= ENV['JWT_SECRET_KEY'] || '9d33b13ee5a78ddf96c34113697e9e360ec458fdf36169afa68dc8c995df64f1c4dadc12d5c0ffc366496505f70156ed7c7919c0d19d9a8d9c03c9a6159b6bb2'
    end
  end
end 