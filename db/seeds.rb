# Records required in every environment go here; there are none yet.
# The code must stay idempotent: `bin/rails db:seed` can run at any time.

# Sample data for one environment only, e.g. db/seeds/development.rb.
environment_seeds = Rails.root.join("db/seeds/#{Rails.env}.rb")
load environment_seeds if environment_seeds.exist?
