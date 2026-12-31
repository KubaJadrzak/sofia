# typed: strict
# frozen_string_literal: true

require 'test_helper'

module Sofia
  module Adapter
    class NetHTTPTest < Minitest::Test
      include FactoryBot::Sorbet::TestHelpers

      #: -> void
      def test_raises_when_http_method_is_not_supported
        request = f.request(:build, http_method: :options)

        error = assert_raises(Sofia::Error::ArgumentError) do
          Sofia::Adapter::NetHTTP.call(request)
        end

        assert_equal 'unsupported HTTP method options', error.message
      end
    end
  end
end
