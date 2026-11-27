import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/work_parsers.dart';
import 'package:uptimex/domain/entities/job.dart';
import 'package:uptimex/domain/entities/job_detail.dart';
import 'package:uptimex/domain/entities/job_status.dart';
import 'package:uptimex/domain/today_plan.dart';

import '../helpers/helpers.dart';

/// The REAL captured job (hive-test, 2026-11-12) with the November 2026 additions
/// written in as TECHNICIAN_API.md documents them. Not a capture: replace with a
/// real response once hive-test runs the update.
Map<String, dynamic> nov2026Body() {
  final body = loadFixture('real/job_detail.json');
  final data = body['data'] as Map<String, dynamic>;
  (data['report'] as Map<String, dynamic>).addAll({
    'technician_recommendation': 'Replace the bucket cylinder seals within 2 weeks',
    'sub_job_id': 4,
    'sub_job_options': [
      {'id': 4, 'name': 'Hose replacement'},
      {'id': 5, 'name': 'Service'},
      {'name': 'no id: skipped'},
    ],
    'sub_job_required': true,
    'work_location': '',
    'work_location_suggestion': 'Nairobi site, Mombasa Road',
    'work_latitude': '-1.394512',
    'work_longitude': 36.943817,
  });
  data['billing'] = {
    'basis': 'amc',
    'label': 'Covered by AMC (AMC-2026-014, until 11 Nov 2027)',
    'unit_on_amc': true,
    'contract': {
      'number': 'AMC-2026-014',
      'name': 'Develon gold',
      'start_date': '2026-11-11',
      'end_date': '2027-11-11',
      'current': true,
      'coverage': [
        'Labour',
        {'name': 'Filters', 'detail': 'every 250 hours'},
      ],
    },
  };
  data['technician_signature'] = {
    'signed_at': '2026-11-12T10:00:00+03:00',
    'url': 'https://hive-test.cargen.org/api/technician/v1/jobs/7/technician-signature',
  };
  (data['actions'] as Map<String, dynamic>)['missing_to_complete'] = {
    'work_location': 'Enter where the work was done.',
  };
  return body;
}

void main() {
  group('job detail, November 2026 fields', () {
    test('sub jobs, work location, recommendation, billing, technician signature, missing', () {
      final d = JobDetailDto.fromBody(nov2026Body())!.toEntity();
      expect(d.subJobOptions, const [
        SubJobOption(id: '4', name: 'Hose replacement'),
        SubJobOption(id: '5', name: 'Service'),
      ]);
      expect(d.subJobRequired, isTrue);
      expect(d.workLocationSuggestion, 'Nairobi site, Mombasa Road');
      expect(d.report.subJobId, '4');
      expect(d.report.workLocation, isNull); // '' means not set
      expect((d.report.workLatitude, d.report.workLongitude), (-1.394512, 36.943817));
      expect(d.report.technicianRecommendation, 'Replace the bucket cylinder seals within 2 weeks');
      expect(d.report.hasNotes, isTrue);

      final b = d.billing!;
      expect(
        (b.basis, b.unitOnAmc, b.label),
        (
          BillingBasis.amc,
          true,
          'Covered by AMC (AMC-2026-014, until 11 Nov 2027)',
        ),
      );
      expect(b.contract!.number, 'AMC-2026-014');
      expect(b.contract!.endDate, DateTime(2027, 11, 11));
      expect(b.contract!.coverage, ['Labour', 'Filters: every 250 hours']);

      expect(d.technicianSignature?.signedAt, isNotNull);
      expect(d.actions.missingToComplete, {'work_location': 'Enter where the work was done.'});
    });

    test('the REAL capture (before the update) still parses: everything new is empty', () {
      final d = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!.toEntity();
      expect(d.subJobOptions, isEmpty);
      expect(d.subJobRequired, isFalse);
      expect(d.billing, isNull);
      expect(d.technicianSignature, isNull);
      expect(d.actions.missingToComplete, isEmpty);
    });

    test('billing: paid, null basis, and junk', () {
      expect(parseBilling({'basis': 'paid', 'label': 'Paid service', 'unit_on_amc': false})!.basis, BillingBasis.paid);
      expect(parseBilling({'basis': null, 'label': null, 'unit_on_amc': false, 'contract': null}), isNull);
      expect(parseBilling('amc'), isNull);
      expect(parseBilling(null), isNull);
    });

    test('missing_to_complete: object, list of messages, list of keys, junk', () {
      expect(parseMissingToComplete({'sub_job_id': 'Choose the sub job.'}), {'sub_job_id': 'Choose the sub job.'});
      expect(
        parseMissingToComplete({
          'sub_job_id': ['Choose the sub job.'],
        }),
        {'sub_job_id': 'Choose the sub job.'},
      );
      expect(parseMissingToComplete(['work_location']), {'work_location': 'work_location'});
      expect(parseMissingToComplete(<String, dynamic>{}), isEmpty);
      expect(parseMissingToComplete(42), isEmpty);
    });

    test('sub job id 0 or empty means none', () {
      for (final none in [0, '0', '', null]) {
        final body = nov2026Body();
        ((body['data'] as Map<String, dynamic>)['report'] as Map<String, dynamic>)['sub_job_id'] = none;
        expect(JobDetailDto.fromBody(body)!.toEntity().report.subJobId, isNull, reason: '$none');
      }
    });
  });

  group('statuses (dispatch onwards)', () {
    test('API values', () {
      expect(JobStatus.fromApi('dispatched'), JobStatus.dispatched);
      expect(JobStatus.fromApi('invoiced'), JobStatus.invoiced);
      expect(JobStatus.fromApi('Paid'), JobStatus.paid);
    });

    test('completed, invoiced and paid are done and read-only; Today skips them', () {
      for (final s in [JobStatus.completed, JobStatus.invoiced, JobStatus.paid]) {
        expect((s.isDone, s.isReadOnly, s.isActive), (true, true, false), reason: s.name);
      }
      expect(JobStatus.dispatched.isReadOnly, isFalse);
      final plan = TodayPlan.from(const [
        Job(id: '1', status: JobStatus.invoiced),
        Job(id: '2', status: JobStatus.paid),
        Job(id: '3', status: JobStatus.dispatched),
      ]);
      expect(plan.hero?.id, '3');
      expect(plan.upcoming, isEmpty);
    });
  });
}
