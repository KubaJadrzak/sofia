# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Headers < Shale::Type::Value
        class << self
          #: -> singleton(Headers)
          def return_type = Headers

          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T::Hash[T.untyped, T.untyped])

          #: (untyped value) -> Headers
          def cast(value) = new(value)
        end

        #: (?untyped headers) -> void
        def initialize(headers = {})
          defaults = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
          headers = validate_and_normalize(headers)
          @headers = defaults.merge(headers) #: Hash[String, String]
        end

        #: (untyped key) -> String?
        def [](key)
          @headers[key.to_s]
        end

        #: (untyped key, untyped value) -> void
        def []=(key, value)
          @headers[key.to_s] = value.to_s
        end

        #: -> Hash[String, String]
        def to_h
          @headers.dup
        end

        #: { ([String, String]) -> untyped } -> Hash[String, String]
        def each(&)
          @headers.each(&)
        end

        private

        #: (untyped headers) -> Hash[String, String]
        def validate_and_normalize(headers)
          raise Sofia::Error::ArgumentError, 'headers must be a Hash' unless headers.is_a?(Hash)

          normalized = {} #: Hash[String, String]

          headers.each do |key, value|
            next if value.nil?

            if value.is_a?(Hash) || value.is_a?(Array)
              raise Sofia::Error::ArgumentError, "invalid header value for #{key}"
            end

            normalized[key.to_s] = value.to_s
          end

          normalized
        end
      end
    end
  end
end
