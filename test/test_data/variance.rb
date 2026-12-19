# typed: true
# frozen_string_literal: true

class VarianceExamples
  extend T::Sig

  sig { returns(Typed::Success[Numeric]) }
  def widened_success
    Typed::Success.new(1)
  end

  sig { returns(Typed::Failure[StandardError]) }
  def widened_failure
    Typed::Failure.new(ArgumentError.new("invalid"))
  end

  sig { params(value: Object).void }
  def narrowed_object(value)
    if value.is_a?(Typed::Success)
      T.reveal_type(value.payload)
    end
  end

  sig { params(exception: Typed::NoPayloadOnFailureError).void }
  def failure_error(exception)
    T.reveal_type(exception.failure.error)
  end
end
