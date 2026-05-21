require "test_helper"

class WorksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @author = create_user(email: "author@example.com", display_name: "Author")
  end

  test "requires authentication for author work list" do
    get works_url

    assert_redirected_to new_session_url
  end

  test "new work form shows translated enum labels" do
    sign_in @author

    get new_work_url

    assert_response :success
    assert_select "option", text: "단문"
    assert_select "option", text: "비공개"
    assert_select "option", text: "초안"
    assert_select "option", text: "연재중"

    get new_work_url(locale: :en)

    assert_response :success
    assert_select "option", text: "Short form"
    assert_select "option", text: "Private"
    assert_select "option", text: "Draft"
    assert_select "option", text: "Serializing"
  end

  test "creates updates and deletes a work" do
    sign_in @author

    assert_difference -> { Work.count }, 1 do
      assert_difference -> { WorkRevision.count }, 1 do
        post works_url, params: {
          work: {
            title: "Draft",
            work_type: "short_form",
            visibility: "private_visibility",
            status: "draft"
          },
          tag_names: "essay, daily"
        }
      end
    end

    work = Work.find_by!(title: "Draft")
    assert_equal [ "daily", "essay" ], work.tags.order(:normalized_name).pluck(:normalized_name)
    assert_equal "본문", work.primary_page.title

    patch work_url(work), params: {
      work: { title: "Published", visibility: "public_visibility", work_type: "short_form", status: "published" },
      tag_names: "essay",
      body: "Hello <strong>world</strong>"
    }

    assert_redirected_to edit_work_url(work)
    work.reload
    assert_equal "Published", work.title
    assert_predicate work, :public_visibility?
    assert_equal "Hello <strong>world</strong>", work.primary_page.content_blocks.first.body
    assert_equal 2, work.work_revisions.count

    assert_difference -> { Work.count }, -1 do
      delete work_url(work)
    end
  end

  test "prevents another user from editing a work" do
    work = create_work(user: @author, title: "Private")
    other_user = create_user(email: "other@example.com", display_name: "Other")
    sign_in other_user

    get edit_work_url(work)

    assert_redirected_to works_url
  end
end
