/// Every job status the app knows, in one place. Unknown server values map
/// to [JobStatus.unknown] and are never a crash.
///
/// Technicians only see jobs from dispatch onwards (TECHNICIAN_API.md, Nov 2026):
///   dispatched --start--> inProgress --pause--> paused --resume--> inProgress
///   inProgress --complete--> completed --(office)--> invoiced --> paid
/// A job the office cancels or takes back disappears (404); there is no
/// cancelled status in this API. [cancelled] stays only as a defensive mapping.
enum JobStatus {
  dispatched('dispatched'),
  inProgress('in_progress'),
  paused('paused'),
  completed('completed'),
  invoiced('invoiced'),
  paid('paid'),
  cancelled('cancelled'),
  unknown('unknown');

  const JobStatus(this.apiValue);

  /// Value as sent by the API.
  final String apiValue;

  static JobStatus fromApi(Object? raw) {
    if (raw is! String) return JobStatus.unknown;
    final v = raw.trim().toLowerCase().replaceAll(RegExp('[ -]'), '_');
    return switch (v) {
      // `scheduled` / `assigned` are never sent to technicians; mapped defensively.
      'dispatched' || 'assigned' || 'scheduled' => JobStatus.dispatched,
      'in_progress' || 'inprogress' || 'started' => JobStatus.inProgress,
      'paused' || 'on_hold' => JobStatus.paused,
      'completed' || 'complete' => JobStatus.completed,
      'invoiced' => JobStatus.invoiced,
      'paid' => JobStatus.paid,
      'cancelled' || 'canceled' => JobStatus.cancelled,
      _ => JobStatus.unknown,
    };
  }

  /// The technician's work is finished: completed, then invoiced and paid by the office.
  bool get isDone => this == JobStatus.completed || this == JobStatus.invoiced || this == JobStatus.paid;

  /// Done and cancelled jobs are read-only.
  bool get isReadOnly => isDone || this == JobStatus.cancelled;

  bool get isActive => this == JobStatus.inProgress || this == JobStatus.paused;
}
