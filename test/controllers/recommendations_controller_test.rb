require "test_helper"

class RecommendationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @author = create_user(email: "author@example.com", display_name: "Author")
    @reader = create_user(email: "reader@example.com", display_name: "Reader")
    @work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    @page = @work.primary_page
    sign_in @reader
  end

  test "recommends and unrecommends an author" do
    assert_difference -> { Recommendation.count }, 1 do
      assert_difference -> { @author.reload.recommendations_count }, 1 do
        post author_recommendation_url(@author)
      end
    end

    assert_redirected_to author_works_url(@author)

    assert_difference -> { Recommendation.count }, -1 do
      assert_difference -> { @author.reload.recommendations_count }, -1 do
        delete author_recommendation_url(@author)
      end
    end
  end

  test "recommends a readable work and page" do
    assert_difference -> { @work.reload.recommendations_count }, 1 do
      post work_recommendation_url(@work)
    end

    assert_difference -> { @page.reload.recommendations_count }, 1 do
      post work_page_recommendation_url(@work, @page)
    end

    get reader_url(@work)
    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]
    post reader_content_url(@work), params: { reader_token: token }

    assert_response :success
    assert_select "form[action='#{work_page_recommendation_path(@work, @page)}'] button", text: "추천 취소 1"
  end

  test "does not allow recommending owned targets" do
    sign_in @author

    assert_no_difference -> { Recommendation.count } do
      post work_recommendation_url(@work)
    end

    assert_redirected_to reader_url(@work)
  end
end
