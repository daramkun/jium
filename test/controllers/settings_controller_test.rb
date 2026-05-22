require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "updates preferred locale" do
    user = create_user(email: "writer@example.com", display_name: "Writer")
    sign_in user

    get settings_url

    assert_response :success
    assert_select "select[name='user[preferred_locale]']"

    patch settings_url, params: { user: { preferred_locale: "en" } }

    assert_redirected_to settings_url
    assert_equal "en", user.reload.preferred_locale
  end

  test "deletes account" do
    user = create_user(email: "writer@example.com", display_name: "Writer")
    sign_in user

    assert_difference -> { User.count }, -1 do
      delete settings_url
    end

    assert_redirected_to root_url
  end
end
