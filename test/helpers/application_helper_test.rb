require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  include ActiveSupport::Testing::TimeHelpers

  test "display datetime uses relative korean dates for dates in the current year" do
    travel_to Time.zone.local(2026, 12, 24, 12, 0) do
      I18n.with_locale(:ko) do
        assert_includes display_datetime(5.minutes.ago), "5분 전"
        assert_includes display_datetime(1.hour.ago), "1시간 전"
        assert_includes display_datetime(2.days.ago), "2일 전"
        assert_includes display_datetime(3.weeks.ago), "3주 전"
        assert_includes display_datetime(7.months.ago), "7개월 전"
      end
    end
  end

  test "display datetime includes absolute korean date as tooltip" do
    travel_to Time.zone.local(2026, 5, 24, 12, 0) do
      I18n.with_locale(:ko) do
        html = display_datetime(Time.zone.local(2025, 12, 31, 23, 59))

        assert_includes html, "2025년 12월 31일 23:59"
        assert_includes html, "title=\"2025년 12월 31일 23:59\""
        assert_includes html, "datetime-display__absolute"
      end
    end
  end

  test "created updated datetime omits updated time when timestamps match" do
    travel_to Time.zone.local(2026, 5, 24, 12, 0) do
      created_at = Time.zone.local(2026, 5, 24, 11, 30)

      same_html = created_updated_datetime(created_at, created_at)
      changed_html = created_updated_datetime(created_at, created_at + 1.minute)

      assert_includes same_html, "작성"
      assert_not_includes same_html, "수정"
      assert_includes changed_html, "작성"
      assert_includes changed_html, "수정"
    end
  end
end
