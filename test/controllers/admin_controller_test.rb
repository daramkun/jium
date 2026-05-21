require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  test "admin can grant roles and see settings" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    user = create_user(email: "user@example.com", display_name: "User")
    sign_in admin

    patch admin_user_url(user), params: { user: { role: "admin" } }

    assert_redirected_to admin_users_url
    assert_predicate user.reload, :admin?

    get admin_settings_url

    assert_response :success
    assert_select "dt", text: "image_storage_provider"
  end

  test "normal user cannot access admin screens" do
    user = create_user(email: "user@example.com")
    sign_in user

    get admin_users_url

    assert_redirected_to root_url
  end
end
