enum EventCategory {
  academic,
  workshop,
  seminar,
  cultural,
  sports,
  personal,
  other;

  /// Parses a stored `events.category` value, falling back to [other].
  static EventCategory fromName(String name) {
    return EventCategory.values.firstWhere(
      (category) => category.name == name,
      orElse: () => EventCategory.other,
    );
  }
}
