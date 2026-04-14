class Guest::DashboardController < Guest::BaseController
  def index
    @upcoming = current_user.bookings_as_guest.where(status: :confirmed).where("check_in >= ?", Date.current).order(:check_in)
  end
end
