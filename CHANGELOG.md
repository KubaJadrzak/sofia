## [Unreleased]

## [0.2.0] - Unreleased

### Added

- RBI files for the attributes of `Sofia::Request` and `Sofia::Options`, so that Sorbet knows them in projects that use Sofia.
- `Sofia::Request.new` takes `path`, `params`, `headers` and `body`.

### Changed

- Soren gem updated to 0.2, whose [changelog](https://github.com/KubaJadrzak/soren/blob/master/CHANGELOG.md) lists all its changes. The `:soren` adapter now verifies HTTPS certificates and raises `Sofia::Error::SSLError` for one it does not trust, and its `read_timeout` limits the time for the whole response.
- `Sofia::Request` and `Sofia::Options` are Shale mappers. Sofia now depends on `activemodel`, `shale`, `shale-builder` and `sorbet-runtime`, and requires Ruby 3.2.
- `Sofia::Options` returns its timeouts as `Float`. Created directly, it reports an invalid timeout through `valid?` instead of raising; `Sofia.new` still raises `Sofia::Error::ArgumentError`.
- `base_url` must be an HTTP(S) URL with a host. Anything else raises `Sofia::Error::ArgumentError`.
- `Sofia::Adapter::Base` does the work that adapters share. An adapter implements `perform_request` and lists the errors of its library, instead of implementing `call`.
- An unknown option raises `Sofia::Error::ArgumentError` instead of Ruby's `ArgumentError`.
- The case of a header name no longer matters, so `headers['accept'] = 'text/html'` replaces the default `Accept` header instead of adding a second one.
- An invalid header name and a line break in a header value raise `Sofia::Error::ArgumentError`.
- An infinite timeout raises `Sofia::Error::ArgumentError` when the client is created. Each adapter raised a `RangeError` for some of them.
- Assigning nil to a single header or param removes it instead of sending it empty, and assigning an Array or Hash raises `Sofia::Error::ArgumentError`, as it already did for a whole Hash of them.

### Fixed

- `require 'sofia'` works without the `byebug` gem.
- Timeouts of the `:soren` adapter raise `Sofia::Error::TimeoutError` instead of `ConnectionFailed`.
- Every network error, write timeout, invalid response and corrupt compressed body raises a `Sofia::Error`. Some raised an error of `Net::HTTP` or Soren.
- The `:net_http` adapter raises `Sofia::Error::ConnectionFailed` when the connection closes inside the body. It used to return the part that had arrived as a successful response.
- An HTTPS connection that breaks after the handshake raises `Sofia::Error::ConnectionFailed`. The `:net_http` adapter raised `SSLError`, and `:soren` an error of OpenSSL.
- The `:net_http` adapter decompresses the body also for a request with its own `Accept-Encoding` header.
- The `:net_http` adapter sends every request once. A `get`, `put` or `delete` without an answer used to be sent again, which doubled the `read_timeout`.
- A path that is not valid in a URL and a body that cannot be converted to JSON raise `Sofia::Error::ArgumentError`. A number such as `Float::NAN` used to be sent as invalid JSON.
- A proxy that refuses the connection raises `Sofia::Error::ConnectionFailed`.
- The scheme of `base_url` can be in uppercase.
- The `:soren` adapter works in scripts that do not load `resolv` themselves.
- URLs with an IPv6 address work.
- Params are added with `&` to a path that already has a query string.
- `Sofia::Error::ParserError` says what is wrong with the JSON.
- Assigning a path no longer freezes the given String.

### Removed

- `Sofia::Types::Options::Timeout::Base`, `Read`, `Write` and `Connection`. `Sofia::Types::Options::Timeout` replaces them.
- `Sofia::Client::HTTP_METHODS`.

## [0.1.5] - 2026-04-20

### Fixed

- Properly handle responses with empty '' body.

## [0.1.4] - 2026-04-20

### Added

- Soren gem updated to 0.1.5

## [0.1.3] - 2026-04-17

### Added

- Soren gem updated to 0.1.3

## [0.1.2] - 2026-04-17

### Added

- Soren adapter (`adapter: :soren`) — a second pluggable HTTP backend backed by the [soren](https://github.com/KubaJadrzak/soren) gem.

### Fixed

- `Sofia::Response#headers` now returns `Hash[String, Array[String]]` instead of `Hash[String, String]`, correctly preserving multi-value headers such as `Set-Cookie`.

## [0.1.0] - 2025-09-25

- Initial release
