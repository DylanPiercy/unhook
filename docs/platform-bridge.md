# Native Platform Bridge

The Flutter application owns reusable domain models, validation, configuration
services, presentation state and protocol decoding. Native implementations own
operating-system integrations, local SQLite transactions and runtime enforcement.
The native enforcement path must not require a running Flutter engine.

## Version 1 contract

Android implements this contract. A future Swift implementation can expose the
same channel identifiers, methods and response fields without changing the Dart
feature services. Channel names are stable protocol identifiers, independent of
any future iOS bundle identifier.

All calls use Flutter's standard method codec. Maps are transport details only;
feature services consume typed Dart models. Native implementations must validate
incoming values even when Dart has already validated them.

| Channel (prefix `com.lifeloom.unhook/`) | Method | Arguments | Result |
| --- | --- | --- | --- |
| `platform` | `getPlatformInfo` | None | Map: `platform` (string), `protocolVersion` (integer) |
| `persistence` | `readConfiguration` | None | Configuration snapshot |
| `persistence` | `saveConfiguration` | Configuration snapshot | Committed snapshot with incremented revision |

The platform identifier is `android` or `ios`. The version starts at 1.
`NativePlatformService.readPlatformInfo()` rejects incompatible versions.
Call this service when introducing native feature initialisation; it is not a
service-health check or a mandatory application startup step in this PR.

A configuration snapshot contains:

- `masterEnabled`, `appBlockingEnabled`, `webBlockingEnabled`: booleans.
- `revision`: non-negative integer. Writes require a revision less than the
  signed 64-bit integer maximum.

The database must atomically check the revision and commit the entire snapshot.
A stale revision produces a conflict, not a partial write. The existing SQLite
schema and defaults are unchanged from PR 1.5.

## Errors

Shared Dart exceptions live in `lib/core/exceptions/` and are imported through
`exceptions.dart`. The associated error categories live in `core/enums/`.
Feature-specific exceptions should stay within their owning feature.

Native errors use fixed codes with non-sensitive messages and null details.
Unknown methods return the standard not-implemented response.

| Native code | Dart category |
| --- | --- |
| `invalid_request`, `invalid_configuration` | `invalidRequest` |
| `configuration_conflict` | `configurationConflict` |
| `persistence_error` | `persistenceFailure` |
| `unsupported` or missing implementation | `unavailable` |
| Other native errors | `internalFailure` |

Dart also produces `invalidResponse` for malformed data and
`incompatibleProtocol` when the reported version does not match.
The persistence service translates revision conflicts into
`ConfigurationConflictException` as before.

## Android lifecycle

`MainActivity` delegates registration and cleanup to `PlatformBridge`.
Database operations use a background task queue. The process-wide native database
helper is not closed when a Flutter engine detaches: future Android services
can access it independently. No service or event stream is registered yet.

## Validation

Run unit/widget tests using mocked platform channels, then both integration tests
on an Android emulator. iOS support in Dart is tested using mocked native
responses only; a Swift implementation is not included.
