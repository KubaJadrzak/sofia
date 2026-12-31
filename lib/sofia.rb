# typed: strict
# frozen_string_literal: true

require 'uri'
require 'net/http'
require 'json'
require 'active_model'
require 'shale'
require 'shale/builder'
require 'shale/builder/nested_validations'
require 'sorbet-runtime'
require 'soren'

require_relative 'sofia/version'
require_relative 'sofia/error'
require_relative 'sofia/defaults'
require_relative 'sofia/types'
require_relative 'sofia/options'
require_relative 'sofia/request'
require_relative 'sofia/response'
require_relative 'sofia/adapter'
require_relative 'sofia/client'

module Sofia
  class << self
    #: (base_url: String, ?adapter: (Symbol | String)?, ?options: Hash[Symbol, Numeric?]?) -> Sofia::Client
    def new(base_url:, adapter: nil, options: nil)
      Client.new(base_url: base_url, adapter: adapter, options: options)
    end
  end
end
