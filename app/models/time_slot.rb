class TimeSlot
  include Mongoid::Document
  include Mongoid::Timestamps
  field :time, type: Time
  field :booked, type: Mongoid::Boolean, default: false
  has_one :booking, dependent: :destroy
  belongs_to :user, optional: true

  validates :time, presence: true
  validate :future_time_only

  scope :available, -> { where(booked: false) }
  scope :booked, -> { where(booked: true) }

  def available?
    !booked
  end

  def booked?
    booked == true
  end

  def booking_details
    booking.present? ? booking : nil
  end

  def build_booking(attributes = {})
    Rails.logger.info("Building booking for time slot #{id} with attributes: #{attributes.inspect}")
    
    # Reset booking status to ensure clean state
    self.booking = nil if booking.present?
    self.booked = false
    
    # Create a new booking instance
    booking = Booking.new(attributes.merge(time_slot: self))
    Rails.logger.info("Booking created: #{booking.inspect}")
    Rails.logger.info("Booking errors: #{booking.errors.full_messages}") if booking.errors.any?
    
    booking
  end

  private

  def future_time_only
    if time.present? && time < Time.current
      errors.add(:time, "must be in the future")
    end
  end
end
