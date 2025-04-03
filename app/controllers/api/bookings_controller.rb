module Api
  class BookingsController < BaseController
    before_action :set_booking, only: [:show, :cancel]
    rescue_from Mongoid::Errors::InvalidFind, with: :handle_invalid_find
    rescue_from Mongoid::Errors::DocumentNotFound, with: :handle_not_found

    def index
      # Get current user's bookings
      bookings = current_user.bookings.order(created_at: :desc)
      render json: {
        message: "Bookings retrieved successfully",
        data: bookings.map { |booking| booking_response(booking) }
      }
    end

    def create
      Rails.logger.info("Starting booking creation with time_slot_id: #{params[:id]}")
      Rails.logger.info("Current user: #{current_user.inspect}")

      begin
        time_slot = TimeSlot.find(params[:id])
        Rails.logger.info("Found time slot: #{time_slot.inspect}")
        
        if time_slot.booked?
          Rails.logger.info("Time slot is already booked")
          return render json: {
            message: "Error creating booking",
            errors: ["This time slot is already booked"]
          }, status: :unprocessable_entity
        end

        Rails.logger.info("Creating booking for time slot")
        booking = time_slot.build_booking({
          user: current_user,
          name: current_user.name,
          email: current_user.email
        })
        
        if booking.save
          Rails.logger.info("Booking created successfully: #{booking.inspect}")
          render json: {
            message: "Booking created successfully",
            data: booking_response(booking)
          }, status: :created
        else
          Rails.logger.error("Booking validation failed: #{booking.errors.full_messages}")
          render json: {
            message: "Error creating booking",
            errors: booking.errors.full_messages
          }, status: :unprocessable_entity
        end
      rescue Mongoid::Errors::DocumentNotFound => e
        Rails.logger.error("Time slot not found: #{e.message}")
        render json: {
          message: "Error",
          errors: ["Time slot not found"]
        }, status: :not_found
      rescue => e
        Rails.logger.error("Unexpected error during booking creation: #{e.class.name}")
        Rails.logger.error("Error message: #{e.message}")
        Rails.logger.error("Backtrace: #{e.backtrace.join("\n")}")
        render json: {
          message: "Error creating booking",
          errors: ["Failed to create booking. Please try again."]
        }, status: :internal_server_error
      end
    end

    def show
      # Ensure user can only see their own bookings
      unless @booking.user_id == current_user.id
        return render json: {
          message: "Unauthorized",
          errors: ["You don't have permission to view this booking"]
        }, status: :forbidden
      end

      render json: {
        message: "Booking retrieved successfully",
        data: {
          id: @booking.id.to_s,
          user: {
            id: @booking.user.id.to_s,
            name: @booking.user.name,
            email: @booking.user.email
          },
          time_slot: {
            id: @booking.time_slot.id.to_s,
            time: @booking.time_slot.time,
            formatted_time: @booking.time_slot.time.strftime("%H:%M"),
            date: @booking.time_slot.time.strftime("%Y-%m-%d"),
            booked: @booking.time_slot.booked
          },
          created_at: @booking.created_at,
          updated_at: @booking.updated_at
        }
      }
    end

    def cancel
      # Ensure user can only cancel their own bookings
      unless @booking.user_id == current_user.id
        return render json: {
          message: "Unauthorized",
          errors: ["You don't have permission to cancel this booking"]
        }, status: :forbidden
      end

      if @booking.destroy
        render json: {
          message: "Booking cancelled successfully",
          data: nil
        }
      else
        render json: {
          message: "Error cancelling booking",
          errors: @booking.errors.full_messages
        }, status: :unprocessable_entity
      end
    end

    def user_bookings
      begin
        user = User.find(params[:user_id])
        bookings = Booking.where(user_id: user.id).order(created_at: :desc)

        render json: {
          message: "User bookings retrieved successfully",
          data: {
            user: {
              id: user.id,
              name: user.name,
              email: user.email
            },
            bookings: bookings.map { |booking| booking_response(booking) }
          }
        }
      rescue Mongoid::Errors::DocumentNotFound
        render_error("User not found")
      end
    end

    private

    def set_booking
      @booking = Booking.find(params[:id])
    rescue Mongoid::Errors::DocumentNotFound
      render json: {
        message: "Error",
        errors: ["Booking not found"]
      }, status: :not_found
    end

    def booking_response(booking)
      {
        id: booking.id.to_s,
        user: {
          id: booking.user.id.to_s,
          name: booking.user.name,
          email: booking.user.email
        },
        time_slot: {
          id: booking.time_slot.id.to_s,
          time: booking.time_slot.time,
          formatted_time: booking.time_slot.time.strftime("%H:%M"),
          date: booking.time_slot.time.strftime("%Y-%m-%d"),
          booked: booking.time_slot.booked
        },
        created_at: booking.created_at
      }
    end

    def handle_invalid_find
      render_error("Invalid ID provided")
    end

    def handle_not_found
      render_error("Resource not found")
    end

    def render_error(message, status = :unprocessable_entity)
      render json: {
        message: "Error",
        errors: [message]
      }, status: status
    end
  end
end 