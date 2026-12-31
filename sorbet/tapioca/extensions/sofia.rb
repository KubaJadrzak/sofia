# typed: strict
# frozen_string_literal: true

require_relative '../../../lib/sofia'
require 'factory_bot/sorbet'

FactoryBot.definition_file_paths = [File.expand_path('../../../test/factories', __dir__)]
FactoryBot.find_definitions
