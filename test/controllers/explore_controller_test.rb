require "test_helper"

class ExploreControllerTest < ActionDispatch::IntegrationTest
  test "shows only public works and filters by title tag and type" do
    author = create_user(email: "author@example.com", display_name: "Author")
    public_work = create_work(user: author, title: "Space Story", visibility: :public_visibility, status: :published, work_type: :novel)
    private_work = create_work(user: author, title: "Hidden Space", visibility: :private_visibility)
    ImageAttachmentCreator.create_generated_cover!(user: author, work: public_work, content: CoverGenerator.call(title: public_work.title, background: "linen", position: "middle", font: "noto_serif"))
    TagList.apply(public_work, "sci fi")
    TagList.apply(private_work, "sci fi")

    get explore_index_url, params: { q: "Space", tag: "sci fi", work_type: "novel" }

    assert_response :success
    assert_select "h2", text: /Space Story/
    assert_select "img.work-cover--thumbnail[src='#{image_attachment_path(public_work.reload.cover_image_attachment)}']", count: 1
    assert_select "h2", text: /Hidden Space/, count: 0
  end

  test "searches works by tag through the main query" do
    author = create_user(email: "author@example.com", display_name: "Author")
    tagged_work = create_work(user: author, title: "Plain Title", visibility: :public_visibility, status: :published)
    other_work = create_work(user: author, title: "Other Title", visibility: :public_visibility, status: :published)
    TagList.apply(tagged_work, "sci fi")
    TagList.apply(other_work, "daily")

    get explore_index_url, params: { q: "sci fi" }

    assert_response :success
    assert_select "h2", text: /Plain Title/
    assert_select "h2", text: /Other Title/, count: 0
  end

  test "searches public authors and their works on the explore page" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    author = create_user(email: "author@example.com", display_name: "Space Author")
    create_work(user: author, title: "Public", visibility: :public_visibility, status: :published)
    create_user(email: "hidden@example.com", display_name: "Hidden Author")
    sign_in reader

    get explore_index_url, params: { q: " Space " }

    assert_response :success
    assert_select "h1", text: "탐색"
    assert_select "input[name='q'][value='Space']"
    assert_select ".section-heading h2", text: "작품"
    assert_select "h2", text: "Public"
    assert_select ".section-heading h2", text: "작성자"
    assert_select "h2", text: "Space Author"
    assert_select "h2", text: "Hidden Author", count: 0
    assert_select "form[action='#{author_recommendation_path(author)}']", count: 0
    assert_select "form[action='#{author_favorite_path(author)}'] button", text: "찜"
  end

  test "links work authors to their author work page" do
    author = create_user(email: "author@example.com", display_name: "Space Author")
    other_author = create_user(email: "other@example.com", display_name: "Other Author")
    create_work(user: author, title: "Author Public", visibility: :public_visibility, status: :published)
    create_work(user: other_author, title: "Other Public", visibility: :public_visibility, status: :published)

    get explore_index_url

    assert_response :success
    assert_select "a[href='#{author_works_path(author)}']", text: "Space Author"
    assert_select "form[action='#{author_recommendation_path(author)}']", count: 0

    get author_works_url(author)

    assert_response :success
    assert_select "h1", text: "Space Author의 작품"
    assert_select "h2 a", text: "Author Public"
    assert_select "h2", text: "Other Public", count: 0
  end

  test "searches authors even when they have no public works" do
    private_author = create_user(email: "private@example.com", display_name: "Private Author")
    create_work(user: private_author, title: "Private Draft", visibility: :private_visibility)

    get explore_index_url, params: { q: "Private" }

    assert_response :success
    assert_select ".section-heading h2", text: "작품"
    assert_select ".empty-state", text: "검색 결과가 없습니다.", count: 1
    assert_select ".section-heading h2", text: "작성자"
    assert_select "h2", text: "Private Author"
    assert_select "p", text: "0개 공개 작품"
  end

  test "shows empty states when explore search has no matches" do
    get explore_index_url, params: { q: "missing" }

    assert_response :success
    assert_select ".empty-state", text: "검색 결과가 없습니다.", count: 2
  end
end
