ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    def create_user(email: "user#{SecureRandom.hex(4)}@example.com", display_name: "User", role: :user)
      User.create!(
        email:,
        display_name:,
        role:,
        password: "password123",
        password_confirmation: "password123"
      )
    end

    def create_work(user:, title: "Work", visibility: :private_visibility, work_type: :short_form, status: :draft)
      work = user.works.create!(title:, visibility:, work_type:, status:)
      WorkInitializer.ensure_default_structure!(work)
      work
    end
  end
end

module AuthenticationTestHelpers
  def sign_in(user)
    post session_url, params: { email: user.email, password: "password123" }
  end
end

ActionDispatch::IntegrationTest.include(AuthenticationTestHelpers)
