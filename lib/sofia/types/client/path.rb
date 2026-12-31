# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Path < Shale::Type::Value
        class << self
          #: -> singleton(Path)
          def return_type = Path

          #: -> singleton(String)
          def setter_type = String

          #: (untyped value) -> Path
          def cast(value) = new(value)
        end

        #: (?untyped path) -> void
        def initialize(path = '/')
          @path = validate_and_normalize(path).freeze #: String
        end

        #: -> String
        def to_s
          @path
        end

        private

        #: (untyped path) -> String
        def validate_and_normalize(path)
          raise Sofia::Error::ArgumentError, 'path must be a String' unless path.is_a?(String)

          path.start_with?('/') ? path : "/#{path}"
        end
      end
    end
  end
end
