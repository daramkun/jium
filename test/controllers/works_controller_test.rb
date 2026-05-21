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
    assert_equal "단문", work.default_chapter.title

    patch work_url(work), params: {
      work: { title: "Published", visibility: "public_visibility", work_type: "short_form", status: "published" },
      tag_names: "essay"
    }

    assert_redirected_to edit_work_url(work)
    work.reload
    assert_equal "Published", work.title
    assert_predicate work, :public_visibility?
    assert_equal 2, work.work_revisions.count

    assert_difference -> { Work.count }, -1 do
      delete work_url(work)
    end
  end

  test "updates a page block body with inline rich text" do
    work = create_work(user: @author, title: "Draft")
    block = work.primary_page.content_blocks.first
    sign_in @author

    assert_difference -> { work.work_revisions.count }, 1 do
      patch work_content_block_url(work, block), params: {
        content_block: {
          block_type: "paragraph",
          position: 1,
          body: "Hello <strong>world</strong>"
        }
      }
    end

    assert_redirected_to edit_work_page_url(work, work.primary_page)
    assert_equal "Hello <strong>world</strong>", block.reload.body
  end

  test "prevents another user from editing a work" do
    work = create_work(user: @author, title: "Private")
    other_user = create_user(email: "other@example.com", display_name: "Other")
    sign_in other_user

    get edit_work_url(work)

    assert_redirected_to works_url
  end

  test "short form edit screen links to default page editor" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    get edit_work_url(work)

    assert_response :success
    assert_select "h2", text: "본문"
    assert_select "input[placeholder='챕터 제목']", count: 0
    assert_select "a[href='#{edit_work_page_path(work, work.primary_page)}']", text: "본문 편집"
    assert_select "[contenteditable='true']", count: 0
  end

  test "novel edit screen links to chapter editor" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = work.pages.create!(chapter:, title: "첫 페이지", position: 1)
    page.content_blocks.create!(block_type: :paragraph, position: 1, body: "본문")
    sign_in @author

    get edit_work_url(work)

    assert_response :success
    assert_select "h2", text: "챕터와 페이지"
    assert_select "a[href='#{edit_work_chapter_path(work, chapter)}']", text: "챕터 편집"
    assert_select "a[href='#{new_work_chapter_path(work)}']", text: "챕터 추가"
    assert_select "input[placeholder='챕터 제목']", count: 0
    assert_select "input[value='첫 페이지']", count: 0
  end

  test "chapter new screen creates a chapter separately" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    sign_in @author

    get new_work_chapter_url(work)

    assert_response :success
    assert_select "h1", text: "챕터 추가"
    assert_select "input[placeholder='챕터 제목']"

    assert_difference -> { work.chapters.count }, 1 do
      post work_chapters_url(work), params: {
        chapter: { title: "새 챕터", position: 1 }
      }
    end

    chapter = work.chapters.find_by!(title: "새 챕터")
    assert_redirected_to edit_work_chapter_url(work, chapter)
  end

  test "chapter edit screen links to separate page creation" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = work.pages.create!(chapter:, title: "첫 페이지", position: 1)
    sign_in @author

    get edit_work_chapter_url(work, chapter)

    assert_response :success
    assert_select "input[value='1장']"
    assert_select "a[href='#{edit_work_page_path(work, page)}']", text: "페이지 편집"
    assert_select "a[href='#{new_work_page_path(work, chapter_id: chapter.id)}']", text: "페이지 추가"
    assert_select "input[placeholder='페이지 제목']", count: 0
  end

  test "page new screen creates a page separately" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    sign_in @author

    get new_work_page_url(work, chapter_id: chapter.id)

    assert_response :success
    assert_select "h1", text: "페이지 추가"
    assert_select "input[placeholder='페이지 제목']"

    assert_difference -> { chapter.pages.count }, 1 do
      post work_pages_url(work), params: {
        page: { chapter_id: chapter.id, title: "새 페이지", position: 1 }
      }
    end

    page = chapter.pages.find_by!(title: "새 페이지")
    assert_redirected_to edit_work_page_url(work, page)
  end

  test "page edit screen renders block editor" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    get edit_work_page_url(work, work.primary_page)

    assert_response :success
    assert_select "h2", text: "블록"
    assert_select "[contenteditable='true']", count: 1
  end
end
