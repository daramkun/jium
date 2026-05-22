require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "root shows the explore page" do
    get root_url

    assert_response :success
    assert_select "h1", text: "공개 탐색"
  end

  test "uses browser locale when available" do
    get root_url, headers: { "Accept-Language" => "ko-KR,ko;q=0.9,en;q=0.8" }

    assert_response :success
    assert_select "html[lang=ko]"
  end

  test "falls back to english for unsupported browser locale" do
    get root_url, headers: { "Accept-Language" => "fr-FR,fr;q=0.9" }

    assert_response :success
    assert_select "html[lang=en]"
  end
end
