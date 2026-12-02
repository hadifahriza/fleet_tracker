import 'dart:math' as math;

/// Injectable id factory, so tests get predictable ids.
typedef IdGenerator = String Function();

final _random = math.Random.secure();

/// 128 random bits as 32 hex characters. Ids are created on the device, which
/// may be offline, so they must not depend on a server sequence.
String randomId() => [
  for (var i = 0; i < 16; i++)
    _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
].join();
