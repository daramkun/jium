require "test_helper"

class WorkDomainModelsTest < ActiveSupport::TestCase
  setup do
    @author = User.create!(
      email: "author@example.com",
      display_name: "Author",
      password: "password123",
      password_confirmation: "password123"
    )
    @reader = User.create!(
      email: "reader@example.com",
      display_name: "Reader",
      password: "password123",
      password_confirmation: "password123"
    )
  end

  test "work has default type visibility status and belongs to a user" do
    work = Work.create!(user: @author, title: "First Work")

    assert_predicate work, :short_form?
    assert_predicate work, :private_visibility?
    assert_predicate work, :draft?
    assert_equal 0, work.current_revision_number
  end

  test "chapter positions are unique per work" do
    work = Work.create!(user: @author, title: "Novel", work_type: :novel)
    Chapter.create!(work:, title: "Chapter 1", position: 1)
    duplicate = Chapter.new(work:, title: "Another Chapter", position: 1)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:position], "has already been taken"
  end

  test "page chapter must belong to the same work" do
    first_work = Work.create!(user: @author, title: "First")
    second_work = Work.create!(user: @author, title: "Second")
    chapter = Chapter.create!(work: first_work, title: "Chapter", position: 1)
    page = Page.new(work: second_work, chapter:, title: "Page", position: 1)

    assert_not page.valid?
    assert_includes page.errors[:chapter], "must belong to the same work"
  end

  test "content blocks preserve page order and allow draft text" do
    work = Work.create!(user: @author, title: "First")
    chapter = Chapter.create!(work:, title: "Chapter", position: 1)
    page = Page.create!(work:, chapter:, title: "Page", position: 1)
    ContentBlock.create!(page:, block_type: :paragraph, position: 1, body: "Body")

    duplicate = ContentBlock.new(page:, block_type: :quote, position: 1, body: "Quote")
    blank_text = ContentBlock.new(page:, block_type: :paragraph, position: 2)

    assert_not duplicate.valid?
    assert_predicate blank_text, :valid?
  end

  test "tags normalize names and prevent duplicates" do
    Tag.create!(name: "  Sci   Fi ")
    duplicate = Tag.new(name: "sci fi")

    assert_not duplicate.valid?
    assert_equal "sci fi", duplicate.normalized_name
  end

  test "work tags are unique per work" do
    work = Work.create!(user: @author, title: "Tagged")
    tag = Tag.create!(name: "Fantasy")
    WorkTag.create!(work:, tag:)
    duplicate = WorkTag.new(work:, tag:)

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:tag_id], "has already been taken"
  end

  test "work revisions are numbered uniquely per work" do
    work = Work.create!(user: @author, title: "Revisioned")
    WorkRevision.create!(work:, user: @author, revision_number: 1, summary: "Initial save")
    duplicate = WorkRevision.new(work:, user: @author, revision_number: 1, summary: "Another save")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:revision_number], "has already been taken"
  end

  test "cover images attach to a work only" do
    work = Work.create!(user: @author, title: "Covered")
    chapter = Chapter.create!(work:, title: "Chapter", position: 1)
    page = Page.create!(work:, chapter:, title: "Page", position: 1)
    block = ContentBlock.create!(page:, block_type: :image, position: 1)

    invalid_cover = ImageAttachment.new(
      user: @author,
      work:,
      content_block: block,
      purpose: :cover,
      storage_key: "covers/invalid.webp",
      filename: "invalid.webp",
      content_type: "image/webp",
      byte_size: 100,
      original_content_type: "image/png",
      original_byte_size: 120
    )

    assert_not invalid_cover.valid?
    assert_includes invalid_cover.errors[:base], "cover images must attach to a work only"
  end

  test "short form default structure uses hidden chapter and page" do
    work = Work.create!(user: @author, title: "Short", work_type: :short_form)

    WorkInitializer.ensure_default_structure!(work)

    assert_equal 1, work.chapters.count
    assert_equal "단문", work.default_chapter.title
    assert_equal work.default_chapter, work.primary_page.chapter
    assert_equal "본문", work.primary_page.title
  end

  test "page requires chapter" do
    work = Work.create!(user: @author, title: "First")
    page = Page.new(work:, title: "Page", position: 1)

    assert_not page.valid?
    assert_includes page.errors[:chapter], "must exist"
  end

  test "share invitation validates owner inviter and unique invitee" do
    work = Work.create!(user: @author, title: "Private", visibility: :invited_visibility)
    ShareInvitation.create!(work:, inviter: @author, invitee: @reader)

    duplicate = ShareInvitation.new(work:, inviter: @author, invitee: @reader)
    owner_invite = ShareInvitation.new(work:, inviter: @author, invitee: @author)

    assert_not duplicate.valid?
    assert_not owner_invite.valid?
    assert_includes owner_invite.errors[:invitee], "cannot be the work owner"
  end
end
