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
    assert_select "a[href='#{admin_users_path}']", text: "사용자 관리"
    assert_select "a[href='#{admin_works_path}']", text: "작품 관리"
    assert_select "a[href='#{admin_settings_path}']", text: "서비스 설정"
  end

  test "admin user page links to work management" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    sign_in admin

    get admin_users_url

    assert_response :success
    assert_select "a[href='#{admin_works_path}']", text: "작품 관리"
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

  test "admin cannot change own role or suspension status" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    sign_in admin

    patch admin_user_url(admin), params: {
      user: {
        role: "user",
        suspension_status: "permanently_suspended",
        suspension_reason: "self lock"
      }
    }

    assert_redirected_to admin_users_url
    admin.reload
    assert_predicate admin, :admin?
    assert_predicate admin, :suspension_unsuspended?
    assert admin.suspension_reason.blank?
  end

  test "admin user management screen does not render self edit form" do
    admin = create_user(email: "admin@example.com", display_name: "Admin", role: :admin)
    create_user(email: "user@example.com", display_name: "User")
    sign_in admin

    get admin_users_url

    assert_response :success
    assert_select "form[action='#{admin_user_path(admin)}']", count: 0
    assert_select "form[action='#{admin_user_path(User.find_by!(email: "user@example.com"))}']", count: 1
    assert_select ".empty-state", text: "본인 계정은 여기에서 변경할 수 없습니다."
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
