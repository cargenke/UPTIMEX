import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current time. Overridden in tests so "today", "overdue" and the greeting are stable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
