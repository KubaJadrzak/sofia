# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  module Types
    module Client
      class HeadersTest < Minitest::Test
        #: -> void
        def test_defaults_include_content_type_and_accept
          headers = Sofia::Types::Client::Headers.new

          expected = {
            'Content-Type' => 'application/json',
            'Accept'       => 'application/json',
          }

          assert_equal expected, headers.to_h
        end

        #: -> void
        def test_merges_given_headers_with_defaults
          input = { 'X-Custom' => 'foo' }
          headers = Sofia::Types::Client::Headers.new(input)

          expected = {
            'Content-Type' => 'application/json',
            'Accept'       => 'application/json',
            'X-Custom'     => 'foo',
          }

          assert_equal expected, headers.to_h
        end

        #: -> void
        def test_reads_existing_header
          headers = Sofia::Types::Client::Headers.new('X-Test' => 'value')
          assert_equal 'value', headers['X-Test']
          assert_equal 'value', headers[:'X-Test']
        end

        #: -> void
        def test_sets_header
          headers = Sofia::Types::Client::Headers.new
          headers['X-Test'] = 'new-value'

          assert_equal 'new-value', headers['X-Test']
          assert_equal 'new-value', headers[:'X-Test']
        end

        #: -> void
        def test_sets_header_value_converted_to_string
          headers = Sofia::Types::Client::Headers.new
          headers['X-Number'] = 123
          assert_equal '123', headers['X-Number']
        end

        #: -> void
        def test_to_h_returns_a_copy
          headers = Sofia::Types::Client::Headers.new('X-Test' => 'foo')
          copy = headers.to_h
          copy['X-Test'] = 'bar'

          assert_equal 'foo', headers['X-Test']
        end

        #: -> void
        def test_raises_when_headers_is_not_a_hash
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Headers.new('not a hash')
          end
          assert_match(/headers must be a Hash/, error.message)
        end

        #: -> void
        def test_raises_when_header_value_is_array
          input = { 'X-List' => [1, 2, 3] }
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Headers.new(input)
          end
          assert_match(/invalid header value for X-List/, error.message)
        end

        #: -> void
        def test_raises_when_header_value_is_hash
          input = { 'X-Map' => { a: 1 } }
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Headers.new(input)
          end
          assert_match(/invalid header value for X-Map/, error.message)
        end

        #: -> void
        def test_skips_nil_values_in_initialization
          headers = Sofia::Types::Client::Headers.new('Accept' => nil, 'X-Null' => nil)

          assert_equal({ 'Content-Type' => 'application/json', 'Accept' => 'application/json' }, headers.to_h)
        end

        #: -> void
        def test_ignores_case_of_header_names
          headers = Sofia::Types::Client::Headers.new('accept' => 'text/html')
          headers['CONTENT-TYPE'] = 'text/plain'

          assert_equal({ 'Content-Type' => 'text/plain', 'Accept' => 'text/html' }, headers.to_h)
          assert_equal 'text/html', headers['accept']
          assert_equal 'text/plain', headers['content-type']
        end

        #: -> void
        def test_removes_header_when_nil_is_assigned
          headers = Sofia::Types::Client::Headers.new('X-Test' => 'value')
          headers['X-Test'] = nil

          assert_equal({ 'Content-Type' => 'application/json', 'Accept' => 'application/json' }, headers.to_h)
        end

        #: -> void
        def test_raises_when_array_is_assigned
          headers = Sofia::Types::Client::Headers.new

          error = assert_raises(Sofia::Error::ArgumentError) do
            headers['X-List'] = [1, 2]
          end

          assert_equal 'invalid header value for X-List', error.message
        end

        #: -> void
        def test_raises_when_header_value_contains_line_break
          headers = Sofia::Types::Client::Headers.new

          error = assert_raises(Sofia::Error::ArgumentError) do
            headers['X-Name'] = "Sofia\rX-Injected: yes"
          end

          assert_equal 'header "X-Name" must not contain line breaks', error.message
        end

        #: -> void
        def test_raises_when_header_name_contains_line_break
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Headers.new("X-Name: a\nX-Injected" => 'yes')
          end

          assert_equal 'invalid header name "X-Name: a\nX-Injected"', error.message
        end

        #: -> void
        def test_raises_when_header_name_contains_space
          headers = Sofia::Types::Client::Headers.new

          error = assert_raises(Sofia::Error::ArgumentError) do
            headers['X Name'] = 'Sofia'
          end

          assert_equal 'invalid header name "X Name"', error.message
        end

        #: -> void
        def test_raises_when_header_name_is_not_valid_utf8
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::Headers.new("X-\xFF" => 'Sofia')
          end

          assert_equal 'invalid header name "X-\xFF"', error.message
        end

        #: -> void
        def test_accepts_value_that_is_not_valid_utf8
          headers = Sofia::Types::Client::Headers.new('X-Name' => "\xFF")

          assert_equal "\xFF", headers['X-Name']
        end
      end
    end
  end
end
