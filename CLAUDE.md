# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
bin/setup                # Install dependencies
bundle exec rake test    # Run all tests
bundle exec rake rubocop # Lint with RuboCop
bundle exec srb tc       # Sorbet type checking (run after every change)
bundle exec rake rbi     # Regenerate the RBI files of Shale mappers and factories
bin/console              # IRB prompt with gem loaded
```

Run a single test file:
```bash
bundle exec ruby -Ilib:test test/sofia/client_test.rb
```

Run the tests against a local checkout of Soren:
```bash
RUBYLIB=../soren/lib bundle exec rake test
```

## Architecture

Sofia is a Ruby gem providing a lightweight HTTP client abstraction with pluggable adapters (similar to Faraday). Ruby >= 3.2 required. Uses Sorbet for static type checking (`# typed: strict` throughout).

**Request lifecycle:**
1. `Sofia.new(base_url:, adapter:, options:)` → `Sofia::Client`
2. User calls `.get`, `.post`, etc. with a block that configures a `Request`
3. Client delegates to the adapter's `.call(request)` method
4. Adapter returns a `Sofia::Response`

**Key classes:**
- `Sofia::Client` — stores base URL, adapter and options; exposes HTTP verb methods
- `Sofia::Request` — Shale mapper whose `path`, `params`, `headers` and `body` the caller's block fills in; builds full URL from base + path + params
- `Sofia::Options` — Shale mapper with the timeouts, validated with ActiveModel and frozen when the client is created
- `Sofia::Response` — result without setters; `#body` parses JSON, `#success?` checks 2xx
- `Sofia::Adapter::Base` — abstract class with the work that adapters share: `.call(request) → Response` parses the URL, has the adapter perform the request and turns the errors of its library into Sofia's
- `Sofia::Adapter::NetHTTP` — default adapter; uses stdlib `Net::HTTP` with SSL auto-detection
- `Sofia::Adapter::Soren` — adapter for the [soren](https://github.com/KubaJadrzak/soren) gem

**Type wrappers** (`lib/sofia/types/`) validate and normalize all inputs at construction time (fail-fast). `BaseUrl` auto-prepends `https://`; `Path` ensures leading `/`; `Headers` defaults to JSON content/accept types; `Body` strips nil values recursively. They all inherit from `Types::Client::Base` and implement `validate_and_normalize`. The types of the request attributes inherit from its subclass `Types::Client::Attribute` and also implement `setter_type`; assigning an attribute casts the value through them. `Params` and `Headers` share `Types::Client::StringHash`.

**Generated types:** Shale defines the mapper attributes at runtime, so Sorbet knows them only from RBI files. `rake rbi` writes these to `rbi/`, which ships with the gem because projects that use Sofia need them too. All other generated RBI files stay in `sorbet/rbi/`.

**Error hierarchy** all inherit from `Sofia::Error::Base < StandardError`: `ArgumentError`, `ConnectionFailed`, `SSLError`, `TimeoutError`, `ParserError`.

## Adding a New Adapter

1. Create `lib/sofia/adapter/your_adapter.rb` with a class that inherits from `Base`, and require it in `lib/sofia/adapter.rb`
2. Implement the abstract methods in `class << self`; `bundle exec srb tc` names the missing ones. `perform_request` sends the request and builds the `Sofia::Response`, and each `*_errors` method lists the exceptions of the library for one Sofia error
3. Register the adapter symbol in `lib/sofia/types/client/adapter.rb`
4. Give it the same tests as the other adapters, so that they stay interchangeable

## Testing Notes

Tests mix real HTTP calls (against httpbin.org) in `test/sofia/client_test.rb` and `test/sofia/adapter/soren_test.rb` with unit tests for type wrappers. The tests in `test/sofia/adapter/` run every adapter through the same responses and failures of a local `TCPServer`. FactoryBot factories live in `test/factories/`.

## RuboCop

Config at `.rubocop.yml` uses `EnabledByDefault: true` (strict). Key limits: method 40 lines, class 200 lines, cyclomatic complexity 12. Trailing commas required in multiline literals.
