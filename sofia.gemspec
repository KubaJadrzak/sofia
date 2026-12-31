# frozen_string_literal: true

require_relative 'lib/sofia/version'

Gem::Specification.new do |spec|
  spec.name = 'sofia'
  spec.version = Sofia::VERSION
  spec.authors = ['KubaJadrzak']
  spec.email = ['kuba.jadrzak@gmail.com']

  spec.summary = 'Simple HTTP abstraction layer'
  spec.homepage = 'https://github.com/KubaJadrzak/sofia'
  spec.license = 'MIT'
  spec.required_ruby_version = '>= 3.2.0'

  spec.files = Dir.glob(%w[lib/**/*.rb rbi/**/*.rbi sig/**/*.rbs CHANGELOG.md LICENSE.txt README.md], base: __dir__)
  spec.require_paths = ['lib']

  spec.add_dependency 'activemodel', '~> 8.0'
  spec.add_dependency 'shale', '~> 1.3'
  spec.add_dependency 'shale-builder', '~> 0.11'
  spec.add_dependency 'sorbet-runtime', '~> 0.6'
  spec.add_dependency 'soren', '~> 0.2.0'

  spec.metadata['rubygems_mfa_required'] = 'true'
end
