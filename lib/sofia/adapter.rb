# typed: strict
# frozen_string_literal: true

module Sofia
  module Adapter; end
end

require_relative 'adapter/base'
require_relative 'adapter/net_http'
require_relative 'adapter/soren'
