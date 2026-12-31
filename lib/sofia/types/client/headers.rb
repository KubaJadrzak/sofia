# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = Hash[String, String]]
      class Headers < StringHash
        NAME = /\A[\w!#$%&'*+\-.^`|~]+\z/

        class << self
          # @override
          #: -> T::Types::Base
          def setter_type = T::Utils.coerce(T::Hash[T.untyped, T.untyped])
        end

        #: (?untyped headers) -> void
        def initialize(headers = {})
          super
        end

        #: { ([String, String]) -> untyped } -> Hash[String, String]
        def each(&)
          @value.each(&)
        end

        private

        # @override
        #: -> String
        def name = 'header'

        # @override
        #: -> Hash[String, String]
        def defaults = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }

        # @override
        #: (Hash[String, String] hash, untyped key, untyped value) -> void
        def assign(hash, key, value)
          unless key.to_s.valid_encoding? && key.to_s.match?(NAME)
            raise Sofia::Error::ArgumentError, "invalid header name #{key.to_s.inspect}"
          end

          if value.to_s.include?("\r") || value.to_s.include?("\n")
            raise Sofia::Error::ArgumentError, "header #{key.to_s.inspect} must not contain line breaks"
          end

          super
        end

        # @override
        #: (Hash[String, String] hash, untyped key) -> String
        def find_key(hash, key)
          hash.keys.find { |existing_key| existing_key.casecmp?(key.to_s) } || key.to_s
        end
      end
    end
  end
end
