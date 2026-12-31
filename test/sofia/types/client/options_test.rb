# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  module Types
    module Client
      class OptionsTest < Minitest::Test
        #: -> void
        def test_returns_sofia_options_when_nil_is_given
          opts = Sofia::Types::Client::Options.new(nil)

          assert_instance_of Sofia::Options, opts.value
        end

        #: -> void
        def test_returns_sofia_options_when_no_argument_is_given
          opts = Sofia::Types::Client::Options.new

          assert_instance_of Sofia::Options, opts.value
        end

        #: -> void
        def test_returns_sofia_options_when_empty_hash_is_given
          opts = Sofia::Types::Client::Options.new({})

          assert_instance_of Sofia::Options, opts.value
        end

        #: -> void
        def test_passes_hash_values_to_sofia_options
          opts = Sofia::Types::Client::Options.new(read_timeout: 5, write_timeout: 10, connection_timeout: 15)

          assert_equal 5.0, opts.value.read_timeout
          assert_equal 10.0, opts.value.write_timeout
          assert_equal 15.0, opts.value.connection_timeout
        end

        #: -> void
        def test_uses_default_when_timeout_is_nil
          opts = Sofia::Types::Client::Options.new(read_timeout: nil)

          assert_equal 30.0, opts.value.read_timeout
        end

        #: -> void
        def test_raises_when_timeout_is_not_positive
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new(read_timeout: 0, write_timeout: -1)
          end

          assert_equal 'Read timeout must be greater than 0, Write timeout must be greater than 0', error.message
        end

        #: -> void
        def test_raises_when_timeout_is_not_a_number
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new(connection_timeout: [1])
          end

          assert_equal 'Connection timeout is not a number', error.message
        end

        #: -> void
        def test_reports_every_invalid_timeout
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new(read_timeout: '5', write_timeout: -1)
          end

          assert_equal 'Read timeout is not a number, Write timeout must be greater than 0', error.message
        end

        #: -> void
        def test_value_cannot_be_changed
          opts = Sofia::Types::Client::Options.new(read_timeout: 5)

          assert_raises(FrozenError) { opts.value.read_timeout = 1 }
        end

        #: -> void
        def test_raises_when_option_is_unknown
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new(open_timeout: 5)
          end

          assert_match(/unknown attribute 'open_timeout'/, error.message)
        end

        #: -> void
        def test_raises_when_non_hash_is_given
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new('not a hash')
          end

          assert_match(/options must be a Hash/, error.message)
        end

        #: -> void
        def test_raises_when_integer_is_given
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Options.new(42)
          end

          assert_match(/options must be a Hash/, error.message)
        end
      end
    end
  end
end
