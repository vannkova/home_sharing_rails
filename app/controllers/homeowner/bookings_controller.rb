class Homeowner::BookingsController < Homeowner::BaseController
  before_action :set_booking, only: [:confirm, :decline]

  def index
    @bookings = Booking.joins(:property).where(properties: { owner_id: current_user.id }).order(check_in: :asc)
  end

  def confirm
    @booking.confirmed!
    respond_with_row
  end

  def decline
    @booking.declined!
    respond_with_row
  end

  private

  def set_booking
    @booking = Booking.joins(:property).where(properties: { owner_id: current_user.id }).find(params[:id])
  end

  def respond_with_row
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.replace(helpers.dom_id(@booking), partial: "row", locals: { booking: @booking }) }
      format.html { redirect_to homeowner_bookings_path }
    end
  end
end
