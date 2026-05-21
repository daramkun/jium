require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "shows login form" do
    get new_session_url

    assert_response :success
    assert_select "h1", text: "로그인"
  end

  test "signs in and out" do
    User.create!(
      email: "writer@example.com",
      display_name: "Writer",
      password: "password123",
      password_confirmation: "password123"
    )

    post session_url, params: { email: "writer@example.com", password: "password123" }

    assert_redirected_to root_url
    follow_redirect!
    assert_select ".site-header__nav", text: /Writer/

    delete session_url

    assert_redirected_to root_url
    follow_redirect!
    assert_select ".site-header__nav", text: /가입/
  end

  test "rejects invalid credentials" do
    post session_url, params: { email: "missing@example.com", password: "password123" }

    assert_response :unprocessable_entity
    assert_select ".flash--alert", text: "이메일 또는 비밀번호가 올바르지 않습니다."
  end
end
