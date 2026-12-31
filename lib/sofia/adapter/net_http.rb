# typed: strict
# frozen_string_literal: true

module Sofia
  module Adapter
    class NetHTTP < Base
      class << self
        private

        # @override
        #: (URI::HTTP uri, Sofia::Request request) -> Sofia::Response
        def perform_request(uri, request)
          net_request = build_request(uri, request)
          response = build_connection(uri, request.options).start { |connection| exchange(connection, net_request) }

          Sofia::Response.new(
            status:   response.code.to_i,
            headers:  response.to_hash,
            raw_body: response.body,
            request:  request,
          )
        end

        # @override
        #: -> Array[singleton(StandardError)]
        def ssl_errors = [OpenSSL::SSL::SSLError]

        # @override
        #: -> Array[singleton(StandardError)]
        def timeout_errors = [Net::OpenTimeout, Net::ReadTimeout, Net::WriteTimeout, Errno::ETIMEDOUT]

        # @override
        #: -> Array[singleton(StandardError)]
        def connection_errors = [IOError, SystemCallError, SocketError, Net::ProtocolError]

        # @override
        #: -> Array[singleton(StandardError)]
        def parser_errors = [Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError, Zlib::Error]

        # @override
        #: -> Array[singleton(StandardError)]
        def argument_errors = [::ArgumentError]

        #: (URI::HTTP uri, Sofia::Options options) -> Net::HTTP
        def build_connection(uri, options)
          connection = Net::HTTP.new(uri.hostname, uri.port)
          connection.use_ssl = uri.scheme == 'https'
          connection.open_timeout = options.connection_timeout
          connection.read_timeout = options.read_timeout
          connection.write_timeout = options.write_timeout
          connection.ignore_eof = false
          connection.max_retries = 0
          connection
        end

        #: (URI::HTTP uri, Sofia::Request request) -> Net::HTTPRequest
        def build_request(uri, request)
          net_request = request_class(request.http_method).new(uri.request_uri)
          net_request['Connection'] = 'close'
          request.headers.each { |name, value| net_request[name] = value }
          net_request.body = json_body(request)
          net_request
        end

        #: (Net::HTTP connection, Net::HTTPRequest net_request) -> Net::HTTPResponse
        def exchange(connection, net_request)
          connection.request(net_request) { |response| response.decode_content = true }
        rescue OpenSSL::SSL::SSLError => e
          # After the handshake, only an alert from the server is about TLS, such as a missing client certificate.
          raise if e.message.include?('alert')

          raise Sofia::Error::ConnectionFailed, e
        end

        #: (Symbol http_method) -> singleton(Net::HTTPRequest)
        def request_class(http_method)
          case http_method
          when :get then Net::HTTP::Get
          when :post then Net::HTTP::Post
          when :put then Net::HTTP::Put
          when :patch then Net::HTTP::Patch
          when :delete then Net::HTTP::Delete
          else raise Sofia::Error::ArgumentError, "unsupported HTTP method #{http_method}"
          end
        end
      end
    end
  end
end
