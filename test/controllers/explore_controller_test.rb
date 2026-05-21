require "test_helper"

class ExploreControllerTest < ActionDispatch::IntegrationTest
  test "shows only public works and filters by title tag and type" do
    author = create_user(email: "author@example.com", display_name: "Author")
    public_work = create_work(user: author, title: "Space Story", visibility: :public_visibility, status: :published, work_type: :novel)
    private_work = create_work(user: author, title: "Hidden Space", visibility: :private_visibility)
    TagList.apply(public_work, "sci fi")
    TagList.apply(private_work, "sci fi")

    get explore_index_url, params: { q: "Space", tag: "sci fi", work_type: "novel" }

    assert_response :success
    assert_select "h2", text: /Space Story/
    assert_select "h2", text: /Hidden Space/, count: 0
  end
end
