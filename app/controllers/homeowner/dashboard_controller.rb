class Homeowner::DashboardController < Homeowner::BaseController
  def index
    @properties = current_user.owned_properties.order(:name)
    @pending_bookings = Booking.joins(:property).where(properties: { owner_id: current_user.id }, status: :pending).count
  end
end
