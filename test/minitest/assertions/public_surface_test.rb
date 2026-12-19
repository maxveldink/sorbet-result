# typed: true
# frozen_string_literal: true

require "test_helper"

class ResultAssertionsPublicSurfaceTest < Minitest::Test
  # The assertion API must not mix its comparison helper into test classes.
  def test_comparison_helper_is_not_mixed_into_tests
    refute_includes(Minitest::Assertions.private_instance_methods(false), :assert_payload_equal)
    refute_includes(Minitest::Assertions.instance_methods(false), :assert_payload_equal)
  end
end
