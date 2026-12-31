# typed: strict
# frozen_string_literal: true

module Sofia
  class Response

    #: type json = String | Integer | Float | bool | Array[untyped] | Hash[String, untyped] | nil

    #: Integer
    attr_reader :status

    #: Hash[String, Array[String]]
    attr_reader :headers

    #: String?
    attr_reader :raw_body

    #: Sofia::Request
    attr_reader :request

    #: (status: Integer, headers: Hash[String, Array[String]], raw_body: String?, request: Sofia::Request) -> void
    def initialize(status:, headers:, raw_body:, request:)
      @status  = status
      @headers = headers
      @raw_body = raw_body
      @request = request
    end

    #: -> bool
    def success?
      (200..299).include?(@status)
    end

    #: -> bool
    def failure?
      !success?
    end

    #: -> json
    def body
      body = raw_body
      return if body.nil? || body.empty?

      JSON.parse(body)
    rescue JSON::ParserError => e
      raise Sofia::Error::ParserError, e
    end

    #: -> bool
    def client_error?
      (400..499).include?(@status)
    end

    #: -> bool
    def server_error?
      (500..599).include?(@status)
    end
  end
end
