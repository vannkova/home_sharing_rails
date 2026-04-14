FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { "password123" }
    name { "Jane Doe" }
    guest { true }
    homeowner { false }

    trait :homeowner do
      homeowner { true }
      guest { false }
    end
  end
end
