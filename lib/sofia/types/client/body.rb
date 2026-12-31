# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = Hash[String, untyped]]
      class Body < Attribute
        class << self
          # @override
          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))
        end

        #: (?untyped body) -> void
        def initialize(body = nil)
          super
        end

        #: -> Hash[String, untyped]
        def body
          @value
        end

        #: -> Hash[String, untyped]
        def to_h
          @value.dup
        end

        private

        # @override
        #: (untyped body) -> Hash[String, untyped]
        def validate_and_normalize(body)
          return {} if body.nil?
          raise Sofia::Error::ArgumentError, 'body must be a Hash' unless body.is_a?(Hash)

          normalize_hash(body)
        end

        #: (Hash[untyped, untyped] hash) -> Hash[String, untyped]
        def normalize_hash(hash)
          hash.compact.to_h { |key, value| [key.to_s, normalize(value)] }
        end

        #: (untyped value) -> untyped
        def normalize(value)
          case value
          when Hash then normalize_hash(value)
          when Array then value.compact.map { |item| normalize(item) }
          else value
          end
        end
      end
    end
  end
end
