# typed: strict

require "minitest/assertions"
require "sorbet-result"

module Minitest
  # Assertions for checking Result variants and their values.
  module Assertions
    extend T::Sig

    # Fails unless Result is a Success
    sig { params(result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_success(result, msg = nil)
      assert_kind_of(Typed::Success, result, msg)
    end

    # Fails unless Result is a Failure
    sig { params(result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_failure(result, msg = nil)
      assert_kind_of(Typed::Failure, result, msg)
    end

    # Fails unless result is a Success whose payload equals exp
    sig { params(exp: T.anything, result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_payload(exp, result, msg = nil)
      assert_success(result, msg)
      # Minitest 6 rejects nil expectations in assert_equal.
      nil.equal?(T.unsafe(exp)) ? assert_nil(T.unsafe(result).payload, msg) : assert_equal(exp, T.unsafe(result).payload, msg)
    end

    # Fails unless result is a Failure whose error equals exp
    sig { params(exp: T.anything, result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def assert_error(exp, result, msg = nil)
      assert_failure(result, msg)
      # Minitest 6 rejects nil expectations in assert_equal.
      nil.equal?(T.unsafe(exp)) ? assert_nil(T.unsafe(result).error, msg) : assert_equal(exp, T.unsafe(result).error, msg)
    end

    # Fails if Result is a Success
    sig { params(result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_success(result, msg = nil)
      refute_kind_of(Typed::Success, result, msg)
    end

    # Fails if Result is a Failure
    sig { params(result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_failure(result, msg = nil)
      refute_kind_of(Typed::Failure, result, msg)
    end

    # Fails unless result is a Success whose payload does not equal exp
    sig { params(exp: T.anything, result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_payload(exp, result, msg = nil)
      assert_success(result, msg)
      refute_equal(exp, T.unsafe(result).payload, msg)
    end

    # Fails unless result is a Failure whose error does not equal exp
    sig { params(exp: T.anything, result: T.anything, msg: T.anything).returns(T::Boolean).checked(:tests) }
    def refute_error(exp, result, msg = nil)
      assert_failure(result, msg)
      refute_equal(exp, T.unsafe(result).error, msg)
    end
  end
end
