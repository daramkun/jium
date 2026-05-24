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

    get new_work_url, headers: { "Accept-Language" => "ko-KR,ko;q=0.9,en;q=0.8" }

    assert_response :success
    assert_select "option", text: "단문"
    assert_select "option", text: "비공개"
    assert_select "option", text: "초안"
    assert_select "option", text: "연재중"
    assert_select "option", text: "일부 공개", count: 0
    assert_select "textarea[name='work[description]']"

    get new_work_url(locale: :en)

    assert_response :success
    assert_select "option", text: "Short form"
    assert_select "option", text: "Private"
    assert_select "option", text: "Draft"
    assert_select "option", text: "Serializing"
    assert_select "option", text: "Invite only", count: 0
    assert_select "textarea[name='work[description]']"
  end

  test "creates updates and deletes a work" do
    sign_in @author

    assert_difference -> { Work.count }, 1 do
      assert_difference -> { WorkRevision.count }, 1 do
        post works_url, params: {
          work: {
            title: "Draft",
            description: "첫 설명",
            work_type: "short_form",
            visibility: "private_visibility",
            status: "draft"
          },
          tag_names: "essay, daily"
        }
      end
    end

    work = Work.find_by!(title: "Draft")
    assert_redirected_to work_url(work)
    assert_equal [ "daily", "essay" ], work.tags.order(:normalized_name).pluck(:normalized_name)
    assert_equal "첫 설명", work.description
    assert_equal "첫 설명", work.work_revisions.last.snapshot.fetch("description")
    assert_equal "단문 - 1", work.primary_page.display_title
    assert_equal "단문", work.default_chapter.title

    patch work_url(work), params: {
      work: { title: "Published", description: "갱신된 설명", visibility: "public_visibility", work_type: "short_form", status: "published" },
      tag_names: "essay"
    }

    assert_redirected_to edit_work_url(work)
    work.reload
    assert_equal "Published", work.title
    assert_equal "갱신된 설명", work.description
    assert_predicate work, :public_visibility?
    assert_equal 2, work.work_revisions.count
    page_id = work.primary_page.id

    assert_no_difference -> { Work.count } do
      assert_no_difference -> { Chapter.count } do
        assert_no_difference -> { Page.count } do
          delete work_url(work)
        end
      end
    end

    assert_not_nil work.reload.deleted_at
    assert_equal [ page_id ], work.all_pages.deleted.pluck(:id)
    assert_redirected_to author_works_url(@author)
  end

  test "deletes chapters by marking chapter and pages deleted" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = chapter.pages.create!(position: 1)
    sign_in @author

    assert_no_difference -> { Chapter.count } do
      assert_no_difference -> { Page.count } do
        delete work_chapter_url(work, chapter)
      end
    end

    assert_not_nil chapter.reload.deleted_at
    assert_not_nil page.reload.deleted_at
    assert_empty work.chapters.where(id: chapter.id)
    assert_redirected_to edit_work_url(work)
  end

  test "deletes pages by marking page deleted" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = chapter.pages.create!(position: 1)
    sign_in @author

    assert_no_difference -> { Page.count } do
      delete work_page_url(work, page)
    end

    assert_not_nil page.reload.deleted_at
    assert_empty chapter.pages.where(id: page.id)
    assert_redirected_to work_url(work)
  end

  test "updates page content through wysiwyg document html" do
    work = create_work(user: @author, title: "Draft")
    sign_in @author

    assert_difference -> { work.work_revisions.count }, 1 do
      patch work_page_url(work, work.primary_page), params: {
        document_html: "<p>Hello <strong>world</strong></p><blockquote>Quote</blockquote><hr>"
      }
    end

    assert_redirected_to work_page_url(work, work.primary_page)
    blocks = work.primary_page.content_blocks.order(:position)
    assert_equal [ "paragraph", "quote", "separator" ], blocks.pluck(:block_type)
    assert_equal "Hello <strong>world</strong>", blocks.first.body
  end

  test "uploads editor image and persists it through document html" do
    work = create_work(user: @author, title: "Draft")
    sign_in @author
    upload = uploaded_file("\x89PNG\r\n\x1A\npayload", "image/png", "body.png")

    assert_difference -> { ImageAttachment.count }, 1 do
      post work_page_image_attachments_url(work, work.primary_page), params: { image: upload }
    end

    assert_response :created
    payload = JSON.parse(response.body)
    attachment = ImageAttachment.find(payload.fetch("id"))
    assert_nil attachment.content_block
    assert_equal image_attachment_path(attachment), payload.fetch("url")

    patch work_page_url(work, work.primary_page), params: {
      document_html: %(<figure data-image-attachment-id="#{attachment.id}" contenteditable="false"><img src="#{payload.fetch("url")}" alt=""></figure>)
    }

    image_block = work.primary_page.content_blocks.order(:position).last
    assert_equal "image", image_block.block_type
    assert_equal image_block, attachment.reload.content_block
  end

  test "generates cover from preset settings" do
    work = create_work(user: @author, title: "Generated Cover")
    sign_in @author

    get new_work_cover_generator_url(work)

    assert_response :success
    assert_select "h1", text: "Generated Cover"
    assert_select "select[name='cover_generator[background]']"

    assert_difference -> { ImageAttachment.count }, 1 do
      assert_difference -> { work.work_revisions.count }, 1 do
        post work_cover_generator_url(work), params: {
          cover_generator: {
            title: "새 표지",
            background: "forest",
            position: "top",
            font: "nanum_myeongjo"
          }
        }
      end
    end

    assert_redirected_to edit_work_url(work)
    attachment = work.reload.cover_image_attachment
    assert_predicate attachment, :cover?
    assert_equal "image/svg+xml", attachment.content_type
    assert_match %r{\Acovers/[0-9a-f-]+-generated-cover\.svg\z}, attachment.storage_key
    assert_includes Rails.root.join("storage", "images", attachment.storage_key).read, "새 표지"
  end

  test "generated cover replaces existing cover and cover can be removed" do
    work = create_work(user: @author, title: "Replace Cover")
    previous = ImageAttachmentCreator.create_generated_cover!(user: @author, work:, content: CoverGenerator.call(title: work.title, background: "linen", position: "middle", font: "noto_serif"))
    sign_in @author

    post work_cover_generator_url(work), params: {
      cover_generator: {
        title: "다음 표지",
        background: "rose",
        position: "bottom",
        font: "noto_sans"
      }
    }

    assert_predicate previous.reload, :pending_delete?
    replacement = work.reload.cover_image_attachment
    assert_not_equal previous.id, replacement.id

    delete work_cover_url(work)

    assert_redirected_to edit_work_url(work)
    assert_nil work.reload.cover_image_attachment
    assert_predicate replacement.reload, :pending_delete?
  end

  test "prevents another user from editing a work" do
    work = create_work(user: @author, title: "Private")
    other_user = create_user(email: "other@example.com", display_name: "Other")
    sign_in other_user

    get edit_work_url(work)

    assert_redirected_to author_works_url(other_user)
  end

  test "work index is paginated" do
    12.times { |index| create_work(user: @author, title: "Work #{index}") }
    sign_in @author

    get author_works_url(@author)

    assert_response :success
    assert_select "h1", text: "내 작품"
    assert_select ".item-row", count: 10
    assert_select ".pagination a", text: "다음"

    get author_works_url(@author, page: 2)

    assert_response :success
    assert_select ".item-row", count: 2
    assert_select ".pagination a", text: "이전"
  end

  test "private work titles show lock icons based on invitations" do
    locked = create_work(user: @author, title: "Locked")
    invited = create_work(user: @author, title: "Invited")
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    invited.share_invitations.create!(inviter: @author, invitee: reader, status: :accepted)
    sign_in @author

    get author_works_url(@author)

    assert_response :success
    assert_select "h2", text: /Locked 🔒/
    assert_select "h2", text: /Invited 🔐/
  end

  test "authenticated work index redirects to the signed in author's page" do
    sign_in @author

    get works_url

    assert_redirected_to author_works_url(@author)
  end

  test "public author work page shows only public works" do
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    public_work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    public_work.update!(description: "공개 작품 설명")
    ImageAttachmentCreator.create_generated_cover!(user: @author, work: public_work, content: CoverGenerator.call(title: public_work.title, background: "forest", position: "middle", font: "noto_serif"))
    create_work(user: @author, title: "Private", visibility: :private_visibility, status: :published)
    sign_in reader

    get author_works_url(@author)

    assert_response :success
    assert_select "h1", text: "Author의 작품"
    assert_select "form[action='#{author_recommendation_path(@author)}'] button", text: "추천 0", count: 1
    assert_select "a[href='#{work_page_path(public_work, public_work.primary_page)}']", text: "Public"
    assert_select ".work-visibility-icon", count: 0
    assert_select ".work-description", text: "공개 작품 설명"
    assert_select "img.work-cover--thumbnail[src='#{image_attachment_path(public_work.reload.cover_image_attachment)}']", count: 1
    assert_select "h2", text: "Private", count: 0
    assert_select "a", text: "편집", count: 0
  end

  test "private work invitations can be removed to revoke read access" do
    work = create_work(user: @author, title: "Private")
    reader = create_user(email: "reader@example.com", display_name: "Reader")
    sign_in @author

    get edit_work_url(work)

    assert_response :success
    assert_select "h2", text: "비공개 초대"
    assert_select "h1", text: /Private 🔒/

    assert_difference -> { work.share_invitations.count }, 1 do
      post work_share_invitations_url(work), params: { email: reader.email }
    end

    invitation = work.share_invitations.find_by!(invitee: reader)
    assert_redirected_to edit_work_url(work)

    get edit_work_url(work)

    assert_select "h1", text: /Private 🔐/
    assert_select "span", text: /reader@example.com/
    assert_select "form[action='#{work_share_invitation_path(work, invitation)}'] button", text: "제거"

    sign_in reader
    get reader_url(work)
    assert_response :success

    sign_in @author
    assert_difference -> { work.share_invitations.count }, -1 do
      delete work_share_invitation_url(work, invitation)
    end

    sign_in reader
    get reader_url(work)

    assert_redirected_to root_url
  end

  test "short form work show redirects to primary page read mode" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    get work_url(work)

    assert_redirected_to work_page_url(work, work.primary_page)
  end

  test "short form work title links to primary page read mode from author list" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    get author_works_url(@author)

    assert_response :success
    assert_select "a[href='#{work_page_path(work, work.primary_page)}']", text: /Short 🔒/
    assert_select "a[href='#{work_path(work)}']", text: "Short", count: 0
    assert_select "a[href='#{edit_work_page_path(work, work.primary_page)}']", text: "페이지 편집", count: 0
  end

  test "work detail page shows non-clickable chapters and page read links" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    ImageAttachmentCreator.create_generated_cover!(user: @author, work:, content: CoverGenerator.call(title: work.title, background: "midnight", position: "top", font: "noto_sans"))
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = work.pages.create!(chapter:, position: 1)
    page.content_blocks.create!(block_type: :paragraph, position: 1, body: "본문")
    sign_in @author

    get work_url(work)

    assert_response :success
    assert_select "h2", text: "챕터와 페이지", count: 0
    assert_select "a", text: "1장", count: 0
    assert_select ".chapter-listing strong", text: "1. 1장"
    assert_select "a[href='#{edit_work_chapter_path(work, chapter)}']", text: "챕터 편집"
    assert_select "a[href='#{new_work_chapter_path(work)}']", text: "챕터 추가"
    assert_select ".page-heading .button--small[href='#{new_work_chapter_path(work)}']", text: "챕터 추가"
    assert_select "a[href='#{reader_path(work)}']", text: "전체 읽기", count: 0
    assert_select "a[href='#{new_work_page_path(work, chapter_id: chapter.id)}']", text: "페이지 추가"
    assert_select "a[href='#{work_page_path(work, page)}']", text: "1장 - 1"
    assert_select "a[href='#{edit_work_page_path(work, page)}']", text: "페이지 편집", count: 0
    assert_select "img.work-cover--detail[src='#{image_attachment_path(work.reload.cover_image_attachment)}']", count: 1
    assert_select "p", text: /블록/, count: 0
    assert_select ".chapter-listing p", text: /개 페이지/, count: 0
    assert_select "input[placeholder='챕터 제목']", count: 0
    assert_select "input[value='1장 - 1']", count: 0
  end

  test "work detail chapters are paginated" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    7.times { |index| work.chapters.create!(title: "#{index + 1}장", position: index + 1) }
    sign_in @author

    get work_url(work)

    assert_response :success
    assert_select ".chapter-listing", count: 5
    assert_select ".pagination a", text: "다음"

    get work_url(work, page: 2)

    assert_response :success
    assert_select ".chapter-listing", count: 2
    assert_select ".pagination a", text: "이전"
  end

  test "chapter new screen creates a chapter separately" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    sign_in @author

    get new_work_chapter_url(work)

    assert_response :success
    assert_select "h1", text: "챕터 추가"
    assert_select "input[placeholder='챕터 제목']"
    assert_select "input[type='number']", count: 0

    assert_difference -> { work.chapters.count }, 1 do
      post work_chapters_url(work), params: {
        chapter: { title: "새 챕터", position: 1 }
      }
    end

    chapter = work.chapters.find_by!(title: "새 챕터")
    assert_redirected_to edit_work_chapter_url(work, chapter)
  end

  test "chapter edit screen does not manage pages" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    page = work.pages.create!(chapter:, position: 1)
    sign_in @author

    get edit_work_chapter_url(work, chapter)

    assert_response :success
    assert_select "input[value='1장']"
    assert_select "a[href='#{edit_work_page_path(work, page)}']", count: 0
    assert_select "a[href='#{new_work_page_path(work, chapter_id: chapter.id)}']", count: 0
    assert_select "input[placeholder='페이지 제목']", count: 0
  end

  test "page new screen creates a page separately" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    chapter.pages.create!(position: 1)
    sign_in @author

    get new_work_page_url(work, chapter_id: chapter.id)

    assert_response :success
    assert_select "h1", text: "페이지 추가"
    assert_select "input[placeholder='페이지 제목']", count: 0
    assert_select "input[type='number']", count: 0

    assert_difference -> { chapter.pages.count }, 1 do
      post work_pages_url(work), params: {
        page: { chapter_id: chapter.id, title: "무시될 제목", position: 1 }
      }
    end

    page = chapter.pages.find_by!(position: 2)
    assert_equal "1장 - 2", page.display_title
    assert_redirected_to edit_work_page_url(work, page)
  end

  test "chapter order can be changed by patching position" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    first = work.chapters.create!(title: "1장", position: 1)
    second = work.chapters.create!(title: "2장", position: 2)
    sign_in @author

    patch work_chapter_url(work, second), params: {
      chapter: { position: 1 },
      return_to: work_path(work)
    }

    assert_redirected_to work_url(work)
    assert_equal [ second, first ], work.chapters.order(:position).to_a
  end

  test "page order can be changed by patching position" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    chapter = work.chapters.create!(title: "1장", position: 1)
    first = chapter.pages.create!(position: 1)
    second = chapter.pages.create!(position: 2)
    sign_in @author

    patch work_page_url(work, second), params: {
      page: { position: 1 },
      return_to: work_path(work)
    }

    assert_redirected_to work_url(work)
    assert_equal [ second, first ], chapter.pages.order(:position).to_a
    assert_equal "1장 - 1", second.reload.display_title
  end

  test "page edit screen renders block editor" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    get edit_work_page_url(work, work.primary_page)

    assert_response :success
    assert_select "h2", text: "본문"
    assert_select "[contenteditable='true']", count: 1
    assert_select "input[type='file'][name='image']", count: 0
    assert_select ".rich-text__hint", text: /드래그하거나 붙여넣어/
    assert_select "input[type='checkbox'][name='work[allow_reader_interactions]']"
    assert_select ".block-editor", count: 0
    assert_select "input[type='number']", count: 0
  end

  test "page show renders read mode with separate edit button" do
    work = create_work(user: @author, title: "Short")
    work.primary_page.content_blocks.first.update!(body: "Read <strong>mode</strong>")
    sign_in @author

    get work_page_url(work, work.primary_page)

    assert_response :success
    assert_select "[data-controller='reader-content']"
    assert_select ".reader-page--locked[oncontextmenu='return false']"
    assert_select "strong", text: "mode", count: 0
    assert_select ".reader-toolbar .reader-font-switch select[name=reader_font]"
    assert_select ".reader-date-line", text: /작성/
    assert_select ".reader-date-line", text: /수정/, count: 0
    assert_select ".reader-date-line time[title]"
    assert_select ".reader-date-line .datetime-display__absolute"
    assert_select ".site-header .font-switch", count: 0
    assert_select "form[action='#{work_favorite_path(work)}']", count: 0
    assert_select "form[action='#{author_recommendation_path(@author)}']", count: 0
    assert_select ".recommendation-count", text: "추천 0"
    assert_select ".reader-toolbar span.button--disabled[aria-disabled='true']", text: "이전 페이지"
    assert_select ".reader-toolbar span.button--disabled[aria-disabled='true']", text: "다음 페이지"
    assert_select ".reader-toolbar a", text: "이전 페이지", count: 0
    assert_select ".reader-toolbar a", text: "다음 페이지", count: 0
    assert_select "a[href='#{edit_work_page_path(work, work.primary_page)}']", text: "페이지 편집"
    assert_select "[contenteditable='true']", count: 0

    token = css_select("[data-reader-content-token-value]").first["data-reader-content-token-value"]
    post work_page_reader_content_url(work, work.primary_page), params: { reader_token: token }

    assert_response :success
    assert_select "strong", text: "mode"
  end

  test "page show links to previous and next pages in work order" do
    work = create_work(user: @author, title: "Novel", work_type: :novel)
    first_chapter = work.chapters.create!(title: "1장", position: 1)
    second_chapter = work.chapters.create!(title: "2장", position: 2)
    first = first_chapter.pages.create!(position: 1)
    second = first_chapter.pages.create!(position: 2)
    third = second_chapter.pages.create!(position: 1)
    sign_in @author

    get work_page_url(work, second)

    assert_response :success
    assert_select ".reader-toolbar a[href='#{work_page_path(work, first)}']", text: "이전 페이지"
    assert_select ".reader-toolbar a[href='#{work_page_path(work, third)}']", text: "다음 페이지"
    assert_select ".reader-toolbar span.button--disabled", count: 0

    get work_page_url(work, first)

    assert_response :success
    assert_select ".reader-toolbar span.button--disabled[aria-disabled='true']", text: "이전 페이지"
    assert_select ".reader-toolbar a[href='#{work_page_path(work, second)}']", text: "다음 페이지"

    get work_page_url(work, third)

    assert_response :success
    assert_select ".reader-toolbar a[href='#{work_page_path(work, second)}']", text: "이전 페이지"
    assert_select ".reader-toolbar span.button--disabled[aria-disabled='true']", text: "다음 페이지"
  end

  test "page update saves reader interaction setting" do
    work = create_work(user: @author, title: "Short")
    sign_in @author

    patch work_page_url(work, work.primary_page), params: {
      document_html: "<p>Read mode</p>",
      work: { allow_reader_interactions: "1" }
    }

    assert_redirected_to work_page_url(work, work.primary_page)
    assert_predicate work.reload, :allow_reader_interactions?

    get work_page_url(work, work.primary_page)

    assert_response :success
    assert_select ".reader-page--locked", count: 0
    assert_select "[oncontextmenu]", count: 0
  end

  private

  def uploaded_file(content, content_type, filename)
    tempfile = Tempfile.new(filename)
    tempfile.binmode
    tempfile.write(content.b)
    tempfile.rewind

    Rack::Test::UploadedFile.new(tempfile.path, content_type, true, original_filename: filename)
  end
end
