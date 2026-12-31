# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = Hash[String, String]]
      class Params < StringHash
        class << self
          # @override
          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))
        end

        #: (?untyped params) -> void
        def initialize(params = nil)
          super(params.nil? ? {} : params)
        end

        #: -> String
        def to_s
          URI.encode_www_form(@value)
        end

        private

        # @override
        #: -> String
        def name = 'param'
      end
    end
  end
end
