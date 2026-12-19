# typed: strict
# frozen_string_literal: true

require "minitest/autorun"
require "minitest/result_assertions"

require "debug"

require "sorbet-result"

T::Configuration.enable_checking_for_sigs_marked_checked_tests
