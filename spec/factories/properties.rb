FactoryBot.define do
  factory :property do
    association :owner, factory: [:user, :homeowner]
    name { "Mountain Cabin" }
    location { "Aspen, Colorado" }
    property_type { "Cabin" }
    description { "Cosy retreat" }
    beds { 3 }
    baths { 2 }
    max_guests { 6 }
    image_url { "https://example.com/img.jpg" }
    lat { 39.1911 }
    lng { -106.8175 }
    amenities { %w[WiFi Fireplace] }
    house_rules { ["No smoking"] }
    departure_instructions { ["Run dishwasher"] }
  end

  factory :service_contact do
    property
    role { "Plumber" }
    name { "Mike" }
    phone { "555-0100" }
  end
end
