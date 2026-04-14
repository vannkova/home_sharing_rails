require "rails_helper"

RSpec.describe "Public pages", type: :request do
  %w[/ /how-it-works /pricing /about /concierge /cancellation-policy].each do |path|
    it "GET #{path} returns 200" do
      get path
      expect(response).to have_http_status(:ok)
    end
  end
end
