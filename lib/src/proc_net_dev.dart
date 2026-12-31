import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;

const String _procNetDevPath = '/proc/net/dev';

/// Reads /proc/net/dev asynchronously and returns (totalRxBytes, totalTxBytes).
///
/// The file is a tiny kernel-generated text file, so a non-blocking async read
/// is cheaper than spawning an isolate on every tick. Returns (0, 0) if the
/// file can't be read (e.g. the device restricts access).
Future<(int, int)> readProcNetDevAsync() async {
  try {
    final content = await File(_procNetDevPath).readAsString();
    return parseProcNetDev(content);
  } catch (_) {
    return (0, 0);
  }
}

/// Synchronous variant of [readProcNetDevAsync], usable with `compute()`.
(int, int) readProcNetDev(void _) {
  try {
    return parseProcNetDev(File(_procNetDevPath).readAsStringSync());
  } catch (_) {
    return (0, 0);
  }
}

/// Returns the raw contents of /proc/net/dev, for debugging.
///
/// The unused parameter lets this be passed straight to `compute()`:
/// `await compute(readProcNetDevRaw, null)`. On error, returns a string
/// starting with `ERROR:`.
String readProcNetDevRaw(void _) {
  try {
    return File(_procNetDevPath).readAsStringSync();
  } catch (e) {
    return 'ERROR: $e';
  }
}

/// Sums rx/tx bytes across all non-loopback interfaces in /proc/net/dev
/// [content].
@visibleForTesting
(int, int) parseProcNetDev(String content) {
  int totalRx = 0;
  int totalTx = 0;

  for (final line in content.split('\n')) {
    final trimmed = line.trim();

    if (trimmed.isEmpty || trimmed.startsWith('Inter') || trimmed.startsWith('face')) continue;

    final colonIdx = trimmed.indexOf(':');
    if (colonIdx == -1) continue;

    // Skip loopback
    if (trimmed.substring(0, colonIdx).trim() == 'lo') continue;

    final afterColon = trimmed.substring(colonIdx + 1).trim();
    final parts = afterColon.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();

    if (parts.length < 9) continue;

    final rx = int.tryParse(parts[0]); // rx_bytes
    final tx = int.tryParse(parts[8]); // tx_bytes
    if (rx == null || tx == null) continue;

    totalRx += rx;
    totalTx += tx;
  }

  return (totalRx, totalTx);
}
