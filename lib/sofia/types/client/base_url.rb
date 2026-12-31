# typed: strict
# frozen_string_literal: true

module Sofia
  module Types
    module Client
      #: [Value = String]
      class BaseUrl < Base
        #: -> String
        def to_s
          @value
        end

        private

        # @override
        #: (untyped base_url) -> String
        def validate_and_normalize(base_url)
          unless base_url.is_a?(String) && !base_url.strip.empty?
            raise Sofia::Error::ArgumentError, 'base_url must be a non-empty String'
          end

          url = base_url.match?(%r{\A\w+://}) ? base_url : "https://#{base_url}"
          uri = URI.parse(url)
          unless uri.is_a?(URI::HTTP) && !uri.host.to_s.empty?
            raise Sofia::Error::ArgumentError, 'base_url must be an HTTP(S) URL with a host'
          end

          url.chomp('/').freeze
        rescue URI::InvalidURIError => e
          raise Sofia::Error::ArgumentError, e
        end
      end
    end
  end
end
