# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      # @abstract
      #: [Value < Object]
      class Attribute < Base
        class << self
          #: -> self
          def return_type = self

          # @abstract
          #: -> (T::Types::Base | Class[top])
          def setter_type = super

          #: (untyped value) -> instance
          def cast(value) = new(value)
        end
      end
    end
  end
end
