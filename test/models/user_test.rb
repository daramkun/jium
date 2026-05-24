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
    assert_equal "writer", user.slug
  end

  test "generates unique slugs from email local part" do
    first = create_user(email: "writer@example.com", display_name: "Writer")
    second = create_user(email: "writer@another.example", display_name: "Other Writer")

    assert_equal "writer", first.slug
    assert_equal "writer-2", second.slug
  end

  test "does not generate reserved route slugs" do
    user = create_user(email: "works@example.com", display_name: "Works")

    assert_equal "works-user", user.slug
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

  test "treats existing configured admin emails as admins without saving" do
    user = create_user(email: "admin@example.com", display_name: "Admin")
    user.update_column(:role, User.roles.fetch("user"))
    previous_admin_emails = ENV["JIUM_ADMIN_EMAILS"]
    ENV["JIUM_ADMIN_EMAILS"] = "admin@example.com"

    assert_predicate user.reload, :admin?
  ensure
    ENV["JIUM_ADMIN_EMAILS"] = previous_admin_emails
  end
end
