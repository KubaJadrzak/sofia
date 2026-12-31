# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  class ClientTest < Minitest::Test
    #: -> void
    def test_exposes_base_url
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      assert_equal 'https://httpbin.org', client.base_url
    end

    #: -> void
    def test_exposes_adapter
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      assert_equal :net_http, client.adapter
    end

    #: -> void
    def test_new_uses_net_http_and_given_options
      client = Sofia.new(base_url: 'https://example.com', options: { read_timeout: 5 })

      assert_equal :net_http, client.adapter
      assert_equal 5.0, client.options.read_timeout
    end

    #: -> void
    def test_performs_get_request_and_returns_response
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      response = client.get do |req|
        req.path = '/get'
        req.headers['Accept'] = 'application/json'
      end

      assert_equal 200, response.status
      assert_equal true, response.success?
      assert_includes response.headers['content-type'], 'application/json'

      body = response.body #: as Hash[String, untyped]

      assert_equal 'https://httpbin.org/get', body['url']
    end

    #: -> void
    def test_performs_post_request_and_returns_response
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      response = client.post do |req|
        req.path = '/post'
        req.body = { name: 'Sofia' }
        req.headers['Content-Type'] = 'application/json'
      end

      assert_equal 200, response.status
      assert_equal true, response.success?
      assert_includes response.headers['content-type'], 'application/json'

      body = response.body #: as Hash[String, untyped]

      assert_equal({ 'name' => 'Sofia' }, body['json'])
    end

    #: -> void
    def test_performs_put_request_and_returns_response
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      response = client.put do |req|
        req.path = '/put'
        req.body = { name: 'Updated Sofia' }
        req.headers['Content-Type'] = 'application/json'
      end

      assert_equal 200, response.status
      assert_equal true, response.success?

      body = response.body #: as Hash[String, untyped]

      assert_equal({ 'name' => 'Updated Sofia' }, body['json'])
    end

    #: -> void
    def test_performs_patch_request_and_returns_response
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      response = client.patch do |req|
        req.path = '/patch'
        req.body = { name: 'Patched Sofia' }
        req.headers['Content-Type'] = 'application/json'
      end

      assert_equal 200, response.status
      assert_equal true, response.success?

      body = response.body #: as Hash[String, untyped]

      assert_equal({ 'name' => 'Patched Sofia' }, body['json'])
    end

    #: -> void
    def test_performs_delete_request_and_returns_response
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      response = client.delete do |req|
        req.path = '/delete'
        req.headers['Accept'] = 'application/json'
      end

      assert_equal 200, response.status
      assert_equal true, response.success?

      body = response.body #: as Hash[String, untyped]

      assert_equal 'https://httpbin.org/delete', body['url']
    end

    #: -> void
    def test_request_cannot_change_options_of_client
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      assert_raises(FrozenError) do
        client.get { |req| req.options.read_timeout = 1 }
      end
      assert_equal 30.0, client.options.read_timeout
    end

    #: -> void
    def test_raise_argument_error_if_missing_configuration
      client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: nil)

      error = assert_raises(Sofia::Error::ArgumentError) do
        client.get
      end

      assert_equal 'configuration of the request must be provided via block', error.message
    end
  end
end
