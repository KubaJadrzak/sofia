# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  class ResponseTest < Minitest::Test
    include FactoryBot::Sorbet::TestHelpers

    #: -> void
    def test_response_exposes_status
      response = f.response(:build)

      assert_equal true, response.success?
      assert_equal false, response.failure?
      assert_equal 200, response.status
    end

    #: -> void
    def test_response_exposes_headers_as_hash
      response = f.response(:build)
      headers = response.headers

      assert_equal true, response.success?
      assert_equal false, response.failure?
      assert_equal headers['Content-Type'], ['application/json']
    end

    #: -> void
    def test_response_exposes_body_as_json
      response = f.response(:build, :json_body)
      body = response.body #: as Hash[String, untyped]

      assert_equal true, response.success?
      assert_equal false, response.failure?
      assert_equal body.dig('data', 'id'), 1
      assert_equal body.dig('data', 'name'), 'Sofia'
    end

    #: -> void
    def test_response_exposes_raw_body_as_string
      response = f.response(:build)
      raw_body = response.raw_body

      assert_equal true, response.success?
      assert_equal false, response.failure?
      assert_equal raw_body, '{"message":"ok"}'
    end

    #: -> void
    def test_response_exposes_client_error
      response = f.response(:build, :client_error)
      body = response.body #: as Hash[String, untyped]

      assert_equal false, response.success?
      assert_equal true, response.failure?
      assert_equal true, response.client_error?
      assert_equal false, response.server_error?
      assert_equal body['error'], 'bad_request'
    end

    #: -> void
    def test_response_exposes_server_error
      response = f.response(:build, :server_error)
      body = response.body #: as Hash[String, untyped]

      assert_equal false, response.success?
      assert_equal true, response.failure?
      assert_equal false, response.client_error?
      assert_equal true, response.server_error?
      assert_equal body['error'], 'internal_server_error'
    end

    #: -> void
    def test_response_raises_when_parser_error
      response = f.response(:build, :parser_error)
      assert_equal true, response.success?
      assert_equal false, response.failure?
      assert_equal 'not valid json {', response.raw_body

      error = assert_raises(Sofia::Error::ParserError) do
        response.body
      end

      assert_match(/unexpected/, error.message)
    end

    #: -> void
    def test_redirect_is_neither_success_nor_error
      response = f.response(:build, status: 302)

      assert_equal false, response.success?
      assert_equal true, response.failure?
      assert_equal false, response.client_error?
      assert_equal false, response.server_error?
    end

    #: -> void
    def test_body_is_nil_when_response_has_no_body
      response = f.response(:build, :no_content)

      assert_equal true, response.success?
      assert_nil response.body
    end

    #: -> void
    def test_body_is_nil_when_raw_body_is_empty
      response = f.response(:build, raw_body: '')

      assert_nil response.body
    end
  end
end
