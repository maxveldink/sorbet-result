# typed: true

require "minitest/assertions"
require "sorbet-result"

module Minitest
  module Assertions
    # Fails unless Result is a Success
    def assert_success(result, msg = nil)
      assert_kind_of(Typed::Success, result, msg)
    end

    # Fails unless Result is a Failure
    def assert_failure(result, msg = nil)
      assert_kind_of(Typed::Failure, result, msg)
    end

    # Fails unless result is a Success whose payload equals exp
    def assert_payload(exp, result, msg = nil)
      assert_success(result, msg)
      assert_payload_equal(exp, result.payload, msg)
    end

    # Fails unless result is a Failure whose error equals exp
    def assert_error(exp, result, msg = nil)
      assert_failure(result, msg)
      assert_payload_equal(exp, result.error, msg)
    end

    # Minitest 6's assert_equal rejects a nil expectation and ignores msg, so route nil through assert_nil.
    def assert_payload_equal(exp, act, msg)
      if nil.equal?(exp)
        assert_nil(act, msg)
      else
        assert_equal(exp, act, msg)
      end
    end
    private :assert_payload_equal

    # Fails if Result is a Success
    def refute_success(result, msg = nil)
      refute_kind_of(Typed::Success, result, msg)
    end

    # Fails if Result is a Failure
    def refute_failure(result, msg = nil)
      refute_kind_of(Typed::Failure, result, msg)
    end

    # Fails unless result is a Success whose payload does not equal exp
    def refute_payload(exp, result, msg = nil)
      assert_success(result, msg)
      refute_equal(exp, result.payload, msg)
    end

    # Fails unless result is a Failure whose error does not equal exp
    def refute_error(exp, result, msg = nil)
      assert_failure(result, msg)
      refute_equal(exp, result.error, msg)
    end
  end
end
