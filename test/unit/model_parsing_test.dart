import 'package:flutter_test/flutter_test.dart';
import 'package:uptimex/data/dto/catalogue_dto.dart';
import 'package:uptimex/data/dto/job_detail_dto.dart';
import 'package:uptimex/data/dto/job_dto.dart';
import 'package:uptimex/data/dto/login_response_dto.dart';
import 'package:uptimex/data/dto/user_dto.dart';
import 'package:uptimex/domain/entities/job_priority.dart';
import 'package:uptimex/domain/entities/job_status.dart';

import '../helpers/helpers.dart';

// All `real/` fixtures were captured from hive-test on 2026-11-12, with personal data redacted.

void main() {
  group('JobStatus.fromApi', () {
    test('maps the real server values', () {
      expect(JobStatus.fromApi('scheduled'), JobStatus.dispatched);
      expect(JobStatus.fromApi('dispatched'), JobStatus.dispatched);
      expect(JobStatus.fromApi('in_progress'), JobStatus.inProgress);
      expect(JobStatus.fromApi('paused'), JobStatus.paused);
      expect(JobStatus.fromApi('completed'), JobStatus.completed);
      expect(JobStatus.fromApi('cancelled'), JobStatus.cancelled);
    });

    test('falls back to unknown and never throws', () {
      expect(JobStatus.fromApi('new'), JobStatus.unknown); // not yet assigned
      expect(JobStatus.fromApi(null), JobStatus.unknown);
      expect(JobStatus.fromApi(3), JobStatus.unknown);
    });

    test('read-only states', () {
      expect(JobStatus.completed.isReadOnly, isTrue);
      expect(JobStatus.cancelled.isReadOnly, isTrue);
      expect(JobStatus.paused.isReadOnly, isFalse);
    });
  });

  test('JobPriority: real values medium/high/urgent; junk -> normal', () {
    expect(JobPriority.fromApi('medium'), JobPriority.normal);
    expect(JobPriority.fromApi('high'), JobPriority.high);
    expect(JobPriority.fromApi('urgent'), JobPriority.urgent);
    expect(JobPriority.fromApi('??'), JobPriority.normal);
  });

  group('auth', () {
    test('REAL login: token, expiry and embedded technician', () {
      final dto = LoginResponseDto.fromBody(loadFixture('real/login_success.json'));
      expect(dto.token, isNotEmpty);
      expect(dto.tokenType, 'Bearer');
      expect(dto.expiresAt, isNotNull); // about 30 days after sign-in
      final user = dto.technician!.toEntity();
      expect(user.id, '270');
      expect(user.technicianId, '1');
      expect(user.employeeCode, '123');
      expect(user.workdayStart, '08:00');
      expect(user.workdayEnd, '17:30');
      expect(user.phone, isNull); // "" becomes null
    });

    test('REAL /me (data wrapper)', () {
      final user = userDtoFromBody(loadFixture('real/me.json'))!.toEntity();
      expect(user.id, '270');
      expect(user.technicianId, '1');
      expect(user.serviceArea, isNull);
    });

    test('missing token yields null, not a crash', () {
      expect(LoginResponseDto.fromBody({'message': 'ok'}).token, isNull);
      expect(LoginResponseDto.fromBody(null).token, isNull);
      expect(LoginResponseDto.fromBody('garbage').token, isNull);
    });
  });

  test('REAL /summary', () {
    final s = SummaryDto.fromBody(loadFixture('real/summary.json')).toEntity();
    expect(s.toDo, 0);
    expect(s.inProgress, 2);
    expect(s.paused, 1);
    expect(s.today, 0);
    expect(s.completedThisMonth, 2);
    expect(SummaryDto.fromBody(null).toEntity().toDo, 0);
  });

  group('jobs list', () {
    test('REAL active list with pagination meta', () {
      final page = JobDto.pageFromBody(loadFixture('real/jobs_active.json'));
      expect(page.items.map((j) => j.id), ['7', '9', '12']);
      expect(page.total, 3);
      expect(page.hasMore, isFalse);

      final j = page.items.first;
      expect(j.number, 'FSJ-202611-0002');
      expect(j.status, JobStatus.inProgress);
      expect(j.statusLabel, 'In Progress');
      expect(j.type, 'Service');
      expect(j.siteName, 'Nairobi, Nairobi');
      expect(j.equipment, 'INGERSOLLRAND');
      expect(j.scheduledAt, DateTime(2026, 11, 3, 18, 20));

      expect(page.items[1].scheduledTime, isNull); // date only
      expect(page.items[1].scheduledAt, DateTime(2026, 11, 9));
      expect(page.items[2].status, JobStatus.paused);
      expect(page.items[2].priority, JobPriority.urgent);
    });

    test('REAL history and empty page 2', () {
      final h = JobDto.pageFromBody(loadFixture('real/jobs_history.json'));
      expect(h.items.every((j) => j.status == JobStatus.completed), isTrue);
      final p2 = JobDto.pageFromBody(loadFixture('real/jobs_history_page2.json'));
      expect(p2.items, isEmpty);
      expect(p2.currentPage, 2);
      expect(p2.lastPage, 1);
    });

    test('defensive: bad entries skipped, bad values become null', () {
      final page = JobDto.pageFromBody({
        'data': [
          {'id': 1, 'status': 'paused', 'scheduled_date': 'not a date', 'priority': null},
          {'status': 'scheduled'}, // no id
          'not an object',
        ],
      });
      expect(page.items.single.status, JobStatus.paused);
      expect(page.items.single.scheduledAt, isNull);
      expect(JobDto.pageFromBody(null).items, isEmpty);
      expect(JobDto.pageFromBody({'data': 'nope'}).items, isEmpty);
    });
  });

  test('REAL job detail', () {
    final d = JobDetailDto.fromBody(loadFixture('real/job_detail.json'))!;
    expect(d.job.id, '7');
    expect(d.job.status, JobStatus.inProgress);
    expect(d.startedAt, isNotNull);
    expect(d.pausedAt, isNull);
    expect(d.jobType?.requiresSignature, isTrue);
    expect(d.siteDetails?.town, 'Nairobi');
    expect(d.siteDetails?.latitude, isNull);
    expect(d.equipmentDetails?.productLine, 'Ingersoll Rand');
    expect(d.report?.workMinutes, isNull);
    expect(d.partsProductLine, 'Ingersoll Rand');
    expect(d.timeline.map((t) => t.status), ['new', 'scheduled', 'dispatched', 'in_progress']);
    expect(d.actions.canPause, isTrue);
    expect(d.actions.canStart, isFalse);
    expect(d.actions.canComplete, isTrue);
    expect(d.actions.signatureRequired, isTrue);
  });

  test('job detail tolerates missing nested objects', () {
    final d = JobDetailDto.fromBody({
      'data': {'id': 5, 'status': 'scheduled', 'actions': 'junk', 'timeline': 'junk'},
    })!;
    expect(d.job.status, JobStatus.dispatched);
    expect(d.actions.canStart, isFalse);
    expect(d.timeline, isEmpty);
    expect(d.customerDetails, isNull);
  });

  test('REAL parts catalogue', () {
    final r = CatalogueResult.fromBody(loadFixture('real/parts_catalogue_q_filter.json'));
    expect(r.productLine, 'Ingersoll Rand');
    expect(r.items, hasLength(25));
    expect(r.items.first.code, 'DSPP54381314');
    expect(r.items.firstWhere((i) => i.id == '696').price, 16531);
    expect(r.items.firstWhere((i) => i.id == '4660').price, isNull);
  });
}
