# typed: true
# frozen_string_literal: true

require "test_helper"

class FailureTest < Minitest::Test
  def setup
    @failure = Typed::Failure.new("Something bad")
    @failure_without_error = Typed::Failure.new(nil)
  end

  def test_blank_is_convenience_for_nil_error
    failure = Typed::Failure.blank

    assert_nil failure.error
  end

  def test_Failure_convenience_method
    assert_equal @failure, Typed::Failure("Something bad")
  end

  def test_it_is_failure
    assert_predicate @failure, :failure?
    assert_predicate @failure_without_error, :failure?
  end

  def test_it_is_not_success
    refute_predicate @failure, :success?
    refute_predicate @failure_without_error, :success?
  end

  def test_payload_raise_error
    assert_raises(Typed::NoPayloadOnFailureError) { @failure.payload }
    assert_raises(Typed::NoPayloadOnFailureError) { @failure_without_error.payload }
  end

  def test_error_returns_given_error
    assert_equal "Something bad", @failure.error
    assert_nil @failure_without_error.error
  end

  def test_and_then_does_not_execute_block_and_returns_self
    assert_equal(@failure, @failure.and_then { "Should not be called" })
    assert_equal(@failure_without_error, @failure_without_error.and_then { "Should not be called" })
  end

  def test_on_error_calls_block_with_error_and_returns_self
    captured_error = T.let(nil, T.nilable(String))

    assert_equal(@failure, @failure.on_error { |error| captured_error = error })
    assert_equal("Something bad", captured_error)
  end

  # map and map_err come from issue #81: transform a payload or error without re-wrapping it.
  def test_map_does_not_call_block_and_returns_self
    assert_same(@failure, @failure.map { raise "Ran map block on Failure type" })
  end

  def test_map_err_calls_block_with_error_and_wraps_its_value_in_failure
    assert_equal(Typed::Failure.new(13), @failure.map_err { |error| error.length })
  end

  def test_payload_or_returns_value
    assert_equal(2, @failure.payload_or(2))
  end

  def test_equals_works
    assert_equal(@failure, Typed::Failure.new("Something bad"))
    refute_equal(@failure, Typed::Failure.blank)
    refute_equal(@failure, Typed::Success.new("Something bad"))
  end

  def test_eql_matches_equal_results
    assert_operator(@failure, :eql?, Typed::Failure.new("Something bad"))
    refute_operator(@failure, :eql?, Typed::Failure.new("Other"))
    refute_operator(@failure, :eql?, Typed::Success.new("Something bad"))
    refute_operator(Typed::Failure.new(1), :eql?, Typed::Failure.new(1.0))
  end

  def test_equal_results_share_a_hash
    assert_equal(@failure.hash, Typed::Failure.new("Something bad").hash)
  end

  def test_uniq_collapses_equal_results
    results = [Typed::Failure.new("x"), Typed::Failure.new("x"), Typed::Failure.new("y")]

    assert_equal([Typed::Failure.new("x"), Typed::Failure.new("y")], results.uniq)
  end

  def test_integer_and_float_errors_stay_distinct_entries
    assert_equal(Typed::Failure.new(1), Typed::Failure.new(1.0))
    assert_equal(2, [Typed::Failure.new(1), Typed::Failure.new(1.0)].uniq.size)
    assert_nil({Typed::Failure.new(1) => :found}[Typed::Failure.new(1.0)])
  end

  def test_works_as_hash_key
    lookup = {Typed::Failure.new("x") => :found}

    assert_equal(:found, lookup[Typed::Failure.new("x")])
    assert_nil(lookup[Typed::Success.new("x")])
  end

  def test_set_deduplicates_equal_results
    assert_equal(1, Set.new([Typed::Failure.new("x"), Typed::Failure.new("x")]).size)
  end

  def test_is_frozen
    assert_predicate(@failure, :frozen?)
    assert_raises(FrozenError) { @failure.instance_variable_set(:@error, "Changed") }
    assert_equal("Something bad", @failure.error)
  end

  def test_payload_error_exposes_the_failure
    error = assert_raises(Typed::NoPayloadOnFailureError) { @failure.payload }

    assert_same(@failure, error.failure)
  end

  def test_payload_error_has_no_cause_for_non_exception_errors
    error = assert_raises(Typed::NoPayloadOnFailureError) { @failure.payload }

    assert_nil(error.cause)
  end

  def test_payload_error_chains_exception_errors_as_cause
    original = ArgumentError.new("bad input")
    error = assert_raises(Typed::NoPayloadOnFailureError) { Typed::Failure.new(original).payload }

    assert_same(original, error.cause)
  end
end
