# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = [Symbol, singleton(Sofia::Adapter::Base)]]
      class Adapter < Base
        #: (?untyped adapter) -> void
        def initialize(adapter = nil)
          super
        end

        #: -> Symbol
        def to_sym
          @value[0]
        end

        #: -> singleton(Sofia::Adapter::Base)
        def klass
          @value[1]
        end

        private

        # @override
        #: (untyped adapter) -> [Symbol, singleton(Sofia::Adapter::Base)]
        def validate_and_normalize(adapter)
          case adapter
          when nil, :net_http, 'net_http'
            [:net_http, Sofia::Adapter::NetHTTP]
          when :soren, 'soren'
            [:soren, Sofia::Adapter::Soren]
          else
            raise Sofia::Error::ArgumentError, "unknown adapter #{adapter}"
          end
        end
      end
    end
  end
end
