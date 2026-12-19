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
    T.assert_type!(assert_failure(result), T::Boolean)
    T.assert_type!(assert_payload(1, result), T::Boolean)
    T.assert_type!(assert_error(1, result), T::Boolean)
    T.assert_type!(refute_success(result), T::Boolean)
    T.assert_type!(refute_failure(result), T::Boolean)
    T.assert_type!(refute_payload(1, result), T::Boolean)
    T.assert_type!(refute_error(1, result), T::Boolean)
  end
end
