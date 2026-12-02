/// Injectable "now". Use cases take a [Clock] instead of calling
/// `DateTime.now()` so status rules can be tested deterministically.
typedef Clock = DateTime Function();

DateTime systemClock() => DateTime.now();
