module ApplicationHelper
  def display_datetime(value)
    time = value.in_time_zone
    return relative_datetime(time) if time.year == Time.zone.today.year

    l(time, format: :other_year)
  end

  private

  def relative_datetime(time)
    seconds = (Time.zone.now - time).to_i.abs
    direction = time.future? ? "from_now" : "ago"
    minute = 60
    hour = 60 * minute
    day = 24 * hour
    week = 7 * day
    month = 30 * day
    count, unit =
      case seconds
      when 0...minute
        [ 0, "now" ]
      when minute...hour
        [ seconds / minute, "minute" ]
      when hour...day
        [ seconds / hour, "hour" ]
      when day...week
        [ seconds / day, "day" ]
      when week...month
        [ seconds / week, "week" ]
      else
        [ seconds / month, "month" ]
      end

    return t("datetime.relative.now") if unit == "now"

    t("datetime.relative.#{direction}", count:, unit: t("datetime.relative.units.#{unit}", count:))
  end
end
