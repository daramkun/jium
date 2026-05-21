require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "normalizes email and display name" do
    user = User.create!(
      email: " Writer@Example.COM ",
      display_name: "  Writer  ",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_equal "writer@example.com", user.email
    assert_equal "Writer", user.display_name
  end

  test "requires a password for local accounts" do
    user = User.new(email: "writer@example.com", display_name: "Writer")

    assert_not user.valid?
    assert_includes user.errors[:password_digest], "can't be blank"
  end

  test "authenticates by normalized email" do
    User.create!(
      email: "writer@example.com",
      display_name: "Writer",
      password: "password123",
      password_confirmation: "password123"
    )

    assert User.authenticate_by_email(" WRITER@example.com ", "password123")
    assert_not User.authenticate_by_email("writer@example.com", "wrong-password")
  end

  test "promotes configured admin emails" do
    previous_admin_emails = ENV["JIUM_ADMIN_EMAILS"]
    ENV["JIUM_ADMIN_EMAILS"] = "admin@example.com"

    user = User.create!(
      email: "Admin@Example.com",
      display_name: "Admin",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_predicate user, :admin?
  ensure
    ENV["JIUM_ADMIN_EMAILS"] = previous_admin_emails
  end
end
