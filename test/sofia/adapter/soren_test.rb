# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  module Adapter
    class SorenTest < Minitest::Test
      #: -> void
      def test_performs_get_request_and_returns_response
        client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: :soren)

        response = client.get do |req|
          req.path = '/get'
          req.headers['Accept'] = 'application/json'
        end

        assert_equal 200, response.status
        assert_equal true, response.success?

        body = response.body #: as Hash[String, untyped]

        assert_equal 'https://httpbin.org/get', body['url']
      end

      #: -> void
      def test_performs_post_request_and_returns_response
        client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: :soren)

        response = client.post do |req|
          req.path = '/post'
          req.body = { name: 'Sofia' }
          req.headers['Content-Type'] = 'application/json'
        end

        assert_equal 200, response.status
        assert_equal true, response.success?

        body = response.body #: as Hash[String, untyped]

        assert_equal({ 'name' => 'Sofia' }, body['json'])
      end

      #: -> void
      def test_performs_put_request_and_returns_response
        client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: :soren)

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
        client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: :soren)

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
        client = Sofia::Client.new(base_url: 'https://httpbin.org', adapter: :soren)

        response = client.delete do |req|
          req.path = '/delete'
          req.headers['Accept'] = 'application/json'
        end

        assert_equal 200, response.status
        assert_equal true, response.success?

        body = response.body #: as Hash[String, untyped]

        assert_equal 'https://httpbin.org/delete', body['url']
      end
    end
  end
end
