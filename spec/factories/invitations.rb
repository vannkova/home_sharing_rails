FactoryBot.define do
  factory :invitation do
    property
    association :inviter, factory: [:user, :homeowner]
    guest_email { "guest@example.com" }
    guest_name  { "Guest" }
    message     { "Come stay!" }
    from_date   { Date.current + 30 }
    to_date     { Date.current + 35 }
    status      { :pending }
  end
end
