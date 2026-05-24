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

  test "admin can suspend users with a reason and suspended users cannot sign in" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    user = create_user(email: "user@example.com", display_name: "User")
    sign_in admin

    patch admin_user_url(user), params: {
      user: {
        role: "user",
        suspension_status: "permanently_suspended",
        suspension_reason: "운영 정책 위반"
      }
    }

    assert_redirected_to admin_users_url
    user.reload
    assert_predicate user, :suspension_permanently_suspended?
    assert_equal "운영 정책 위반", user.suspension_reason

    delete session_url
    post session_url, params: { email: user.email, password: "password123" }

    assert_response :unprocessable_entity
    assert_nil session[:user_id]
  end

  test "admin can temporarily suspend works and block public reading" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    author = create_user(email: "author@example.com", display_name: "Author")
    work = create_work(user: author, title: "Public", visibility: :public_visibility, status: :published)
    sign_in admin

    patch admin_work_url(work), params: {
      work: {
        visibility: "public_visibility",
        status: "published",
        suspension_status: "temporarily_suspended",
        suspended_until: 1.day.from_now,
        suspension_reason: "검토 중"
      }
    }

    assert_redirected_to admin_works_url
    work.reload
    assert_predicate work, :suspension_temporarily_suspended?
    assert_equal "검토 중", work.suspension_reason

    delete session_url
    get reader_url(work)

    assert_redirected_to root_url
    assert_not_includes Work.publicly_visible, work
  end

  test "normal user cannot access admin screens" do
    user = create_user(email: "user@example.com")
    sign_in user

    get admin_users_url

    assert_redirected_to root_url
  end
end
