# typed: strict
# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path('../lib', __dir__)
require 'sofia'

require 'minitest/autorun'
require 'byebug'

require 'factory_bot/sorbet'

FactoryBot.definition_file_paths = [File.expand_path('factories', __dir__)]
FactoryBot.find_definitions
