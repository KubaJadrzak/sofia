# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      # @abstract
      #: [Value < Object]
      class Base < Shale::Type::Value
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
