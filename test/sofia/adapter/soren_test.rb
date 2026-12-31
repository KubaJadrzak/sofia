# typed: strict
# frozen_string_literal: true

require 'test_helper'
require 'openssl'
require 'securerandom'
require 'socket'

module Sofia
  module Adapter
    class SorenTest < Minitest::Test
      include FactoryBot::Sorbet::TestHelpers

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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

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
        assert_match(/^connection: close\r$/i, head)
        assert_equal '{"name":"Sofia"}', body
      ensure
        server&.close
      end

      #: -> void
      def test_sends_put_request_with_json_body
        server = TCPServer.new('127.0.0.1', 0)
        received = Thread.new do
          socket = server.accept
          head = socket.gets("\r\n\r\n").to_s
          body = socket.read(head[/^content-length: (\d+)/i, 1].to_i)
          socket.write("HTTP/1.1 204 No Content\r\n\r\n")
          socket.close
          [head, body]
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        client.put do |req|
          req.path = '/users/1'
          req.body = { name: 'Sofia' }
        end

        head, body = received.value

        assert head.start_with?("PUT /users/1 HTTP/1.1\r\n")
        assert_equal '{"name":"Sofia"}', body
      ensure
        server&.close
      end

      #: -> void
      def test_sends_patch_request_with_json_body
        server = TCPServer.new('127.0.0.1', 0)
        received = Thread.new do
          socket = server.accept
          head = socket.gets("\r\n\r\n").to_s
          body = socket.read(head[/^content-length: (\d+)/i, 1].to_i)
          socket.write("HTTP/1.1 204 No Content\r\n\r\n")
          socket.close
          [head, body]
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        client.patch do |req|
          req.path = '/users/1'
          req.body = { name: 'Sofia' }
        end

        head, body = received.value

        assert head.start_with?("PATCH /users/1 HTTP/1.1\r\n")
        assert_equal '{"name":"Sofia"}', body
      ensure
        server&.close
      end

      #: -> void
      def test_sends_delete_request_with_json_body
        server = TCPServer.new('127.0.0.1', 0)
        received = Thread.new do
          socket = server.accept
          head = socket.gets("\r\n\r\n").to_s
          body = socket.read(head[/^content-length: (\d+)/i, 1].to_i)
          socket.write("HTTP/1.1 204 No Content\r\n\r\n")
          socket.close
          [head, body]
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        client.delete do |req|
          req.path = '/users/1'
          req.body = { name: 'Sofia' }
        end

        head, body = received.value

        assert head.start_with?("DELETE /users/1 HTTP/1.1\r\n")
        assert_equal '{"name":"Sofia"}', body
      ensure
        server&.close
      end

      #: -> void
      def test_sends_get_request_without_its_body
        server = TCPServer.new('127.0.0.1', 0)
        received = Thread.new do
          socket = server.accept
          head = socket.gets("\r\n\r\n").to_s
          socket.write("HTTP/1.1 204 No Content\r\n\r\n")
          socket.close
          head
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        client.get do |req|
          req.path = '/users'
          req.body = { name: 'Sofia' }
        end

        assert received.value.start_with?("GET /users HTTP/1.1\r\n")
        refute_match(/^content-length:/i, received.value)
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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        response = client.post { |req| req.path = '/users' }

        assert_equal 201, response.status
        assert_equal({ 'set-cookie' => ['a=1', 'b=2'], 'content-length' => ['8'] }, response.headers)
        assert_equal '{"id":1}', response.raw_body
      ensure
        server&.close
      end

      #: -> void
      def test_decompresses_body_when_request_has_its_own_accept_encoding
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          compressed_body = Zlib.gzip('{"id":1}')
          socket.write("HTTP/1.1 200 OK\r\nContent-Encoding: gzip\r\nContent-Length: #{compressed_body.bytesize}\r\n\r\n")
          socket.write(compressed_body)
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        response = client.get do |req|
          req.path = '/'
          req.headers['Accept-Encoding'] = 'gzip'
        end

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
        client = Sofia.new(base_url: "http://[::1]:#{server.local_address.ip_port}", adapter: :soren)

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
        client = Sofia.new(base_url: "http://127.0.0.1:#{port}", adapter: :soren)

        error = assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::ConnectionRefused, error.cause
      end

      #: -> void
      def test_raises_connection_failed_when_host_is_unknown
        client = Sofia.new(base_url: 'http://no-such-host-1234.invalid', adapter: :soren)

        assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end
      end

      #: -> void
      def test_raises_connection_failed_when_address_cannot_be_reached
        client = Sofia.new(base_url: 'http://255.255.255.255', adapter: :soren)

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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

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
          adapter:  :soren,
          options:  { connection_timeout: 0.1 },
        )
        started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        error = assert_raises(Sofia::Error::TimeoutError) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::TimeoutError, error.cause
        assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at, :<, 3
      ensure
        server&.close
      end

      #: -> void
      def test_raises_timeout_error_when_server_does_not_answer
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "http://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :soren,
          options:  { read_timeout: 0.1 },
        )
        started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        error = assert_raises(Sofia::Error::TimeoutError) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::ReadTimeout, error.cause
        assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at, :<, 3
      ensure
        server&.close
      end

      #: -> void
      def test_raises_timeout_error_when_server_does_not_read_the_request
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "http://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :soren,
          options:  { write_timeout: 0.1 },
        )
        started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        error = assert_raises(Sofia::Error::TimeoutError) do
          client.post { |req| req.body = { text: 'x' * 20_000_000 } }
        end

        assert_instance_of ::Soren::Error::WriteTimeout, error.cause
        assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at, :<, 3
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
        client = Sofia.new(base_url: "https://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        error = assert_raises(Sofia::Error::SSLError) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::SSLError, error.cause
      ensure
        server&.close
      end

      #: -> void
      def test_raises_connection_failed_when_https_connection_is_cut_off
        key = OpenSSL::PKey::EC.generate('prime256v1')
        certificate = OpenSSL::X509::Certificate.new
        # OpenSSL looks up trusted certificates by their subject, so each test needs a different one.
        certificate.subject = OpenSSL::X509::Name.parse("/O=#{SecureRandom.hex}/CN=127.0.0.1")
        certificate.issuer = certificate.subject
        certificate.public_key = key
        certificate.not_before = Time.now - 60
        certificate.not_after = Time.now + 60
        certificate.sign(key, 'SHA256')
        OpenSSL::SSL::SSLContext::DEFAULT_CERT_STORE.add_cert(certificate)
        context = OpenSSL::SSL::SSLContext.new
        context.add_certificate(certificate, key)
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          tcp_socket = server.accept
          OpenSSL::SSL::SSLSocket.new(tcp_socket, context).accept.gets("\r\n\r\n")
          tcp_socket.close
        end
        client = Sofia.new(base_url: "https://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        error = assert_raises(Sofia::Error::ConnectionFailed) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::ReadError, error.cause
      ensure
        server&.close
      end

      #: -> void
      def test_raises_ssl_error_when_server_requires_a_client_certificate
        key = OpenSSL::PKey::EC.generate('prime256v1')
        certificate = OpenSSL::X509::Certificate.new
        # OpenSSL looks up trusted certificates by their subject, so each test needs a different one.
        certificate.subject = OpenSSL::X509::Name.parse("/O=#{SecureRandom.hex}/CN=127.0.0.1")
        certificate.issuer = certificate.subject
        certificate.public_key = key
        certificate.not_before = Time.now - 60
        certificate.not_after = Time.now + 60
        certificate.sign(key, 'SHA256')
        OpenSSL::SSL::SSLContext::DEFAULT_CERT_STORE.add_cert(certificate)
        context = OpenSSL::SSL::SSLContext.new
        context.add_certificate(certificate, key)
        context.verify_mode = OpenSSL::SSL::VERIFY_PEER | OpenSSL::SSL::VERIFY_FAIL_IF_NO_PEER_CERT
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          tcp_socket = server.accept
          OpenSSL::SSL::SSLSocket.new(tcp_socket, context).accept
        rescue OpenSSL::SSL::SSLError
          tcp_socket&.read
        end
        client = Sofia.new(base_url: "https://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        error = assert_raises(Sofia::Error::SSLError) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::SSLError, error.cause
        assert_match(/alert certificate required/, error.message)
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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        error = assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end

        assert_instance_of ::Soren::Error::ParseError, error.cause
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
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_parser_error_when_content_encoding_is_not_supported
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 200 OK\r\nContent-Encoding: br\r\nContent-Length: 5\r\n\r\nhello")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end

      #: -> void
      def test_raises_when_http_method_is_not_supported
        request = f.request(:build, http_method: :options)

        error = assert_raises(Sofia::Error::ArgumentError) do
          Sofia::Adapter::Soren.call(request)
        end

        assert_equal 'method must be one of get, post, put, patch, delete', error.message
      end

      #: -> void
      def test_sends_request_once_when_server_does_not_answer
        server = TCPServer.new('127.0.0.1', 0)
        client = Sofia.new(
          base_url: "http://127.0.0.1:#{server.local_address.ip_port}",
          adapter:  :soren,
          options:  { read_timeout: 0.1 },
        )

        assert_raises(Sofia::Error::TimeoutError) do
          client.get { |req| req.path = '/' }
        end
        server.accept

        assert_equal :wait_readable, server.accept_nonblock(exception: false)
      ensure
        server&.close
      end

      #: -> void
      def test_raises_argument_error_when_path_is_not_valid
        client = Sofia.new(base_url: 'https://example.com', adapter: :soren)

        error = assert_raises(Sofia::Error::ArgumentError) do
          client.get { |req| req.path = '/not valid' }
        end

        assert_match(/bad URI/, error.message)
      end

      #: -> void
      def test_raises_argument_error_when_body_cannot_be_converted_to_json
        client = Sofia.new(base_url: 'https://example.com', adapter: :soren)

        assert_raises(Sofia::Error::ArgumentError) do
          client.post { |req| req.body = { total: Float::NAN } }
        end
      end

      #: -> void
      def test_raises_parser_error_when_content_length_is_not_a_number
        server = TCPServer.new('127.0.0.1', 0)
        Thread.new do
          socket = server.accept
          socket.gets("\r\n\r\n")
          socket.write("HTTP/1.1 200 OK\r\nContent-Length: abc\r\n\r\n{}")
          socket.close
        end
        client = Sofia.new(base_url: "http://127.0.0.1:#{server.local_address.ip_port}", adapter: :soren)

        assert_raises(Sofia::Error::ParserError) do
          client.get { |req| req.path = '/' }
        end
      ensure
        server&.close
      end
    end
  end
end
