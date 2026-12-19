# typed: true
# frozen_string_literal: true

class ApiError < T::Enum
  enums do
    Unauthorized = new
    Timeout = new
  end
end

class ExhaustiveErrors
  extend T::Sig

  sig { params(error: ApiError).returns(String) }
  def describe_error(error)
    case error
    when ApiError::Unauthorized then "Sign in again"
    when ApiError::Timeout then "Try again"
    else T.absurd(error)
    end
  end

  sig { params(error: ApiError).returns(String) }
  def missing_timeout(error)
    case error
    when ApiError::Unauthorized then "Sign in again"
    else T.absurd(error)
    end
  end
end
