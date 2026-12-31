# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Params < Shale::Type::Value
        class << self
          #: -> singleton(Params)
          def return_type = Params

          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))

          #: (untyped value) -> Params
          def cast(value) = new(value)
        end

        #: (?untyped params) -> void
        def initialize(params = nil)
          @params = validate_and_normalize(params || {}) #: Hash[String, String]
        end

        #: (untyped key) -> String?
        def [](key)
          @params[key.to_s]
        end

        #: (untyped key, untyped value) -> void
        def []=(key, value)
          @params[key.to_s] = value.to_s
        end

        #: -> Hash[String, String]
        def to_h
          @params.dup
        end

        #: -> String
        def to_s
          URI.encode_www_form(@params)
        end

        private

        #: (untyped params) -> Hash[String, String]
        def validate_and_normalize(params)
          raise Sofia::Error::ArgumentError, 'params must be a Hash' unless params.is_a?(Hash)

          normalized = {} #: Hash[String, String]

          params.each do |key, value|
            next if value.nil?

            if value.is_a?(Hash) || value.is_a?(Array)
              raise Sofia::Error::ArgumentError, "invalid param value for #{key}"
            end

            normalized[key.to_s] = value.to_s
          end

          normalized
        end
      end
    end
  end
end
