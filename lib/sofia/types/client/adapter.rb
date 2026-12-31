# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      class Adapter

        #: singleton(Sofia::Adapter::Base)
        attr_reader :klass

        #: (?untyped adapter) -> void
        def initialize(adapter = nil)
          name, klass = validate_and_set(adapter)
          @name = name #: Symbol
          @klass = klass #: singleton(Sofia::Adapter::Base)
        end

        #: -> Symbol
        def to_sym
          @name
        end

        private

        #: (untyped adapter) -> [Symbol, singleton(Sofia::Adapter::Base)]
        def validate_and_set(adapter)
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
