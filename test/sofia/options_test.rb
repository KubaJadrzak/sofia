# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  class OptionsTest < Minitest::Test
    #: -> void
    def test_has_default_timeouts
      options = Sofia::Options.new

      assert_equal 30.0, options.read_timeout
      assert_equal 30.0, options.write_timeout
      assert_equal 10.0, options.connection_timeout
      assert_equal true, options.valid?
    end

    #: -> void
    def test_casts_timeouts_to_floats
      options = Sofia::Options.new(read_timeout: 5)

      assert_instance_of Float, options.read_timeout
      assert_equal 5.0, options.read_timeout
    end

    #: -> void
    def test_is_invalid_when_timeouts_are_not_positive
      options = Sofia::Options.new(read_timeout: 0, write_timeout: -1, connection_timeout: -0.5)

      assert_equal false, options.valid?
      assert_equal(
        [
          'Read timeout must be greater than 0',
          'Write timeout must be greater than 0',
          'Connection timeout must be greater than 0',
        ],
        options.errors.full_messages,
      )
    end

    #: -> void
    def test_is_invalid_when_timeouts_are_not_numbers
      options = Sofia::Options.new(read_timeout: '5', write_timeout: [1], connection_timeout: nil)

      assert_equal false, options.valid?
      assert_equal(
        [
          'Read timeout is not a number',
          'Write timeout is not a number',
          'Connection timeout is not a number',
        ],
        options.errors.full_messages,
      )
    end

    #: -> void
    def test_is_invalid_when_timeout_is_infinite
      options = Sofia::Options.new(read_timeout: Float::INFINITY)

      assert_equal false, options.valid?
      assert_equal ['Read timeout must be less than Infinity'], options.errors.full_messages
    end
  end
end
