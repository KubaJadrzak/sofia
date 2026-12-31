# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = Sofia::Options]
      class Options < Base
        #: Sofia::Options
        attr_reader :value

        #: (?untyped options) -> void
        def initialize(options = nil)
          super
        end

        private

        # @override
        #: (untyped options) -> Sofia::Options
        def validate_and_normalize(options)
          unless options.nil? || options.is_a?(Hash)
            raise Sofia::Error::ArgumentError, "options must be a Hash, got #{options.class}"
          end

          result = Sofia::Options.new(**options.to_h.compact)
          raise Sofia::Error::ArgumentError, result.errors.full_messages.join(', ') unless result.valid?

          result.freeze
        rescue Shale::UnknownAttributeError => e
          raise Sofia::Error::ArgumentError, e
        end
      end
    end
  end
end
