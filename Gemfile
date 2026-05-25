source "https://rubygems.org"

ruby "3.2.3"

gem "rails", "~> 8.0.0"
gem "pg", "~> 1.5"
gem "puma", ">= 6.0"
gem "rack-cors"
gem "bcrypt", "~> 3.1.7"
gem "jwt", "~> 2.8"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[ windows jruby ]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ]
  gem "rspec-rails", "~> 7.0"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "listen", "~> 3.9"
end

group :test do
  gem "shoulda-matchers", "~> 6.0"
end
