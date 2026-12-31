# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  class RequestTest < Minitest::Test
    include FactoryBot::Sorbet::TestHelpers

    #: -> void
    def test_initializes_with_http_method_and_base_url
      request = Sofia::Request.new(
        http_method: :get,
        base_url:    Sofia::Types::Client::BaseUrl.new('https://api.example.com'),
      )

      assert_equal :get, request.http_method
      assert_equal 'https://api.example.com/', request.url
    end

    #: -> void
    def test_initializes_with_path_params_headers_and_body
      request = Sofia::Request.new(
        http_method: :post,
        base_url:    Sofia::Types::Client::BaseUrl.new('https://api.example.com'),
        path:        '/users',
        params:      { page: 1 },
        headers:     { 'Accept' => 'text/plain' },
        body:        { name: 'Sofia' },
      )

      assert_equal 'https://api.example.com/users?page=1', request.url
      assert_equal 'text/plain', request.headers['Accept']
      assert_equal({ 'name' => 'Sofia' }, request.body.to_h)
    end

    #: -> void
    def test_builds_request_with_block
      base_url = Sofia::Types::Client::BaseUrl.new('https://api.example.com')

      request = Sofia::Request.build(http_method: :post, base_url: base_url) do |req|
        req.path = '/users'
        req.body = { name: 'Sofia' }
      end

      assert_equal :post, request.http_method
      assert_equal 'https://api.example.com/users', request.url
      assert_equal({ 'name' => 'Sofia' }, request.body.to_h)
    end

    #: -> void
    def test_initializes_with_empty_headers_params_and_body
      request = Sofia::Request.new(
        http_method: :get,
        base_url:    Sofia::Types::Client::BaseUrl.new('https://api.example.com'),
      )

      assert_equal({ 'Content-Type' => 'application/json', 'Accept' => 'application/json' }, request.headers.to_h)
      assert_equal({}, request.body.to_h)
      assert_equal 'https://api.example.com/', request.url
    end

    #: -> void
    def test_sets_path
      request = f.request(:build)

      request.path = '/users'

      assert_equal 'https://api.example.com/users', request.url
    end

    #: -> void
    def test_sets_params_with_hash
      request = f.request(:build)

      request.path = '/users'
      request.params = { page: 1, per_page: 10 }

      assert_equal 'https://api.example.com/users?page=1&per_page=10', request.url
    end

    #: -> void
    def test_modifies_params_via_mutation
      request = f.request(:build)

      request.path = '/users'
      request.params['page'] = 2

      assert_equal 'https://api.example.com/users?page=2', request.url
    end

    #: -> void
    def test_allows_multiple_params_via_mutation
      request = f.request(:build)

      request.path = '/users'

      request.params['page'] = 1
      request.params['per_page'] = 20
      request.params['sort'] = 'desc'

      assert_equal 'https://api.example.com/users?page=1&per_page=20&sort=desc', request.url
    end

    #: -> void
    def test_allows_setting_params_via_hash_and_then_mutating
      request = f.request(:build)

      request.path = '/users'
      request.params = { page: 1 }
      request.params['filter'] = 'active'

      assert_equal 'https://api.example.com/users?page=1&filter=active', request.url
    end

    #: -> void
    def test_sets_headers_with_hash
      request = f.request(:build, http_method: :post)

      request.headers = { 'X-Custom' => 'yes' }

      assert_equal(
        {
          'Content-Type' => 'application/json',
          'Accept'       => 'application/json',
          'X-Custom'     => 'yes',
        },
        request.headers.to_h,
      )
    end

    #: -> void
    def test_modifies_headers_via_mutation
      request = f.request(:build, http_method: :post)

      request.headers['Authorization'] = 'Bearer token'

      assert_equal(
        {
          'Content-Type'  => 'application/json',
          'Accept'        => 'application/json',
          'Authorization' => 'Bearer token',
        },
        request.headers.to_h,
      )
    end

    #: -> void
    def test_allows_multiple_headers_via_mutation
      request = f.request(:build)

      request.headers['X-Request-Id'] = '123'
      request.headers['Authorization'] = 'Bearer token'

      assert_equal(
        {
          'Content-Type'  => 'application/json',
          'Accept'        => 'application/json',
          'X-Request-Id'  => '123',
          'Authorization' => 'Bearer token',
        },
        request.headers.to_h,
      )
    end

    #: -> void
    def test_allows_setting_headers_via_hash_and_then_mutating
      request = f.request(:build)

      request.headers = { 'X-One' => '1' }
      request.headers['X-Two'] = '2'

      assert_equal(
        {
          'Content-Type' => 'application/json',
          'Accept'       => 'application/json',
          'X-One'        => '1',
          'X-Two'        => '2',
        },
        request.headers.to_h,
      )
    end

    #: -> void
    def test_sets_body
      request = f.request(:build, http_method: :post)

      request.body = { name: 'Sofia' }

      assert_equal({ 'name' => 'Sofia' }, request.body.to_h)
    end

    #: -> void
    def test_allows_complex_body_structure
      request = f.request(:build, http_method: :post)

      complex_body = {
        name:     'Sofia',
        age:      30,
        metadata: {
          role:   'admin',
          active: true,
        },
        tags:     %w[ruby api],
      }

      request.body = complex_body

      body = request.body.to_h

      assert_equal 'Sofia', body['name']
      assert_equal 30, body['age']
      assert_equal 'admin', body['metadata']['role']
      assert_equal true, body['metadata']['active']
      assert_equal %w[ruby api], body['tags']
    end

    #: -> void
    def test_url_without_params
      request = f.request(:build)

      request.path = '/users'

      assert_equal 'https://api.example.com/users', request.url
    end

    #: -> void
    def test_url_with_multiple_params
      request = f.request(:build)

      request.path = '/users'
      request.params = { page: 1, sort: 'desc' }

      assert_equal 'https://api.example.com/users?page=1&sort=desc', request.url
    end

    #: -> void
    def test_url_with_multiple_params_provided_via_mutation
      request = f.request(:build)

      request.path = '/search'
      request.params['q'] = 'ruby'
      request.params['page'] = 2
      request.params['per_page'] = 50

      assert_equal 'https://api.example.com/search?q=ruby&page=2&per_page=50', request.url
    end

    #: -> void
    def test_url_with_query_in_path_and_params
      request = f.request(:build)

      request.path = '/users?page=1'
      request.params = { sort: 'desc' }

      assert_equal 'https://api.example.com/users?page=1&sort=desc', request.url
    end

    #: -> void
    def test_clears_params_and_body_when_nil_is_assigned
      request = f.request(:build, http_method: :post)

      request.params = { page: 1 }
      request.body = { name: 'Sofia' }
      request.params = nil
      request.body = nil

      assert_equal({}, request.params.to_h)
      assert_equal({}, request.body.to_h)
    end

    #: -> void
    def test_raises_when_path_is_not_a_string
      request = f.request(:build)

      error = assert_raises(Sofia::Error::ArgumentError) do
        request.path = 123 #: as untyped
      end

      assert_equal 'path must be a String', error.message
    end

    #: -> void
    def test_raises_when_headers_are_not_a_hash
      request = f.request(:build)

      error = assert_raises(Sofia::Error::ArgumentError) do
        request.headers = 'not a hash' #: as untyped
      end

      assert_equal 'headers must be a Hash', error.message
    end

    #: -> void
    def test_raises_when_body_is_not_a_hash
      request = f.request(:build, http_method: :post)

      error = assert_raises(Sofia::Error::ArgumentError) do
        request.body = 'not a hash' #: as untyped
      end

      assert_equal 'body must be a Hash', error.message
    end
  end
end
