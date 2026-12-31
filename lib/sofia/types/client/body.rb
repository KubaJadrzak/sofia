# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Body < Shale::Type::Value
        class << self
          #: -> singleton(Body)
          def return_type = Body

          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))

          #: (untyped value) -> Body
          def cast(value) = new(value)
        end

        #: Hash[String, untyped]
        attr_reader :body

        #: (?untyped body) -> void
        def initialize(body = nil)
          @body = validate_and_normalize(body) #: Hash[String, untyped]
        end

        #: -> Hash[String, untyped]
        def to_h
          @body.dup
        end

        private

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
