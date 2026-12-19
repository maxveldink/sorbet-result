# typed: strict
# frozen_string_literal: true

module Typed
  # Error when user attempts to access error from a Success Result.
  class NoErrorOnSuccessError < StandardError
    extend T::Sig

    # Creates an error explaining that a success has no error.
    sig { void.checked(:tests) }
    def initialize
      super("Attempted to access `error` from a Success Result. You were probably expecting a Failure Result. Check the result with `#success?` or `#failure?` before attempting to access `error`.") # rubocop:disable Layout/LineLength
    end
  end
end
