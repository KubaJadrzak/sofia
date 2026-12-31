# typed: strict
# frozen_string_literal: true

require 'test_helper'
require 'openssl'
require 'socket'

module Sofia
  module Adapter
    class NetHTTPTest < Minitest::Test
      include FactoryBot::Sorbet::TestHelpers

      #: -> void
      def test_raises_when_http_method_is_not_supported
        request = f.request(:build, http_method: :options)

        error = assert_raises(Sofia::Error::ArgumentError) do
          Sofia::Adapter::NetHTTP.call(request)
        end

        assert_equal 'unsupported HTTP method options', error.message
      end

      #: -> void
      def test_sends_path_params_headers_and_json_body
        server = TCPServer.new('127.0.0.1', 0)
        received = Thread.new do
          socket = server.accept
          head = socket.gets("\r\n\r\n").to_s
          body = socket.read(head[/^content-length: (\d+)/i, 1].to_i)
          socket.write("HTTP/1.1 204 No Content\r\n\r\n")
          socket.close
          [head, body]
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        client.post do |req|
          req.path = '/users'
          req.params = { page: 1 }
          req.headers['X-Request-Id'] = '123'
          req.body = { name: 'Sofia' }
        end

        head, body = received.value

        assert head.start_with?("POST /users?page=1 HTTP/1.1\r\n")
        assert_includes head, "Content-Type: application/json\r\n"
        assert_includes head, "Accept: application/json\r\n"
        assert_includes head, "X-Request-Id: 123\r\n"
        assert_equal '{"name":"Sofia"}', body
      ensure
        server&.close
      end

      #: -> void
      def test_returns_status_headers_and_body
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 201 Created\r\nSet-Cookie: a=1\r\nSet-Cookie: b=2\r\nContent-Length: 8\r\n\r\n{\"id\":1}")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        response = client.post { |req| req.path = '/users' }

        assert_equal 201, response.status
        assert_equal({ 'set-cookie' => ['a=1', 'b=2'], 'content-length' => ['8'] }, response.headers)
        assert_equal '{"id":1}', response.raw_body
      ensure
        server&.close
      end

      #: -> void
      def test_connects_to_ipv6_address
        skip 'IPv6 is not available' if Socket.ip_address_list.none?(&:ipv6_loopback?)

        server = TCPServer.new('::1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\n{}")
          socket.close
        end
        client = Sofia.new(base_url: "http://[::1]:#{server.local_address.ip_port}", adapter: :net_http)

        response = client.get { |req| req.path = '/' }

        assert_equal 200, response.status
      ensure
        server&.close
      end

      #: -> void
      def test_raises_connection_failed_when_nothing_listens
        server = TCPServer.new('127.0.0.1', 0)
        port = server.local_address.ip_port
        server.close
        client = Sofia.new(base_url: "http://127.0.0.1:#{port}", adapter: :net_http)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end
      end

      #: -> void
      def test_raises_connection_failed_when_host_is_unknown
        client = Sofia.new(base_url: 'http://no-such-host-1234.invalid', adapter: :net_http)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end
      end

      #: -> void
      def test_raises_connection_failed_when_address_cannot_be_reached
        client = Sofia.new(base_url: 'http://255.255.255.255', adapter: :net_http)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end
      end

      #: -> void
      def test_raises_connection_failed_when_server_closes_connection_without_answering
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.post { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_connection_failed_when_server_closes_connection_inside_the_body
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 200 OK\r\nContent-Length: 10\r\n\r\nhalf")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.post { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_timeout_error_when_tls_handshake_is_not_answered
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "https://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :net_http,
          options:  { connection_timeout: 0.1 },
        )

        assert_raises(Sofia::Error::TimeoutError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_timeout_error_when_server_does_not_answer
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "http://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :net_http,
          options:  { read_timeout: 0.1 },
        )

        assert_raises(Sofia::Error::TimeoutError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_timeout_error_when_server_does_not_read_the_request
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "http://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :net_http,
          options:  { write_timeout: 0.1 },
        )

        assert_raises(Sofia::Error::TimeoutError) do
          client.post { |req| req.body = { text: 'x' * 20_000_000 } }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_ssl_error_when_certificate_is_not_trusted
        key = OpenSSL::PKey::EC.generate('prime256v1')
        certificate = OpenSSL::X509::Certificate.new
        certificate.subject = OpenSSL::X509::Name.parse('/CN=127.0.0.1')
        certificate.issuer = certificate.subject
        certificate.public_key = key
        certificate.not_before = Time.now - 60
        certificate.not_after = Time.now + 60
        certificate.sign(key, 'SHA256')
        context = OpenSSL::SSL::SSLContext.new
        context.add_certificate(certificate, key)
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          OpenSSL::SSL::SSLSocket.new(server.accept, context).accept
        rescue OpenSSL::SSL::SSLError
          nil
        end
        client = Sofia.new(base_url: "https://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        assert_raises(Sofia::Error::SSLError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_parser_error_when_response_is_not_http
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("this is not HTTP\r\n\r\n")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_parser_error_when_compressed_body_is_corrupt
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: 8\r\n\r\nnot gzip")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :net_http)

        assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end
    end
  end
end
