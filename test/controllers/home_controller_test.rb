require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "shows the home page" do
    get root_url

    assert_response :success
    assert_select "h1", text: "작품을 쓰고, 정리하고, 공유하세요."
  end
end
