# P03 · Hotel booking, first version (Dart)

Extract the ZIP and open a terminal in the extracted folder.

Dart: install the Dart SDK 3.0 or newer; it also comes with Flutter. Everything is in one bin/hotel_booking.dart file; no packages are needed.

```text
dart --version
dart run bin/hotel_booking.dart
dart run bin/hotel_booking.dart --race
```

The normal demo prints:

```text
Free rooms 12-14 Nov: R7, R8
Maya books R7 12-14 Nov: Accepted R101
Omar books R7 13-15 Nov: Unavailable
Nora books R7 14-16 Nov: Accepted R102
Omar books R8 15-15 Nov: InvalidDates
Free rooms 12-14 Nov: R8
Maya cancels R101: True
Free rooms 12-14 Nov: R7, R8
Confirmation emails sent: 2
```

The race demo prints:

```text
Maya and Omar both book R7 for 12-14 Nov at the same moment...
Maya: Accepted R101
Omar: Accepted R102
Confirmed reservations for R7 on 12-14 Nov: 2
Double booking! Both requests checked before either one saved.
```

Reservations are kept in memory, so restarting clears them. The race demo shows the double booking that later practices fix.
