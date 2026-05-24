require "test_helper"

class CoverGeneratorTest < ActiveSupport::TestCase
  test "generates a safe svg cover" do
    svg = CoverGenerator.call(
      title: "<script>alert(1)</script>",
      background: "midnight",
      position: "bottom",
      font: "nanum_gothic"
    )

    assert_includes svg, "<svg"
    assert_includes svg, "&lt;script&gt;alert(1)&lt;/script&gt;"
    assert_not_includes svg, "<script>alert(1)</script>"
    assert_includes svg, "&quot;Nanum Gothic&quot;"
  end
end
