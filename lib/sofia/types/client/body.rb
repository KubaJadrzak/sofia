# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = Hash[String, untyped]]
      class Body < Base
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
          return {} unless body

          raise Sofia::Error::ArgumentError, 'body must be a Hash' unless body.is_a?(Hash)

          body.each_with_object({}) do |(key, value), acc|
            next if value.nil?

            acc[key.to_s] =
              case value
              when Hash
                validate_and_normalize(value)
              when Array
                validate_and_normalize_array(value)
              else
                value
              end
          end
        end

        #: (Array[untyped] array) -> Array[untyped]
        def validate_and_normalize_array(array)
          array.each_with_object([]) do |value, acc|
            next if value.nil?

            acc << case value
                   when Hash
                     validate_and_normalize(value)
                   when Array
                     validate_and_normalize_array(value)
                   else
                     value
                   end
          end
        end
      end
    end
  end
end
