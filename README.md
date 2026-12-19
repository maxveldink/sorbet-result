# Typed::Result, Typed::Success and Typed::Failure

A simple, strongly-typed monad for modeling results, helping you implement [Railway Oriented Programming concepts](https://blog.logrocket.com/what-is-railway-oriented-programming/) in Ruby. Helps alleviate error-driven development, all the while boosting your confidence with Sorbet static checks.

## Installation

Install the gem and add to the application's Gemfile by executing:

    $ bundle add sorbet-result

If bundler is not being used to manage dependencies, install the gem by executing:

    $ gem install sorbet-result

`sorbet-result` requires Ruby 4.0 or newer (tested on Ruby 4.0 with `sorbet-runtime` `~> 0.6`).

## Usage

### Getting Started

Using a basic Result in your methods is as simple as indicating something could return a `Typed::Result`.

In practice though, you won't return instances of `Typed::Result`, but rather `Typed::Success` or `Typed::Failure`.

`Typed::Success` can hold a payload, and `Typed::Failure` can hold an error, but if you don't have such information to provide you can simply use `Typed::Success.blank` or `Typed::Failure.blank`.

`Typed::Result` is powered by Sorbet's Generics, so you'll need to specify it as `Typed::Result[Success, Error]`, where `Success` represents the type of `payload` in case of a success, while `Error` represents the type of `error` in case of an error.

```ruby
sig { params(resource_id: Integer).returns(Typed::Result[NilClass, NilClass]) }
def call_api(resource_id)
  # something bad happened
  return Typed::Failure.blank

  # something other bad thing happened
  return Typed::Failure.blank

  # Success!
  Typed::Success.blank
end
```

Generally, it's nice to have a payload with results, and it's nice to have more information on failures. We can indicate what types these are in our signatures for better static checks. Note that payloads and errors can be _any_ type.

`Typed::Result`, `Typed::Success` and `Typed::Failure` are all generic types, so you can specify the payload and error types when you use them.

`Typed::Result` will need both the success and the error types to be specified, while `Typed::Success` and `Typed::Failure` will only need the success or error type respectively.

`Typed::Success.new` and `Typed::Failure.new` are generic methods, so the payload or error type will be inferred by the parameter type.

```ruby
sig { params(resource_id: Integer).returns(Typed::Result[Float, String]) }
def call_api(resource_id)
  # Something bad happened
  return Typed::Failure.new("I couldn't do it!") # => Typed::Failure[String]

  # Some other bad thing happened
  return Typed::Failure.new("I couldn't do it for another reason!") # => Typed::Failure[String]

  # Success!
  Typed::Success.new(1.12) # => Typed::Success[Float]
end
```

*Note:* We use Sorbet's generics for payload and error typing. The generic payload and error types are erased at runtime, so you won't get a type error at runtime if you violate the generic types. These types will help you statically so be sure to run `srb tc` on your project.

Further, if another part of your program needs the Result, it can depend on _only_ `Typed::Success`es (or `Typed::Failure`s if you're doing something with those results).

```ruby
sig { params(success_result: Typed::Success[String]).void }
def do_something_with_resource(success_result)
  success_result.payload # => String
end
```

Finally, there are a few methods you can use on both `Typed::Result` types.

```ruby
result = call_api(1)

result.success? # => true on success, false on failure
result.failure? # => true on failure, false on success
result.payload # => raises error on failure, payload type on success
result.error # => raises error on success, error type on failure
result.payload_or("fallback") # => returns payload on success, given value on failure

# `success?` reports the variant but does not narrow it for Sorbet.
if result.is_a?(Typed::Success)
  T.assert_type!(result.payload, Float)
else
  T.assert_type!(result.error, String)
end
```

For exhaustive handling, use `case` and `T.absurd`:

```ruby
case result
when Typed::Success
  puts result.payload
when Typed::Failure
  warn result.error
else
  T.absurd(result)
end
```

A `T::Enum` can make a known set of errors exhaustive too:

```ruby
class ApiError < T::Enum
  enums do
    Unauthorized = new
    Timeout = new
  end
end

sig { params(error: ApiError).returns(String) }
def describe_error(error)
  case error
  when ApiError::Unauthorized then "Sign in again"
  when ApiError::Timeout then "Try again"
  else T.absurd(error)
  end
end
```

Sorbet reports an error if an enum value is omitted from this case.

### Chaining

`Typed::Result` supports chaining, so you can chain together methods that return `Typed::Result`s.

To do so, use the `#and_then` method to transform the payload of a `Typed::Success` into another `Typed::Result`, or return a `Typed::Failure` as is.

```ruby
# In this example, retrieve_user and send_notification both return a Typed::Result
#  retrieve_user: Typed::Result[User, RetrieveUserError]
#  send_notification: Typed::Result[T::Boolean, SendNotificationError]
res = retrieve_user(user_id)
  .and_then { |user| send_notification(user.email) } # this block will only run if retrieve_user returns a Typed::Success

# The actual type of `res` is Typed::Result[T::Boolean, T.any(RetrieveUserError, SendNotificationError)]
# because only the last operation can return a success, but any operation can return a failure.
case res
when Typed::Success
  res.payload # => T::Boolean
when Typed::Failure
  res.error # => T.any(RetrieveUserError, SendNotificationError)
else
  T.absurd(res)
end
```

You can also use the `#on_error` chain to take an action only on failure, such as logging or capturing error information in an error monitoring service.

```ruby
# In this example, retrieve_user and send_notification both return a Typed::Result
#  retrieve_user: Typed::Result[User, RetrieveUserError]
#  send_notification: Typed::Result[T::Boolean, SendNotificationError]
res = retrieve_user(user_id)
  .and_then { |user| send_notification(user.email) } # this block will only run if retrieve_user returns a Typed::Success
  .on_error { |error| puts "Encountered this error: #{error}"}
```

If the above chain does not fail, the `puts` statement is never run. If the chain does yield a `Failure`, the `puts` block is executed and the `Failure` is ultimately returned.

### Transforming payloads and errors

Use `#map` to transform the payload of a `Typed::Success` into a plain value. Unlike `#and_then`, the block does not need to return a `Typed::Result`; its value is wrapped in a new `Typed::Success` for you. A `Typed::Failure` is returned as is and the block is not run.

```ruby
# retrieve_user: Typed::Result[User, RetrieveUserError]
res = retrieve_user(user_id)
  .map { |user| user.email } # this block will only run if retrieve_user returns a Typed::Success

# The type of `res` is Typed::Result[String, RetrieveUserError]
```

Use `#map_err` to do the same for the error of a `Typed::Failure`: the block's value is wrapped in a new `Typed::Failure`, and a `Typed::Success` is returned as is. Unlike `#on_error`, which runs a side effect and returns the same `Typed::Failure`, `#map_err` changes the error. This is handy for turning the different errors of a chain into one error type for your caller.

```ruby
# In this example, retrieve_user and send_notification both return a Typed::Result
#  retrieve_user: Typed::Result[User, RetrieveUserError]
#  send_notification: Typed::Result[T::Boolean, SendNotificationError]
res = retrieve_user(user_id)
  .and_then { |user| send_notification(user.email) }
  .map_err { |error| NotifyUserError.new(error.message) } # this block will only run on a Typed::Failure

# The type of `res` is Typed::Result[T::Boolean, NotifyUserError]
# instead of Typed::Result[T::Boolean, T.any(RetrieveUserError, SendNotificationError)]
```

### Runtime type checks

Every method signature in this gem is marked `.checked(:tests)`, so Sorbet only verifies those signatures at runtime when you opt in. Independently of that setting, `Success#and_then` checks that its block returns a `Result` and raises `TypeError` otherwise; use `#map` for a plain value. To check signatures in your own test suite, add this to your test helper, before any of these signatures run:

```ruby
T::Configuration.enable_checking_for_sigs_marked_checked_tests
```

Sorbet rejects this setting process-wide once a `.checked(:tests)` signature has already been called, so set it at boot.


### Equality, hashing and freezing

Since 2.0, `Typed::Success` and `Typed::Failure` can be used as `Hash` keys, in a `Set` and with `uniq`. Two results of the same variant are `==` when their payloads (or errors) are `==`, and `eql?` when they are `eql?`, following Ruby's own key equality. So `Typed::Success.new(1) == Typed::Success.new(1.0)`, but the two are separate keys, just as `1` and `1.0` are. A `Success` and a `Failure` holding the same value are never equal.

Results are frozen when created, so setting an instance variable raises `FrozenError`. Freezing is shallow: if the payload or error is a mutable array, string or hash, changing it after using the result as a `Hash` key or `Set` member can break that lookup.

### Testing

We ship with a few Minitest assertions that can be used to easily verify Results.

```ruby
# test_helper.rb

require "minitest/result_assertions"
# Add the same require to `sorbet/tapioca/require.rb`, then regenerate the
# sorbet-result RBI with `bin/tapioca gem sorbet-result` (or regenerate all gem RBIs).

# *_test.rb

@success = Typed::Success.new("Test Payload")
@failure = Typed::Failure.new("Test Error")

assert_success(@success)
assert_failure(@failure)
assert_payload("Test Payload", @success)
assert_error("Test Error", @failure)

# We also have the `refute_*` counterparts
```

## Why use Results?

Let's say you're working on a method that reaches out to an API and fetches a resource. We hope to get a successful response and continue on in our program, but you can imagine several scenarios where we don't get that response: our authentication could fail, the server could return a 5XX response code, or the resource we were querying could have moved or not exist any more.

You might be tempted to use exceptions to model these "off-ramps" from the method.

```ruby
sig { params(resource_id: Integer).returns(Float) }
def call_api(resource_id)
  # something bad happened
  raise ArgumentError

  # something other bad thing happened
  raise StandardError

  # Success!
  1.12
end
```

This has several downsides; primarily, this required your caller to _know_ what exceptions to watch out for, or risk bubbling the error all the way out of your program when you could have recovered from it. Our Sorbet signature also becomes less helpful, as we can't indicate what errors could be raised here.

Railway Oriented Programming, which comes from the functional programming community, alleviates this by _expecting_ the failure states and making them a part of the normal flow of a method. Most errors are recoverable; at the very least we can message them back to the user in some way. We should inform the caller with a Result that could be either a Success or Failure, and allow them continue or take an "off-ramp" with a failure message. If we embrace this style of programming, our `call_api` method turns into this:

```ruby
sig { params(resource_id: Integer).returns(Typed::Result[Float, String]) }
def call_api(resource_id)
  # something bad happened
  return Typed::Failure.new("I couldn't do it!")

  # something other bad thing happened
  return Typed::Failure.new("I couldn't do it for another reason!")

  # Success!
  Typed::Success.new(1.12)
end
```

Sorbet is useful here now, as it the signature covers all possible return values and informs the caller what it should do: check the result status first, then do something with the error or payload. Statically, Sorbet will also know the types associated with our Result for better typechecking across the codebase.

Our caller doesn't need to guess which errors to rescue from (or doesn't need to be paranoid about rescuing all errors) and can proceed in both a success and a failure case.

## Development

Development and quality tooling (Standard, Sorbet, Spoom, and Tapioca RBI generation) target Ruby 4.0.10 as pinned in `.ruby-version` and `mise.toml`, and the gem requires Ruby 4.0 or newer.

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake` to run Standard and the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/maxveldink/sorbet-result. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/maxveldink/sorbet-result/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in this project's codebase, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/maxveldink/sorbet-result/blob/main/CODE_OF_CONDUCT.md).

## Sponsorships

I love creating in the open. If you find this or any other [maxveld.ink](https://maxveld.ink) content useful, please consider sponsoring me on [GitHub](https://github.com/sponsors/maxveldink).
