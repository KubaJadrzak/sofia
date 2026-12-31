# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = String]
      class Path < Attribute
        class << self
          # @override
          #: -> singleton(String)
          def setter_type = String
        end

        #: (?untyped path) -> void
        def initialize(path = '/')
          super
        end

        #: -> String
        def to_s
          @value
        end

        private

        # @override
        #: (untyped path) -> String
        def validate_and_normalize(path)
          raise Sofia::Error::ArgumentError, 'path must be a String' unless path.is_a?(String)

          normalized = path.start_with?('/') ? path.dup : "/#{path}"
          normalized.freeze
        end
      end
    end
  end
end
