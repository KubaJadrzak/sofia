# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.libs << 'lib'
  t.libs << 'test'
  t.pattern = ENV['TEST'] || 'test/**/*_test.rb'
end

require 'rubocop/rake_task'

RuboCop::RakeTask.new

task :rbi do
  sh 'bundle exec tapioca dsl --only=Tapioca::Compilers::Shale --outdir=rbi'
  sh 'bundle exec tapioca dsl --exclude=Tapioca::Compilers::Shale'
end

task default: %i[test]
