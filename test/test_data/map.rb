# typed: strict
# frozen_string_literal: true

# map and map_err come from issue #81: transform a payload or error without re-wrapping it.
class TestMap
  extend T::Sig

  sig { params(should_succeed: T::Boolean).returns(Typed::Result[Integer, String]) }
  def do_something(should_succeed)
    if should_succeed
      Typed::Success.new(123)
    else
      Typed::Failure.new("")
    end
  end

  sig { params(should_succeed: T::Boolean).returns(Typed::Result[Float, Symbol]) }
  def do_something_else(should_succeed)
    if should_succeed
      Typed::Success.new(1.5)
    else
      Typed::Failure.new(:nope)
    end
  end

  sig { returns(Typed::Result[String, String]) }
  def test_map_changes_payload_type
    do_something(true).map { |payload| T.assert_type!(payload, Integer).to_s }
  end

  sig { returns(Typed::Result[Integer, Symbol]) }
  def test_map_err_changes_error_type
    do_something(true).map_err { |error| T.assert_type!(error, String).to_sym }
  end

  sig { returns(Typed::Result[Float, String]) }
  def test_map_err_collapses_chained_errors_into_one_type
    do_something(true)
      .and_then { |_payload| do_something_else(true) }
      .map_err { |error| T.assert_type!(error, T.any(String, Symbol)).to_s }
  end

  sig { returns(Typed::Success[String]) }
  def test_success_map_returns_success
    Typed::Success.new(123).map { |payload| payload.to_s }
  end

  sig { returns(Typed::Success[Integer]) }
  def test_success_map_err_keeps_payload_type
    Typed::Success.new(123).map_err { "never called" }
  end

  sig { returns(Typed::Failure[Integer]) }
  def test_failure_map_err_returns_failure
    Typed::Failure.new("error").map_err { |error| error.length }
  end

  sig { returns(Typed::Failure[String]) }
  def test_failure_map_keeps_error_type
    Typed::Failure.new("error").map { "never called" }
  end

  sig { returns(Typed::Result[Integer, String]) }
  def test_map_payload_type_must_match_signature
    do_something(true).map { |payload| payload.to_s }
  end

  sig { returns(Typed::Result[Integer, String]) }
  def test_map_err_error_type_must_match_signature
    do_something(true).map_err { |error| error.to_sym }
  end
end
