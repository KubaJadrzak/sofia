# typed: strict
# frozen_string_literal: true

FactoryBot.define do
  #: self as untyped

  factory :request, class: 'Sofia::Request' do
    http_method { :get }
    base_url    { Sofia::Types::Client::BaseUrl.new('https://api.example.com') }
    options     { Sofia::Options.new }

    initialize_with do
      new(http_method: http_method, base_url: base_url, options: options)
    end
  end
end
