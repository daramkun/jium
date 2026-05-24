require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  include ActiveSupport::Testing::TimeHelpers

  test "display datetime uses relative korean dates for dates in the current year" do
    travel_to Time.zone.local(2026, 12, 24, 12, 0) do
      I18n.with_locale(:ko) do
        assert_equal "5분 전", display_datetime(5.minutes.ago)
        assert_equal "1시간 전", display_datetime(1.hour.ago)
        assert_equal "2일 전", display_datetime(2.days.ago)
        assert_equal "3주 전", display_datetime(3.weeks.ago)
        assert_equal "7개월 전", display_datetime(7.months.ago)
      end
    end
  end

  test "display datetime keeps absolute korean date for dates outside the current year" do
    travel_to Time.zone.local(2026, 5, 24, 12, 0) do
      I18n.with_locale(:ko) do
        assert_equal "2025년 12월 31일 23:59", display_datetime(Time.zone.local(2025, 12, 31, 23, 59))
      end
    end
  end
end
