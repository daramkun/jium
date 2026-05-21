require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "shows registration form" do
    get new_registration_url

    assert_response :success
    assert_select "h1", text: "가입"
  end

  test "creates user and signs in" do
    assert_difference "User.count", 1 do
      post registration_url, params: {
        user: {
          email: "writer@example.com",
          display_name: "Writer",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_redirected_to root_url
    follow_redirect!
    assert_select ".site-header__nav", text: /Writer/
  end
end
