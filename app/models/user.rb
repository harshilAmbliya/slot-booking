class User
  include Mongoid::Document
  include Mongoid::Timestamps
  include ActiveModel::SecurePassword
  
  field :name, type: String
  field :email, type: String
  field :password_digest, type: String

  has_many :time_slots
  has_many :bookings

  # Add secure password functionality
  has_secure_password

  # Validations
  validates :name, :email, presence: true
  validates :email, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, on: :create

  # Callbacks
  before_save :downcase_email

  # Generate JWT token for user
  def generate_jwt
    begin
      payload = {
        user_id: self.id.to_s,
        email: self.email,
        exp: 24.hours.from_now.to_i
      }
      
      JWT.encode(payload, JWT_CONFIG.secret_key, 'HS256')
    rescue => e
      Rails.logger.error("JWT Generation Error: #{e.message}")
      Rails.logger.error("JWT Generation Error Backtrace: #{e.backtrace.join("\n")}")
      raise e
    end
  end

  # Class method to find user by token
  def self.find_by_token(token)
    begin
      decoded = JWT.decode(token, JWT_CONFIG.secret_key, true, algorithm: 'HS256')[0]
      User.find(decoded['user_id'])
    rescue JWT::DecodeError => e
      Rails.logger.error("JWT Decode Error: #{e.message}")
      nil
    rescue Mongoid::Errors::DocumentNotFound => e
      Rails.logger.error("User Not Found Error: #{e.message}")
      nil
    rescue => e
      Rails.logger.error("Unexpected Error in find_by_token: #{e.message}")
      nil
    end
  end

  # Method to verify password
  def verify_password(password)
    authenticate(password)
  end

  # Method to return user data without sensitive information
  def as_json(options = {})
    {
      id: self.id.to_s,
      name: self.name,
      email: self.email,
      created_at: self.created_at,
      updated_at: self.updated_at
    }
  end

  private

  # Ensure email is always downcased before saving
  def downcase_email
    self.email = email.downcase if email.present?
  end
end
