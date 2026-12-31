# typed: strict
# frozen_string_literal: true

module Sofia
  module Adapter
    class Soren < Base
      class << self
        private

        # @override
        #: (URI::HTTP uri, Sofia::Request request) -> Sofia::Response
        def perform_request(uri, request)
          response = build_connection(uri, request.options).send(build_request(uri, request))

          Sofia::Response.new(
            status:   response.code,
            headers:  response.headers,
            raw_body: response.body,
            request:  request,
          )
        end

        # @override
        #: -> Array[singleton(StandardError)]
        def ssl_errors = [::Soren::Error::SSLError]

        # @override
        #: -> Array[singleton(StandardError)]
        def timeout_errors = [::Soren::Error::TimeoutError]

        # @override
        #: -> Array[singleton(StandardError)]
        def connection_errors = [::Soren::Error::ConnectionError, ::Soren::Error::ReadError]

        # @override
        #: -> Array[singleton(StandardError)]
        def parser_errors = [::Soren::Error::ParseError, ::Soren::Error::ProtocolError]

        # @override
        #: -> Array[singleton(StandardError)]
        def argument_errors = [::Soren::Error::ArgumentError]

        #: (URI::HTTP uri, Sofia::Options options) -> ::Soren::Connection
        def build_connection(uri, options)
          ::Soren::Connection.new(
            uri:     uri,
            options: {
              connect_timeout: options.connection_timeout,
              read_timeout:    options.read_timeout,
              write_timeout:   options.write_timeout,
            },
          )
        end

        #: (URI::HTTP uri, Sofia::Request request) -> ::Soren::Request
        def build_request(uri, request)
          ::Soren::Request.new(
            method:  request.http_method,
            target:  uri.request_uri,
            headers: request.headers.to_h,
            body:    json_body(request),
          )
        end
      end
    end
  end
end
