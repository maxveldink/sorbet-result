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

    sig { abstract.returns(T::Boolean).checked(:tests) }
    def success?
    end

    sig { abstract.returns(T::Boolean).checked(:tests) }
    def failure?
    end

    sig { abstract.returns(Payload).checked(:tests) }
    def payload
    end

    sig { abstract.returns(Error).checked(:tests) }
    def error
    end

    sig do
      abstract
        .type_parameters(:U, :T)
        .params(_block: T.proc.params(arg0: Payload).returns(Result[T.type_parameter(:U), T.type_parameter(:T)]))
        .returns(Result[T.type_parameter(:U), T.any(T.type_parameter(:T), Error)])
        .checked(:tests)
    end
    def and_then(&_block)
    end

    sig do
      abstract
        .type_parameters(:NewPayload)
        .params(_block: T.proc.params(arg0: Payload).returns(T.type_parameter(:NewPayload)))
        .returns(Result[T.type_parameter(:NewPayload), Error])
        .checked(:tests)
    end
    def map(&_block)
    end

    sig do
      abstract
        .type_parameters(:NewError)
        .params(_block: T.proc.params(arg0: Error).returns(T.type_parameter(:NewError)))
        .returns(Result[Payload, T.type_parameter(:NewError)])
        .checked(:tests)
    end
    def map_err(&_block)
    end

    sig do
      abstract
        .params(block: T.proc.params(arg0: Error).void)
        .returns(T.self_type)
        .checked(:tests)
    end
    def on_error(&block)
    end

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

  class Success < Result
    extend T::Sig
    extend T::Generic

    Payload = type_member
    Error = type_member { {fixed: T.noreturn} }

    sig { override.returns(Payload).checked(:tests) }
    attr_reader :payload

    sig do
      type_parameters(:T)
        .params(payload: T.type_parameter(:T))
        .returns(Typed::Success[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(payload)
      super
    end

    sig { returns(Typed::Success[NilClass]).checked(:tests) }
    def self.blank
      new(nil)
    end

    sig { params(payload: Payload).void.checked(:tests) }
    def initialize(payload)
      @payload = payload
      super()
      freeze
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def success?
      true
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def failure?
      false
    end

    sig { override.returns(T.noreturn).checked(:tests) }
    def error
      raise NoErrorOnSuccessError
    end

    sig do
      override
        .type_parameters(:U, :T)
        .params(block: T.proc.params(arg0: Payload).returns(Result[T.type_parameter(:U), T.type_parameter(:T)]))
        .returns(Result[T.type_parameter(:U), T.type_parameter(:T)])
        .checked(:tests)
    end
    def and_then(&block)
      block.call(payload)
    end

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

    sig do
      override
        .params(_block: T.proc.params(arg0: Error).void)
        .returns(T.self_type)
        .checked(:tests)
    end
    def on_error(&_block)
      self
    end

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

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Success then other.payload == payload
      else false
      end
    end

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Success then other.payload.eql?(payload)
      else false
      end
    end

    sig { returns(Integer).checked(:tests) }
    def hash
      [Success, payload].hash
    end
  end

  sig do
    type_parameters(:T)
      .params(payload: T.type_parameter(:T))
      .returns(Typed::Success[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Success(payload)
    Success.new(payload)
  end

  sig do
    type_parameters(:T)
      .params(error: T.type_parameter(:T))
      .returns(Typed::Failure[T.type_parameter(:T)])
      .checked(:tests)
  end
  def self.Failure(error)
    Failure.new(error)
  end

  class Failure < Result
    extend T::Sig
    extend T::Generic

    Payload = type_member { {fixed: T.noreturn} }
    Error = type_member

    sig { override.returns(Error).checked(:tests) }
    attr_reader :error

    sig do
      type_parameters(:T)
        .params(error: T.type_parameter(:T))
        .returns(Typed::Failure[T.type_parameter(:T)])
        .checked(:tests)
    end
    def self.new(error)
      super
    end

    sig { returns(Typed::Failure[NilClass]).checked(:tests) }
    def self.blank
      new(nil)
    end

    sig { params(error: Error).void.checked(:tests) }
    def initialize(error)
      @error = error
      super()
      freeze
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def success?
      false
    end

    sig { override.returns(T::Boolean).checked(:tests) }
    def failure?
      true
    end

    sig { override.returns(T.noreturn).checked(:tests) }
    def payload
      no_payload = NoPayloadOnFailureError.new(self)

      case error
      when Exception then raise no_payload, cause: error
      else raise no_payload
      end
    end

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

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def ==(other)
      case other
      when Failure then other.error == error
      else false
      end
    end

    sig { params(other: T.anything).returns(T::Boolean).checked(:tests) }
    def eql?(other)
      case other
      when Failure then other.error.eql?(error)
      else false
      end
    end

    sig { returns(Integer).checked(:tests) }
    def hash
      [Failure, error].hash
    end
  end
end
