require "test_helper"

class EnvFileTest < ActiveSupport::TestCase
  test "loads env file values without overwriting process environment" do
    path = Rails.root.join("tmp", "env_file_test.env")
    File.write(path, <<~ENV_FILE)
      # comment
      JIUM_ENV_FILE_TEST=value
      JIUM_ENV_FILE_QUOTED="quoted value"
      JIUM_ENV_FILE_EXISTING=from_file
    ENV_FILE
    previous_value = ENV["JIUM_ENV_FILE_TEST"]
    previous_quoted = ENV["JIUM_ENV_FILE_QUOTED"]
    previous_existing = ENV["JIUM_ENV_FILE_EXISTING"]
    ENV["JIUM_ENV_FILE_EXISTING"] = "from_process"

    EnvFile.load(path)

    assert_equal "value", ENV["JIUM_ENV_FILE_TEST"]
    assert_equal "quoted value", ENV["JIUM_ENV_FILE_QUOTED"]
    assert_equal "from_process", ENV["JIUM_ENV_FILE_EXISTING"]
  ensure
    ENV["JIUM_ENV_FILE_TEST"] = previous_value
    ENV["JIUM_ENV_FILE_QUOTED"] = previous_quoted
    ENV["JIUM_ENV_FILE_EXISTING"] = previous_existing
    File.delete(path) if path && File.exist?(path)
  end
end
