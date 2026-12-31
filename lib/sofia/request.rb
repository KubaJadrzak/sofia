# typed: strict
# frozen_string_literal: true

module Sofia
  class Request < Shale::Mapper
    include Shale::Builder

    attribute :path, Sofia::Types::Client::Path, default: -> { '/' }
    attribute :params, Sofia::Types::Client::Params
    attribute :headers, Sofia::Types::Client::Headers, default: -> { {} }
    attribute :body, Sofia::Types::Client::Body

    class << self
      #: (http_method: Symbol, base_url: Sofia::Types::Client::BaseUrl, ?options: Sofia::Options) { (instance request) -> untyped } -> instance
      def build(http_method:, base_url:, options: Sofia::Options.new, &)
        request = new(http_method: http_method, base_url: base_url, options: options)
        yield(request)
        request
      end
    end

    #: Symbol
    attr_reader :http_method

    #: Sofia::Options
    attr_reader :options

    #: (http_method: Symbol, base_url: Sofia::Types::Client::BaseUrl, ?options: Sofia::Options, **untyped attributes) -> void
    def initialize(http_method:, base_url:, options: Sofia::Options.new, **attributes)
      super(**attributes)
      @http_method = http_method
      @base_url = base_url
      @options = options
    end

    #: -> String
    def url
      base = @base_url.to_s + path.to_s
      query = params.to_s
      return base if query.empty?

      separator = base.include?('?') ? '&' : '?'
      "#{base}#{separator}#{query}"
    end
  end
end
