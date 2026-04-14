require 'database_cleaner/active_record'

# In Docker the container-internal `db` host trips DatabaseCleaner's "remote URL"
# safeguard. Rails test env isolates us from prod, so opt in.
DatabaseCleaner.allow_remote_database_url = true

RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.strategy = :truncation
    DatabaseCleaner.clean_with(:truncation)
  end

  config.around(:each) do |example|
    DatabaseCleaner.cleaning { example.run }
  end
end
