# typed: true
# frozen_string_literal: true

require "test_helper"

class SuccessTest < Minitest::Test
  def setup
    @success = Typed::Success.new("Testing")
    @success_without_payload = Typed::Success.new(nil)
  end

  def test_blank_is_convenience_for_nil_payload
    success = Typed::Success.blank

    assert_nil success.payload
  end

  def test_Success_convenience_method
    assert_equal @success, Typed::Success("Testing")
  end

  def test_it_is_success
    assert_predicate @success, :success?
    assert_predicate @success_without_payload, :success?
  end

  def test_it_is_not_failure
    refute_predicate @success, :failure?
    refute_predicate @success_without_payload, :failure?
  end

  def test_payload_returns_payload
    assert_equal "Testing", @success.payload
    assert_nil @success_without_payload.payload
  end

  def test_error_raise_error
    assert_raises(Typed::NoErrorOnSuccessError) { @success.error }
    assert_raises(Typed::NoErrorOnSuccessError) { @success_without_payload.error }
  end

  def test_and_then_executes_block_with_payload_and_returns_result
    assert_equal("Testing", @success.and_then { |payload| Typed::Success.new(payload) }.payload)
    assert_equal(@success_without_payload, @success_without_payload.and_then { |_payload| @success_without_payload })
  end

  def test_on_error_does_not_call_block_and_returns_self
    assert_equal(@success, @success.on_error { raise "Ran on_error block on Success type" })
  end

  # map and map_err come from issue #81: transform a payload or error without re-wrapping it.
  def test_map_calls_block_with_payload_and_wraps_its_value_in_success
    assert_equal(Typed::Success.new(7), @success.map { |payload| payload.length })
  end

  def test_map_err_does_not_call_block_and_returns_self
    assert_same(@success, @success.map_err { raise "Ran map_err block on Success type" })
  end

  def test_payload_or_returns_payload
    assert_equal("Testing", @success.payload_or(2))
  end

  def test_equals_works
    assert_equal(@success, Typed::Success.new("Testing"))
    refute_equal(@success, Typed::Success.blank)
    refute_equal(@success, Typed::Failure.new("Testing"))
  end

  def test_eql_matches_equal_results
    assert_operator(@success, :eql?, Typed::Success.new("Testing"))
    refute_operator(@success, :eql?, Typed::Success.new("Other"))
    refute_operator(@success, :eql?, Typed::Failure.new("Testing"))
    refute_operator(Typed::Success.new(1), :eql?, Typed::Success.new(1.0))
  end

  def test_equal_results_share_a_hash
    assert_equal(@success.hash, Typed::Success.new("Testing").hash)
  end

  def test_uniq_collapses_equal_results
    results = [Typed::Success.new("x"), Typed::Success.new("x"), Typed::Success.new("y")]

    assert_equal([Typed::Success.new("x"), Typed::Success.new("y")], results.uniq)
  end

  def test_integer_and_float_payloads_stay_distinct_entries
    assert_equal(Typed::Success.new(1), Typed::Success.new(1.0))
    assert_equal(2, [Typed::Success.new(1), Typed::Success.new(1.0)].uniq.size)
    assert_nil({Typed::Success.new(1) => :found}[Typed::Success.new(1.0)])
  end

  def test_success_and_failure_with_the_same_value_are_distinct_entries
    assert_equal(2, [Typed::Success.new(1), Typed::Failure.new(1)].uniq.size)
    assert_equal(2, Set.new([Typed::Success.new(1), Typed::Failure.new(1)]).size)
  end

  def test_works_as_hash_key
    lookup = {Typed::Success.new("x") => :found}

    assert_equal(:found, lookup[Typed::Success.new("x")])
    assert_nil(lookup[Typed::Failure.new("x")])
  end

  def test_set_deduplicates_equal_results
    assert_equal(1, Set.new([Typed::Success.new("x"), Typed::Success.new("x")]).size)
  end

  def test_is_frozen
    assert_predicate(@success, :frozen?)
    assert_raises(FrozenError) { @success.instance_variable_set(:@payload, "Changed") }
    assert_equal("Testing", @success.payload)
  end
end
