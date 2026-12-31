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

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ sorbet/ .git .rubocop .ruby-version .byebug_history Gemfile])
    end
  end
  spec.require_paths = ['lib']

  spec.add_dependency 'activemodel', '~> 8.0'
  spec.add_dependency 'shale', '~> 1.3'
  spec.add_dependency 'shale-builder', '~> 0.11'
  spec.add_dependency 'sorbet-runtime', '~> 0.6'
  spec.add_dependency 'soren', '~> 0.2'

  spec.metadata['rubygems_mfa_required'] = 'true'
end
