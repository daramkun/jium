module ApplicationHelper
  def display_datetime(value)
    time = value.in_time_zone
    format = time.year == Time.zone.today.year ? :same_year : :other_year

    l(time, format:)
  end
end
