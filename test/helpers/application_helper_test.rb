require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  include ActiveSupport::Testing::TimeHelpers

  test "display datetime omits the year for dates in the current year" do
    travel_to Time.zone.local(2026, 5, 24, 12, 0) do
      I18n.with_locale(:ko) do
        assert_equal "05월 03일 09:08", display_datetime(Time.zone.local(2026, 5, 3, 9, 8))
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
