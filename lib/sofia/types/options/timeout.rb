# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Options
      class Timeout < Shale::Type::Value
        class << self
          #: -> singleton(Float)
          def return_type = Float

          #: -> singleton(Numeric)
          def setter_type = Numeric

          #: (untyped value) -> Float?
          def cast(value)
            return if value.nil?
            raise Sofia::Error::ArgumentError, "timeout must be a number, got #{value.inspect}" unless value.is_a?(Numeric)

            value.to_f
          end
        end
      end
    end
  end
end
