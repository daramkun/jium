module ApplicationHelper
  def display_datetime(value)
    time = value.in_time_zone
    absolute_text = l(time, format: :absolute)
    display_text = time.year == Time.zone.today.year ? relative_datetime(time) : absolute_text

    tag.time(datetime: time.iso8601, title: absolute_text, class: "datetime-display") do
      safe_join([
        tag.span(display_text, class: "datetime-display__relative"),
        tag.span(absolute_text, class: "datetime-display__absolute")
      ])
    end
  end

  def created_updated_datetime(created_at, updated_at)
    items = [ safe_join([ "작성 ", display_datetime(created_at) ]) ]
    unless created_at.to_i == updated_at.to_i
      items << safe_join([ "수정 ", display_datetime(updated_at) ])
    end

    safe_join(items, " · ")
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
