# typed: strict
# frozen_string_literal: true

require_relative "no_error_on_success_error"
require_relative "no_payload_on_failure_error"

module Typed
  extend T::Sig

  # A monad representing either a success or a failure. Contains payload and error information as well.
  class Result
    extend T::Sig
    extend T::Helpers
    extend T::Generic

    abstract!
    sealed!

    Payload = type_member(:out)
    Error = type_member(:out)

    # Reports whether this result is a success.
    sig { abstract.returns(T::Boolean).checked(:tests) }
    def success?
    end

    # Reports whether this result is a failure.
    sig { abstract.returns(T::Boolean).checked(:tests) }
    def failure?
    end

    # Returns the success payload, or raises on failure.
    sig { abstract.returns(Payload).checked(:tests) }
    def payload
    end

    # Returns the failure error, or raises on success.
    sig { abstract.returns(Error).checked(:tests) }
    def error
    end

    # Chains a Result-returning block on success.
    sig do
      abstract
        .type_parameters(:U, :T)
        .params(_block: T.proc.params(arg0: Payload).returns(Result[T.type_parameter(:U), T.type_parameter(:T)]))
        .returns(Result[T.type_parameter(:U), T.any(T.type_parameter(:T), Error)])
        .checked(:tests)
    end
    def and_then(&_block)
    end

    # Transforms a success payload into a new success.
    sig do
      abstract
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Result[T.type_parameter(:NewPayload), Error])
        .checked(:tests)
    end
    def map(&_block)
    end

    # Transforms a failure error into a new failure.
    sig do
      abstract
        .type_parameters(:NewError)
        .params(_block: T.proc.params(arg0: Error).returns(T.type_parameter(:NewError)))
        .returns(Result[Payload, T.type_parameter(:NewError)])
        .checked(:tests)
    end
    def map_err(&_block)
    end

    # Runs a side effect on failure and returns this result.
    sig do
      abstract
        .params(block: T.proc.params(arg0: Error).void)
        .returns(T.self_type)
        .checked(:tests)
    end
    def on_error(&block)
    end

    # Returns the payload on success or the supplied fallback on failure.
    sig do
      abstract
        .type_parameters(:Fallback)
        .params(value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(value)
    end
  end

  # A successful Result containing a payload.
  class Success < Result
    extend T::Sig
    extend T::Generic

    Payload = type_member(:out)
    Error = type_member(:out) { {fixed: T.noreturn} }

    # Returns the success payload.
    sig { override.returns(Payload).checked(:tests) }
    attr_reader :payload

    # Creates a frozen success containing the given payload.
    sig do
      type_parameters(:T)
        .params(payload: T.type_parameter(:T))
        .returns(Typed::Success[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(payload)
      T.unsafe(super)
    end

    # Creates a success containing nil.
    sig { returns(Typed::Success[NilClass]).checked(:tests) }
    def self.blank
      new(nil)
    end

    # Initializes and freezes a success containing the payload.
    sig { params(payload: Payload).void.checked(:tests) }
    def initialize(payload)
      @payload = payload
      super()
      freeze
    end

    # Returns true for a success.
    sig { override.returns(T::Boolean).checked(:tests) }
    def success?
      true
    end

    # Returns false for a success.
    sig { override.returns(T::Boolean).checked(:tests) }
    def failure?
      false
    end

    # Raises NoErrorOnSuccessError because a success has no error.
    sig { override.returns(T.noreturn).checked(:tests) }
    def error
      raise NoErrorOnSuccessError
    end

    # Returns the Result produced by the block, rejecting plain values.
    sig do
      override
        .type_parameters(:U, :T)
        .params(block: T.proc.params(arg0: Payload).returns(Result[T.type_parameter(:U), T.type_parameter(:T)]))
        .returns(Result[T.type_parameter(:U), T.type_parameter(:T)])
        .checked(:tests)
    end
    def and_then(&block)
      result = block.call(payload)
      return result if Result === T.unsafe(result)

      result_class = Kernel.instance_method(:class).bind_call(result)
      raise TypeError, "Typed::Success#and_then expects its block to return a Typed::Result, " \
        "got #{result_class}. Use #map to wrap a plain value in a Typed::Success."
    end

    # Wraps the block’s transformed payload in a new success.
    sig do
      override
        .type_parameters(:NewPayload)
        .params(block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Success[T.type_parameter(:NewPayload)])
        .checked(:tests)
    end
    def map(&block)
      Success.new(block.call(payload))
    end

    # Returns this success without invoking the block.
    sig do
      override
        .type_parameters(:NewError)
        .params(_block: T.proc.params(arg0: Error).returns(T.type_parameter(:NewError)))
        .returns(Success[Payload])
        .checked(:tests)
    end
    def map_err(&_block)
      self
    end

    # Returns this success without invoking the block.
    sig do
      override
        .params(_block: T.proc.params(arg0: Error).void)
        .returns(T.self_type)
        .checked(:tests)
    end
    def on_error(&_block)
      self
    end

    # Returns the payload, ignoring the fallback.
    sig do
      override
        .type_parameters(:Fallback)
        .params(_value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(_value)
      payload
    end

    # Compares success payloads using Ruby equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Success then T.unsafe(other.payload) == payload
      else false
      end
    end

    # Compares success payloads using Ruby key equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Success then T.unsafe(other.payload).eql?(payload)
      else false
      end
    end

    # Returns a hash consistent with success key equality.
    sig { returns(Integer).checked(:tests) }
    def hash
      [Success, payload].hash
    end
  end

  # Creates a success containing the supplied value.
  sig do
    type_parameters(:T)
      .params(payload: T.type_parameter(:T))
      .returns(Typed::Success[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Success(payload)
    Success.new(payload)
  end

  # Creates a failure containing the supplied value.
  sig do
    type_parameters(:T)
      .params(error: T.type_parameter(:T))
      .returns(Typed::Failure[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Failure(error)
    Failure.new(error)
  end

  # A failed Result containing an error.
  class Failure < Result
    extend T::Sig
    extend T::Generic

    Payload = type_member(:out) { {fixed: T.noreturn} }
    Error = type_member(:out)

    # Returns the failure error.
    sig { override.returns(Error).checked(:tests) }
    attr_reader :error

    # Creates a frozen failure containing the given error.
    sig do
      type_parameters(:T)
        .params(error: T.type_parameter(:T))
        .returns(Typed::Failure[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(error)
      T.unsafe(super)
    end

    # Creates a failure containing nil.
    sig { returns(Typed::Failure[NilClass]).checked(:tests) }
    def self.blank
      new(nil)
    end

    # Initializes and freezes a failure containing the error.
    sig { params(error: Error).void.checked(:tests) }
    def initialize(error)
      @error = error
      super()
      freeze
    end

    # Returns false for a failure.
    sig { override.returns(T::Boolean).checked(:tests) }
    def success?
      false
    end

    # Returns true for a failure.
    sig { override.returns(T::Boolean).checked(:tests) }
    def failure?
      true
    end

    # Raises NoPayloadOnFailureError, retaining the failure and any exception cause.
    sig { override.returns(T.noreturn).checked(:tests) }
    def payload
      no_payload = NoPayloadOnFailureError.new(self)

      case error
      when Exception then raise no_payload, cause: error
      else raise no_payload
      end
    end

    # Returns this failure without invoking the block.
    sig do
      override
        .type_parameters(:U, :T)
        .params(_block: T.proc.params(arg0: Payload).returns(Result[T.type_parameter(:U), T.type_parameter(:T)]))
        .returns(Result[T.type_parameter(:U), Error])
        .checked(:tests)
    end
    def and_then(&_block)
      self
    end

    # Returns this failure without invoking the block.
    sig do
      override
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Failure[Error])
        .checked(:tests)
    end
    def map(&_block)
      self
    end

    # Wraps the block’s transformed error in a new failure.
    sig do
      override
        .type_parameters(:NewError)
        .params(block: T.proc.params(arg0: Error).returns(T.type_parameter(:NewError)))
        .returns(Failure[T.type_parameter(:NewError)])
        .checked(:tests)
    end
    def map_err(&block)
      Failure.new(block.call(error))
    end

    # Invokes the block with the error and returns this failure.
    sig do
      override
        .params(block: T.proc.params(arg0: Error).void)
        .returns(T.self_type)
        .checked(:tests)
    end
    def on_error(&block)
      block.call(error)
      self
    end

    # Returns the supplied fallback.
    sig do
      override
        .type_parameters(:Fallback)
        .params(value: T.type_parameter(:Fallback))
        .returns(T.any(Payload, T.type_parameter(:Fallback)))
        .checked(:tests)
    end
    def payload_or(value)
      value
    end

    # Compares failure errors using Ruby equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Failure then T.unsafe(other.error) == error
      else false
      end
    end

    # Compares failure errors using Ruby key equality.
    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Failure then T.unsafe(other.error).eql?(error)
      else false
      end
    end

    # Returns a hash consistent with failure key equality.
    sig { returns(Integer).checked(:tests) }
    def hash
      [Failure, error].hash
    end
  end
end
