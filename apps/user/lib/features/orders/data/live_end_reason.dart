enum LiveEndReason {
  delivered,
  cancelled;

  static LiveEndReason? parse(String? value) => switch (value) {
    'DELIVERED' => LiveEndReason.delivered,
    'CANCELLED' => LiveEndReason.cancelled,
    _ => null,
  };
}
