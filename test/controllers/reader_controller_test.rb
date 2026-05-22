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

  test "renders public works with sanitized block content" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)
    work.primary_page.content_blocks.first.update!(body: "Hello <script>alert(1)</script><strong>safe</strong>")

    get reader_url(work)

    assert_response :success
    assert_select "h1", text: "Public"
    assert_select ".reader-block script", count: 0
    assert_select "strong", text: "safe"
  end

  test "uses noto serif as the default reader font" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)

    get reader_url(work)

    assert_response :success
    assert_select "body.reader-font-noto-serif"
    assert_select "select[name=reader_font] option[selected][value=noto_serif]", text: "Noto Serif"
  end

  test "stores selected reader font" do
    work = create_work(user: @author, title: "Public", visibility: :public_visibility, status: :published)

    get reader_url(work, reader_font: "nanum_myeongjo")
    get reader_url(work)

    assert_response :success
    assert_select "body.reader-font-nanum-myeongjo"
    assert_select "select[name=reader_font] option[selected][value=nanum_myeongjo]", text: "Nanum Myeongjo"
  end

  test "allows accepted invited reader" do
    work = create_work(user: @author, title: "Invited", visibility: :invited_visibility)
    work.share_invitations.create!(inviter: @author, invitee: @reader, status: :accepted)
    sign_in @reader

    get reader_url(work)

    assert_response :success
  end
end
