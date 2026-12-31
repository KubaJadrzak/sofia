# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      # @abstract
      #: [Value = Hash[String, String]]
      class StringHash < Attribute
        #: (untyped key) -> String?
        def [](key)
          @value[find_key(@value, key)]
        end

        #: (untyped key, untyped value) -> void
        def []=(key, value)
          assign(@value, key, value)
        end

        #: -> Hash[String, String]
        def to_h
          @value.dup
        end

        private

        # @abstract
        #: -> String
        def name = super

        #: -> Hash[String, String]
        def defaults = {}

        # @override
        #: (untyped values) -> Hash[String, String]
        def validate_and_normalize(values)
          raise Sofia::Error::ArgumentError, "#{name}s must be a Hash" unless values.is_a?(Hash)

          normalized = defaults
          values.compact.each { |key, value| assign(normalized, key, value) }
          normalized
        end

        #: (Hash[String, String] hash, untyped key, untyped value) -> void
        def assign(hash, key, value)
          if value.is_a?(Hash) || value.is_a?(Array)
            raise Sofia::Error::ArgumentError, "invalid #{name} value for #{key}"
          end

          if value.nil?
            hash.delete(find_key(hash, key))
          else
            hash[find_key(hash, key)] = value.to_s
          end
        end

        #: (Hash[String, String] _hash, untyped key) -> String
        def find_key(_hash, key) = key.to_s
      end
    end
  end
end
