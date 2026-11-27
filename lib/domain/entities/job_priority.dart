enum JobPriority {
  low,
  normal,
  high,
  urgent;

  /// hive-test sends `medium`, `high` and `urgent` (and presumably `low`). Unknown
  /// or missing values fall back to [normal].
  static JobPriority fromApi(Object? raw) {
    final v = raw is num ? '$raw' : (raw is String ? raw.trim().toLowerCase() : '');
    return switch (v) {
      'low' || '1' => JobPriority.low,
      'normal' || 'medium' || '2' => JobPriority.normal,
      'high' || '3' => JobPriority.high,
      'urgent' || 'critical' || '4' => JobPriority.urgent,
      _ => JobPriority.normal,
    };
  }
}
