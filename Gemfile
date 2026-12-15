# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in sorbet-result.gemspec
gemspec

group :development do
  gem "rake"
  gem "standard"
  gem "standard-sorbet"
  gem "sorbet", "~> 0.6"
  gem "spoom"
  gem "tapioca", require: false
end

group :development, :test do
  gem "minitest"
  gem "sorbet-runtime"

  gem "debug"
end
