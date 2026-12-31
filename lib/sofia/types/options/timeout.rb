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

          #: (untyped value) -> untyped
          def cast(value) = value.is_a?(Numeric) ? value.to_f : value
        end
      end
    end
  end
end
