# typed: true
# frozen_string_literal: true

require "test_helper"

class ResultAssertionsPublicSurfaceTest < Minitest::Test
  # The assertion API must not mix its comparison helper into test classes.
  def test_comparison_helper_is_not_mixed_into_tests
    refute_includes(Minitest::Test.private_instance_methods, :assert_payload_equal)
    refute_includes(Minitest::Test.instance_methods, :assert_payload_equal)
  end
end
