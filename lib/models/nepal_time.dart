const nepalOffset = Duration(hours: 5, minutes: 45);

DateTime nepalDate(DateTime instant) {
  final local = instant.toUtc().add(nepalOffset);
  return DateTime.utc(local.year, local.month, local.day);
}

Duration untilNextNepalDate(DateTime instant) =>
    nepalDate(instant)
        .add(const Duration(days: 1))
        .subtract(nepalOffset)
        .difference(instant);
