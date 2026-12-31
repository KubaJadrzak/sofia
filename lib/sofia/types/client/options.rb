# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Options

        #: Sofia::Options
        attr_reader :value

        #: (?untyped options) -> void
        def initialize(options = nil)
          @value = build(options) #: Sofia::Options
        end

        private

        #: (untyped options) -> Sofia::Options
        def build(options)
          case options
          when nil
            Sofia::Options.new
          when Hash
            build_from_hash(options)
          else
            raise Sofia::Error::ArgumentError, "options must be a Hash, got #{options.class}"
          end
        end

        #: (Hash[untyped, untyped] hash) -> Sofia::Options
        def build_from_hash(hash)
          options = Sofia::Options.new(**hash.compact)
          raise Sofia::Error::ArgumentError, options.errors.full_messages.join(', ') unless options.valid?

          options
        rescue Shale::UnknownAttributeError => e
          raise Sofia::Error::ArgumentError, e.message
        end
      end
    end
  end
end
