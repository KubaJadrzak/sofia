# typed: strict
# frozen_string_literal: true

module Sofia
  module Adapter
    # @abstract
    class Base
      class << self
        #: (Sofia::Request request) -> Sofia::Response
        def call(request)
          uri = URI.parse(request.url) #: as URI::HTTP
          perform_request(uri, request)
        rescue *ssl_errors => e
          raise Sofia::Error::SSLError, e
        # HTTP libraries make some timeouts a kind of connection error, so timeouts have to come first.
        rescue *timeout_errors => e
          raise Sofia::Error::TimeoutError, e
        rescue *connection_errors => e
          raise Sofia::Error::ConnectionFailed, e
        rescue *parser_errors => e
          raise Sofia::Error::ParserError, e
        rescue URI::InvalidURIError, JSON::JSONError, *argument_errors => e
          raise Sofia::Error::ArgumentError, e
        end

        private

        # @abstract
        #: (URI::HTTP uri, Sofia::Request request) -> Sofia::Response
        def perform_request(uri, request) = super

        # @abstract
        #: -> Array[singleton(StandardError)]
        def ssl_errors = super

        # @abstract
        #: -> Array[singleton(StandardError)]
        def timeout_errors = super

        # @abstract
        #: -> Array[singleton(StandardError)]
        def connection_errors = super

        # @abstract
        #: -> Array[singleton(StandardError)]
        def parser_errors = super

        # @abstract
        #: -> Array[singleton(StandardError)]
        def argument_errors = super

        #: (Sofia::Request request) -> String?
        def json_body(request)
          body = request.body.to_h
          return if body.empty? || request.http_method == :get

          JSON.generate(body)
        end
      end
    end
  end
end
