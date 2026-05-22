require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "updates display preferences" do
    user = create_user(email: "writer@example.com", display_name: "Writer")
    sign_in user

    get settings_url

    assert_response :success
    assert_select "select[name='user[preferred_locale]']"
    assert_select "select[name='user[preferred_theme]']"

    patch settings_url, params: { user: { preferred_locale: "en", preferred_theme: "dark" } }

    assert_redirected_to settings_url
    user.reload
    assert_equal "en", user.preferred_locale
    assert_equal "dark", user.preferred_theme
  end

  test "header links settings and favorites list without locale switch" do
    user = create_user(email: "writer@example.com", display_name: "Writer")
    sign_in user

    get root_url

    assert_response :success
    assert_select "a[href='#{settings_path}']", text: "Writer"
    assert_select "a[href='#{work_favorites_path}']", text: "찜목록"
    assert_select "a[href='#{authors_path}']", count: 0
    assert_select ".locale-switch", count: 0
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
