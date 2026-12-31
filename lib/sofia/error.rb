# typed: strict
# frozen_string_literal: true

module Sofia
  module Error
    # @abstract
    class Base < StandardError; end
  end
end

require_relative 'error/connection_failed'
require_relative 'error/ssl_error'
require_relative 'error/timeout_error'
require_relative 'error/parser_error'
require_relative 'error/argument_error'
