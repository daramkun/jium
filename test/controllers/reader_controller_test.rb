require "test_helper"

class ReaderControllerTest < ActionDispatch::IntegrationTest
  setup do
    @author = create_user(email: "author@example.com", display_name: "Author")
    @reader = create_user(email: "reader@example.com", display_name: "Reader")
  end

  test "blocks private works from anonymous readers" do
    work = create_work(user: @author, title: "Private")

    get reader_url(work)

    assert_redirected_to root_url
  end

  test "renders public work shell without initial body content" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    work.update!(description: "공개 설명")
    work.primary_page.content_blocks.first.update!(body: "Hello <script>alert(1)</script><strong>safe</strong>")

    get reader_url(work)

    assert_response :success
    assert_select "h1", text: "Public"
    assert_select ".work-description", text: "공개 설명"
    assert_select "[data-controller='reader-content']"
    assert_select ".reader-actions form[action='#{author_recommendation_path(@author)}']", count: 0
    assert_select ".reader-actions .recommendation-count", text: "추천 0"
    assert_select ".reader-block", count: 0
    assert_no_match "Hello", response.body
  end

  test "renders public work content through token protected endpoint" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    work.primary_page.content_blocks.first.update!(body: "Hello <script>alert(1)</script><strong>safe</strong>")

    get reader_url(work)
    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]

    assert_difference -> { ReaderAccessLog.where(work:).count }, 1 do
      assert_difference -> { work.primary_page.reload.views_count }, 1 do
        post reader_content_url(work), params: { reader_token: token }
      end
    end

    assert_response :success
    assert_select ".reader-block script", count: 0
    assert_select "strong", text: "safe"
    assert_select ".reader-page-meta", text: /작성/
    assert_select ".reader-page-meta", text: /수정/, count: 0
    assert_select ".reader-page-meta", text: /조회 1/
    assert_select ".reader-page-meta time[title]"
    assert_select ".reader-page-meta .datetime-display__absolute"
    assert_select ".reader-fingerprint"
  end

  test "increments every page view when rendering full work content" do
    work = create_work(user: @author, title: "Novel", visibility: :public_visibility, status: :published, work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    first_page = chapter.pages.create!(position: 1)
    second_page = chapter.pages.create!(position: 2)

    get reader_url(work)
    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]

    assert_difference -> { first_page.reload.views_count }, 1 do
      assert_difference -> { second_page.reload.views_count }, 1 do
        post reader_content_url(work), params: { reader_token: token }
      end
    end

    assert_response :success
    assert_select ".reader-page-meta", text: /조회 1/, count: 2
  end

  test "counts each page only once per ip address" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    page = work.primary_page

    get reader_url(work)
    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]

    assert_difference -> { page.reload.views_count }, 1 do
      post reader_content_url(work), params: { reader_token: token }
    end

    assert_no_difference -> { page.reload.views_count } do
      post reader_content_url(work), params: { reader_token: token }
    end

    assert_response :success
    assert_select ".reader-page-meta", text: /조회 1/
  end

  test "increments a single page view through page content endpoint" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    page = work.primary_page

    get reader_url(work)
    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]

    assert_difference -> { page.reload.views_count }, 1 do
      post reader_content_url(work), params: { reader_token: token }
    end

    sign_in @author
    get work_page_url(work, page)
    page_token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]

    assert_select "[data-reader-content-target='viewsCount']", text: "조회 1"
    assert_no_difference -> { page.reload.views_count } do
      post work_page_reader_content_url(work, page), params: { reader_token: page_token }
    end

    assert_response :success
    assert_equal "1", response.headers["X-Page-Views-Count"]
  end

  test "blocks content endpoint without reader token" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)

    post reader_content_url(work)

    assert_response :forbidden
  end

  test "allows accepted invited reader to private work" do
    work = create_work(user: @author, title: "Invited", visibility: :private_visibility)
    work.share_invitations.create!(inviter: @author, invitee: @reader, status: :accepted)
    sign_in @reader

    get reader_url(work)

    assert_response :success
  end
end
