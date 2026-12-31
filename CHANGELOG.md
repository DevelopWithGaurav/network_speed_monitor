## 0.0.2

* Fix: the HTTP probe now caps the whole request (including the response body) at 85% of the interval and always closes its `HttpClient`, so sockets no longer leak on timeouts
* Fix: slow ticks no longer overlap, and no snapshot is emitted after `stop()`
* Fix: `NetworkSpeedIndicator` now picks up a new `monitor` passed on rebuild
* Perf: Android reads `/proc/net/dev` with async I/O instead of spawning an isolate every tick
* Perf: `NetworkSpeedIndicator` only runs its pulse animation when a dot is visible and online
* Replace deprecated `Color.withOpacity` with `withValues`
* Widen SDK constraints to Dart `^3.7.0` / Flutter `>=3.29.0` (the actual minimum)
* Declare supported platforms explicitly; Web is not supported (`dart:io`)
* Docs: correct the platform list and `NetworkQuality` threshold docs, and note the probe's data usage
* Add `/proc/net/dev` parser tests

## 0.0.1

* Initial release
* `NetworkSpeedMonitor` with stream API
* `NetworkSpeedSnapshot` data model with formatting helpers
* `NetworkQuality` enum with labels and icons
* `QualityThresholds` with configurable Kbps cutoffs
* `NetworkSpeedIndicator` widget with `card`, `compact`, and `dot` styles
* Android: reads `/proc/net/dev` for real traffic bytes
* Other platforms: HTTP probe via Cloudflare speed endpoint
* Full unit test coverage for models and monitor lifecycle
