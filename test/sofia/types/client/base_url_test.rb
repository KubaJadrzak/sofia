# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  module Types
    module Client
      class BaseUrlTest < Minitest::Test
        #: -> void
        def test_returns_same_url_when_https
          url = 'https://example.com'
          base_url = Sofia::Types::Client::BaseUrl.new(url)

          assert_equal url, base_url.to_s
        end

        #: -> void
        def test_returns_same_url_when_http
          url = 'http://example.com'
          base_url = Sofia::Types::Client::BaseUrl.new(url)

          assert_equal url, base_url.to_s
        end

        #: -> void
        def test_strips_trailing_slash
          url = 'https://example.com/'
          base_url = Sofia::Types::Client::BaseUrl.new(url)

          assert_equal 'https://example.com', base_url.to_s
        end

        #: -> void
        def test_adds_https_if_missing
          url = 'example.com'
          base_url = Sofia::Types::Client::BaseUrl.new(url)

          assert_equal 'https://example.com', base_url.to_s
        end

        #: -> void
        def test_adds_https_if_missing_with_trailing_slash
          url = 'example.com/'
          base_url = Sofia::Types::Client::BaseUrl.new(url)

          assert_equal 'https://example.com', base_url.to_s
        end

        #: -> void
        def test_raises_when_base_url_is_nil
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new(nil)
          end
          assert_match(/base_url must be a non-empty String/, error.message)
        end

        #: -> void
        def test_raises_when_base_url_is_empty_string
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new('')
          end
          assert_match(/base_url must be a non-empty String/, error.message)
        end

        #: -> void
        def test_raises_when_base_url_is_whitespace
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new('   ')
          end
          assert_match(/base_url must be a non-empty String/, error.message)
        end

        #: -> void
        def test_raises_when_base_url_is_not_a_string
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new(123)
          end
          assert_match(/base_url must be a non-empty String/, error.message)
        end

        #: -> void
        def test_adds_https_to_host_with_port
          base_url = Sofia::Types::Client::BaseUrl.new('localhost:3000')

          assert_equal 'https://localhost:3000', base_url.to_s
        end

        #: -> void
        def test_accepts_scheme_in_uppercase
          base_url = Sofia::Types::Client::BaseUrl.new('HTTP://example.com')

          assert_equal 'HTTP://example.com', base_url.to_s
        end

        #: -> void
        def test_raises_when_scheme_is_not_http
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new('ftp://example.com')
          end

          assert_equal 'base_url must be an HTTP(S) URL with a host', error.message
        end

        #: -> void
        def test_raises_when_base_url_has_no_host
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new('https://')
          end

          assert_equal 'base_url must be an HTTP(S) URL with a host', error.message
        end

        #: -> void
        def test_raises_when_base_url_is_not_a_valid_url
          error = assert_raises(Sofia::Error::ArgumentError) do
            Sofia::Types::Client::BaseUrl.new('exa mple.com')
          end

          assert_match(/bad URI/, error.message)
        end
      end
    end
  end
end
