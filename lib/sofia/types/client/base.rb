# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      # @abstract
      #: [Value < Object]
      class Base < Shale::Type::Value
        class << self
          #: -> self
          def return_type = self

          # @abstract
          #: -> (T::Types::Base | Class[top])
          def setter_type = super

          #: (untyped value) -> instance
          def cast(value) = new(value)
        end

        #: (untyped value) -> void
        def initialize(value)
          @value = validate_and_normalize(value) #: Value
        end

        private

        # @abstract
        #: (untyped value) -> Value
        def validate_and_normalize(value) = super
      end
    end
  end
end
