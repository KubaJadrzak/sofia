# typed: strict
# frozen_string_literal: true

FactoryBot.define do
  #: self as untyped

  factory :response, class: 'Sofia::Response' do
    status   { 200 }
    headers  { { 'Content-Type' => ['application/json'] } }
    raw_body { '{"message":"ok"}' }
    association :request

    initialize_with do
      new(
        status:   status,
        headers:  headers,
        raw_body: raw_body,
        request:  request,
      )
    end

    trait :no_content do
      status { 204 }
      raw_body { nil }
    end

    trait :client_error do
      status { 400 }
      raw_body { '{"error":"bad_request"}' }
    end

    trait :server_error do
      status { 500 }
      raw_body { '{"error":"internal_server_error"}' }
    end

    trait :json_body do
      raw_body { '{"data":{"id":1,"name":"Sofia"}}' }
      headers  { { 'Content-Type' => ['application/json'] } }
    end

    trait :parser_error do
      raw_body { 'not valid json {' }
      headers  { { 'Content-Type' => ['application/json'] } }
    end
  end
end
