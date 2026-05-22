require "test_helper"

class AuthorsControllerTest < ActionDispatch::IntegrationTest
  test "searches public authors and favorites them" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    author = create_user(email: "author@example.com", display_name: "Space Author")
    create_work(user: author, title: "Public", visibility: :public_visibility, status: :published)
    create_user(email: "hidden@example.com", display_name: "Hidden Author")
    sign_in reader

    get authors_url(q: "Space")

    assert_response :success
    assert_select "h2", text: "Space Author"
    assert_select "h2", text: "Hidden Author", count: 0

    assert_difference -> { reader.author_favorites.count }, 1 do
      post author_favorite_url(author)
    end

    get favorites_authors_url

    assert_response :success
    assert_select "h1", text: "찜한 작성자"
    assert_select "h2", text: "Space Author"

    assert_difference -> { reader.author_favorites.count }, -1 do
      delete author_favorite_url(author)
    end
  end
end
