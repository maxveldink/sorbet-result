# typed: strict
# frozen_string_literal: true

module Typed
  # Error when user attempts to access payload from a Failure Result.
  class NoPayloadOnFailureError < StandardError
    extend T::Sig

    # The failure whose payload was requested.
    sig { returns(Failure[T.anything]).checked(:tests) }
    attr_reader :failure

    # Creates an error retaining the failed result.
    sig { params(failure: Failure[T.anything]).void.checked(:tests) }
    def initialize(failure)
      @failure = failure
      super(
        "Attempted to access `payload` from a Failure Result. " \
        "You were probably expecting a Success Result. " \
        "Check the result with `#success?` or `#failure?` before attempting to access `payload`. " \
        "Error encountered: #{T.unsafe(failure.error).inspect}"
      )
    end
  end
end
