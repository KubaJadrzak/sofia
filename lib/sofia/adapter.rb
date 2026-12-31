# typed: strict
# frozen_string_literal: true

module Sofia
  module Adapter
    # @interface
    module Base
      # @abstract
      #: (Sofia::Request request) -> Sofia::Response
      def call(request) = super
    end
  end
end

require_relative 'adapter/net_http'
require_relative 'adapter/soren'
