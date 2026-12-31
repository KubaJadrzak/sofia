# typed: strict
# frozen_string_literal: true

module Sofia
  class Options < Shale::Mapper
    include Shale::Builder
    include ActiveModel::Validations
    include Shale::Builder::NestedValidations

    attribute :read_timeout, Sofia::Types::Options::Timeout, default: -> { Sofia::Defaults::Timeouts::READ_TIMEOUT }
    attribute :write_timeout, Sofia::Types::Options::Timeout, default: -> { Sofia::Defaults::Timeouts::WRITE_TIMEOUT }
    attribute :connection_timeout, Sofia::Types::Options::Timeout, default: -> { Sofia::Defaults::Timeouts::CONNECTION_TIMEOUT }

    validates :read_timeout, :write_timeout, :connection_timeout, numericality: { only_numeric: true, greater_than: 0, less_than: Float::INFINITY }
  end
end
