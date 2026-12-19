# typed: true

require "test_helper"

class ResultAssertionsTest < Minitest::Test
  def setup
    @success = Typed::Success.new("Test Payload")
    @failure = Typed::Failure.new("Test Error")
  end

  def test_success_assertions
    assert_success(@success)
    refute_success(@failure)
  end

  def test_failure_assertions
    assert_failure(@failure)
    refute_failure(@success)
  end

  def test_payload_assertions
    assert_payload("Test Payload", @success)
    refute_payload("Payload", @success)
  end

  def test_error_assertions
    assert_error("Test Error", @failure)
    refute_error("Error", @failure)
  end

  def test_assert_payload_fails_on_a_failure
    error = assert_raises(Minitest::Assertion) { assert_payload("Test Payload", @failure) }

    assert_match(/Expected .*Failure/, error.message)
  end

  def test_refute_payload_fails_on_a_failure
    assert_raises(Minitest::Assertion) { refute_payload("Payload", @failure) }
  end

  def test_assert_error_fails_on_a_success
    error = assert_raises(Minitest::Assertion) { assert_error("Test Error", @success) }

    assert_match(/Expected .*Success/, error.message)
  end

  def test_refute_error_fails_on_a_success
    assert_raises(Minitest::Assertion) { refute_error("Error", @success) }
  end

  def test_payload_and_error_assertions_fail_on_a_mismatch
    assert_raises(Minitest::Assertion) { assert_payload("Other", @success) }
    assert_raises(Minitest::Assertion) { refute_payload("Test Payload", @success) }
    assert_raises(Minitest::Assertion) { assert_error("Other", @failure) }
    assert_raises(Minitest::Assertion) { refute_error("Test Error", @failure) }
  end

  def test_every_assertion_accepts_a_custom_message
    {
      -> { assert_success(@failure, "custom") } => "custom",
      -> { assert_failure(@success, "custom") } => "custom",
      -> { refute_success(@success, "custom") } => "custom",
      -> { refute_failure(@failure, "custom") } => "custom",
      -> { assert_payload("Other", @success, "custom") } => "custom",
      -> { refute_payload("Test Payload", @success, "custom") } => "custom",
      -> { assert_error("Other", @failure, "custom") } => "custom",
      -> { refute_error("Test Error", @failure, "custom") } => "custom",
      -> { assert_payload("Test Payload", @failure, "custom") } => "custom",
      -> { assert_error("Test Error", @success, "custom") } => "custom"
    }.each do |assertion, message|
      error = assert_raises(Minitest::Assertion, &assertion)

      assert_includes(error.message, message)
    end
  end

  def test_nil_payload_and_error_assertions
    assert_payload(nil, Typed::Success.blank)
    assert_error(nil, Typed::Failure.blank)
    refute_payload(nil, @success)
    refute_error(nil, @failure)
  end

  def test_nil_expectation_mismatch_uses_the_custom_message
    payload_error = assert_raises(Minitest::Assertion) { assert_payload(nil, @success, "custom") }
    error_error = assert_raises(Minitest::Assertion) { assert_error(nil, @failure, "custom") }

    assert_includes(payload_error.message, "custom")
    assert_includes(error_error.message, "custom")
  end

  def test_non_nil_payload_claiming_to_be_nil_still_compares_equal
    liar = Object.new
    liar.define_singleton_method(:nil?) { true }

    assert_payload(liar, Typed::Success.new(liar))
    assert_error(liar, Typed::Failure.new(liar))
  end
end
