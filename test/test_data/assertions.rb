# typed: true
# frozen_string_literal: true

require "minitest/result_assertions"

class AssertionConsumer
  include Minitest::Assertions
  extend T::Sig

  sig { void }
  def check_result
    result = Typed::Success.new(1)
    T.assert_type!(assert_success(result), T::Boolean)
    T.assert_type!(assert_payload(1, result), T::Boolean)
    assert_payload_equal(1, 1, nil)
  end
end
