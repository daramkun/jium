require "erb"

class CoverGenerator
  WIDTH = 1480
  HEIGHT = 2100

  BACKGROUNDS = {
    "linen" => {
      label: "리넨",
      preview: "linear-gradient(145deg, #ece3d3 0%, #d8c4a3 55%, #a88f6f 100%)",
      svg: <<~SVG.squish
        <defs>
          <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stop-color="#f2eadb"/>
            <stop offset="58%" stop-color="#d8c4a3"/>
            <stop offset="100%" stop-color="#a98d68"/>
          </linearGradient>
          <pattern id="grain" width="96" height="96" patternUnits="userSpaceOnUse">
            <path d="M0 22h96M0 54h96M0 86h96" stroke="#fff7e8" stroke-width="2" opacity=".22"/>
            <path d="M18 0v96M52 0v96M88 0v96" stroke="#6f5d48" stroke-width="1.5" opacity=".10"/>
          </pattern>
        </defs>
        <rect width="100%" height="100%" fill="url(#bg)"/>
        <rect width="100%" height="100%" fill="url(#grain)"/>
      SVG
    },
    "forest" => {
      label: "숲 그림자",
      preview: "linear-gradient(160deg, #193b32 0%, #486b50 52%, #d3c08b 100%)",
      svg: <<~SVG.squish
        <defs>
          <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stop-color="#183830"/>
            <stop offset="55%" stop-color="#486b50"/>
            <stop offset="100%" stop-color="#d3c08b"/>
          </linearGradient>
        </defs>
        <rect width="100%" height="100%" fill="url(#bg)"/>
        <path d="M-80 1640C260 1370 520 1370 900 1630s660 210 760 40v430H-80Z" fill="#10251f" opacity=".34"/>
        <path d="M-90 1780c350-160 620-140 930 15 330 165 590 150 820-70v375H-90Z" fill="#f0d996" opacity=".18"/>
      SVG
    },
    "midnight" => {
      label: "한밤",
      preview: "radial-gradient(circle at 30% 18%, #5f7699 0%, #182238 42%, #11141f 100%)",
      svg: <<~SVG.squish
        <defs>
          <radialGradient id="bg" cx=".3" cy=".18" r=".95">
            <stop offset="0%" stop-color="#5f7699"/>
            <stop offset="45%" stop-color="#182238"/>
            <stop offset="100%" stop-color="#11141f"/>
          </radialGradient>
        </defs>
        <rect width="100%" height="100%" fill="url(#bg)"/>
        <circle cx="1080" cy="330" r="115" fill="#f4e8bb" opacity=".78"/>
        <path d="M0 1680C240 1585 470 1585 720 1690s510 118 760-25v435H0Z" fill="#0c0f18" opacity=".42"/>
      SVG
    },
    "rose" => {
      label: "장미빛",
      preview: "linear-gradient(140deg, #f3d6cf 0%, #cc7b76 48%, #5b2d3b 100%)",
      svg: <<~SVG.squish
        <defs>
          <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
            <stop offset="0%" stop-color="#f3d6cf"/>
            <stop offset="52%" stop-color="#cc7b76"/>
            <stop offset="100%" stop-color="#5b2d3b"/>
          </linearGradient>
        </defs>
        <rect width="100%" height="100%" fill="url(#bg)"/>
        <path d="M1040 0c-90 250-64 468 78 654 138 180 158 370 62 568" fill="none" stroke="#fff1e8" stroke-width="130" opacity=".18"/>
        <path d="M-60 1430c330-80 580-20 792 178 250 233 560 256 848 70v422H-60Z" fill="#2d1721" opacity=".18"/>
      SVG
    }
  }.freeze

  POSITIONS = {
    "top" => { label: "위", y: 300 },
    "middle" => { label: "중간", y: 1050 },
    "bottom" => { label: "아래", y: 1800 }
  }.freeze

  FONTS = {
    "noto_serif" => { label: "Noto Serif", family: "\"Noto Serif KR\", \"Nanum Myeongjo\", serif" },
    "noto_sans" => { label: "Noto Sans", family: "\"Noto Sans KR\", \"Nanum Gothic\", sans-serif" },
    "nanum_myeongjo" => { label: "Nanum Myeongjo", family: "\"Nanum Myeongjo\", \"Noto Serif KR\", serif" },
    "nanum_gothic" => { label: "Nanum Gothic", family: "\"Nanum Gothic\", \"Noto Sans KR\", sans-serif" }
  }.freeze

  TEXT_COLORS = {
    "linen" => "#2d261e",
    "forest" => "#fff7df",
    "midnight" => "#f6ecd1",
    "rose" => "#fff3ee"
  }.freeze

  def self.call(title:, background:, position:, font:)
    new(title:, background:, position:, font:).call
  end

  def initialize(title:, background:, position:, font:)
    @title = title.to_s.strip.presence || "Untitled"
    @background = BACKGROUNDS.fetch(background.to_s, BACKGROUNDS.fetch("linen"))
    @background_key = BACKGROUNDS.key(@background)
    @position = POSITIONS.fetch(position.to_s, POSITIONS.fetch("middle"))
    @font = FONTS.fetch(font.to_s, FONTS.fetch("noto_serif"))
  end

  def call
    escaped_title = ERB::Util.html_escape(title)
    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" width="#{WIDTH}" height="#{HEIGHT}" viewBox="0 0 #{WIDTH} #{HEIGHT}" role="img" aria-label="#{escaped_title}">
        #{background.fetch(:svg)}
        <rect x="100" y="100" width="#{WIDTH - 200}" height="#{HEIGHT - 200}" fill="none" stroke="#{text_color}" stroke-width="8" opacity=".26"/>
        <text x="#{WIDTH / 2}" y="#{position.fetch(:y)}" text-anchor="middle" dominant-baseline="middle" fill="#{text_color}" font-family="#{ERB::Util.html_escape(font.fetch(:family))}" font-size="132" font-weight="800" letter-spacing="0">
          #{title_tspans}
        </text>
      </svg>
    SVG
  end

  private

  attr_reader :title, :background, :background_key, :position, :font

  def text_color
    TEXT_COLORS.fetch(background_key)
  end

  def title_tspans
    lines = wrapped_title_lines
    line_height = 162
    first_dy = -((lines.length - 1) * line_height / 2)

    lines.map.with_index do |line, index|
      dy = index.zero? ? first_dy : line_height
      %(<tspan x="#{WIDTH / 2}" dy="#{dy}">#{ERB::Util.html_escape(line)}</tspan>)
    end.join("\n          ")
  end

  def wrapped_title_lines
    if title.include?(" ")
      wrap_words(title.split(/\s+/))
    else
      title.each_char.each_slice(9).map(&:join)
    end.first(4)
  end

  def wrap_words(words)
    lines = []
    current = +""

    words.each do |word|
      candidate = current.blank? ? word : "#{current} #{word}"
      if candidate.length > 14 && current.present?
        lines << current
        current = word
      else
        current = candidate
      end
    end

    lines << current if current.present?
    lines.flat_map { |line| line.length > 16 ? line.each_char.each_slice(14).map(&:join) : line }
  end
end
