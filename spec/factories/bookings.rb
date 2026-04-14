FactoryBot.define do
  factory :booking do
    property
    association :guest, factory: :user
    check_in  { Date.current + 7 }
    check_out { Date.current + 10 }
    guests { 2 }
    status { :pending }
    waiver_accepted { true }
  end
end
