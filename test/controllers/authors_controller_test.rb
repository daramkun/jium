require "test_helper"

class AuthorsControllerTest < ActionDispatch::IntegrationTest
  test "direct author page links back to explore and favorites list" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    author = create_user(email: "author@example.com", display_name: "Space Author")
    create_work(user: author, title: "Public", visibility: :public_visibility, status: :published)
    create_user(email: "hidden@example.com", display_name: "Hidden Author")
    sign_in reader

    get authors_url(q: "Space")

    assert_response :success
    assert_select "h2", text: "Space Author"
    assert_select "h2", text: "Hidden Author", count: 0
    assert_select "a[href='#{author_works_path(author)}']", text: "Space Author"
    assert_select "a[href='#{explore_index_path}']", text: "탐색"
    assert_select "a[href='#{work_favorites_path}']", text: "찜목록"
    assert_select "form[action='#{author_recommendation_path(author)}']", count: 0

    assert_difference -> { reader.author_favorites.count }, 1 do
      post author_favorite_url(author)
    end

    get work_favorites_url

    assert_response :success
    assert_select "h1", text: "찜목록"
    assert_select "h2", text: "Space Author"

    assert_difference -> { reader.author_favorites.count }, -1 do
      delete author_favorite_url(author)
    end
  end

  test "favorite authors route redirects to favorites list" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    sign_in reader

    get favorites_authors_url

    assert_redirected_to work_favorites_url
  end
end
