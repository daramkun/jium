require "test_helper"

class WorkFavoritesControllerTest < ActionDispatch::IntegrationTest
  test "favorites and unfavorites public work" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    author = create_user(email: "author@example.com", display_name: "Author")
    work = create_work(user: author, title: "Public", visibility: :public_visibility, status: :published)
    ImageAttachmentCreator.create_generated_cover!(user: author, work:, content: CoverGenerator.call(title: work.title, background: "rose", position: "bottom", font: "nanum_gothic"))
    sign_in reader

    get explore_index_url

    assert_response :success
    assert_select "form[action='#{work_favorite_path(work)}'] button", text: "찜"

    assert_difference -> { reader.work_favorites.count }, 1 do
      post work_favorite_url(work)
    end

    assert_difference -> { reader.author_favorites.count }, 1 do
      post author_favorite_url(author)
    end

    get work_favorites_url

    assert_response :success
    assert_select "h1", text: "찜목록"
    assert_select ".section-heading h2", text: "작품"
    assert_select "h2", text: "Public"
    assert_select "img.work-cover--thumbnail[src='#{image_attachment_path(work.reload.cover_image_attachment)}']", count: 1
    assert_select "form[action='#{work_favorite_path(work)}'] button", text: "찜 해제"
    assert_select ".section-heading h2", text: "작성자"
    assert_select "h2", text: "Author"
    assert_select "form[action='#{author_favorite_path(author)}'] button", text: "찜 해제"

    assert_difference -> { reader.work_favorites.count }, -1 do
      delete work_favorite_url(work)
    end
  end
end
