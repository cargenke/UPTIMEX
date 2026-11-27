import 'package:flutter/foundation.dart';
import 'package:uptimex/core/utils/json_read.dart';
import 'package:uptimex/features/customer/domain/customer_account.dart';

// Customer API models (`/api/customer/v1`). Shapes read from the backend code
// (crm-upgrade: PortalPresenter, CustomerData, RequestController, EquipmentController),
// November 2026; not yet captured from hive-test. Parsing is defensive: a missing or
// odd value never crashes, it reads as empty.
//
// Dates come preformatted for display ("5 Mar 2026", "5 Mar 2026, 14:07"), so they are
// kept as text, except `amc.until` and `preferred_date`, which are YYYY-MM-DD.

List<String> _strings(Object? v) => v is List ? v.map(asString).nonNulls.toList() : const [];
bool _b(Object? v) => asBool(v) ?? false;

/// One page of a paginated list (`meta` on /equipment and /requests).
@immutable
class PageMeta {
  const PageMeta({this.currentPage = 1, this.lastPage = 1, this.total = 0});

  factory PageMeta.fromJson(Object? raw) {
    final m = asMap(raw);
    return PageMeta(
      currentPage: asInt(m?['current_page']) ?? 1,
      lastPage: asInt(m?['last_page']) ?? 1,
      total: asInt(m?['total']) ?? 0,
    );
  }

  final int currentPage;
  final int lastPage;
  final int total;

  bool get hasMore => currentPage < lastPage;
}

/// What the customer can raise (`request_types[]`).
@immutable
class RequestTypeCard {
  const RequestTypeCard({
    required this.key,
    required this.label,
    this.hint,
    this.opensAmcPackages = false,
    this.searchesUnits = false,
    this.asksBilling = false,
  });

  static RequestTypeCard? fromJson(Object? raw) {
    final m = asMap(raw);
    final key = asString(m?['key']);
    if (m == null || key == null) return null;
    return RequestTypeCard(
      key: key,
      label: asString(m['label']) ?? key,
      hint: asString(m['hint']),
      opensAmcPackages: _b(m['opens_amc_packages']),
      searchesUnits: _b(m['searches_units']),
      asksBilling: _b(m['asks_billing']),
    );
  }

  /// `spare_parts`, `service`, `repair`, `breakdown`, `units` or `amc`.
  final String key;
  final String label;
  final String? hint;
  final bool opensAmcPackages;
  final bool searchesUnits;

  /// The unit is on an AMC: the form must ask "Use my AMC" or "Paid service".
  final bool asksBilling;

  /// Raised with the plain request form in this version (units and AMC come later).
  bool get usesSimpleForm => !opensAmcPackages && !searchesUnits && key != 'units' && key != 'amc';

  bool get isRepair => key == 'repair';
}

/// "Order parts" / "Order units" on Home (`me.quick_links[]`).
@immutable
class QuickLink {
  const QuickLink({required this.type, required this.label});

  final String type;
  final String label;
}

/// GET /me.
@immutable
class CustomerMe {
  const CustomerMe({
    required this.account,
    this.productLines = const [],
    this.hasEquipment = false,
    this.partsByProductLine = false,
    this.orderLines = const [],
    this.quickLinks = const [],
    this.requestTypes = const [],
  });

  static CustomerMe? fromJson(Object? raw) {
    final m = asMap(raw);
    final account = CustomerAccount.fromJson(m?['account']);
    if (m == null || account == null) return null;
    return CustomerMe(
      account: account,
      productLines: _strings(m['product_lines']),
      hasEquipment: _b(m['has_equipment']),
      partsByProductLine: _b(m['parts_by_product_line']),
      orderLines: _strings(m['order_lines']),
      quickLinks: [
        for (final q in asMapList(m['quick_links']))
          if (asString(q['type']) case final t?) QuickLink(type: t, label: asString(q['label']) ?? t),
      ],
      requestTypes: asMapList(m['request_types']).map(RequestTypeCard.fromJson).nonNulls.toList(),
    );
  }

  final CustomerAccount account;
  final List<String> productLines;
  final bool hasEquipment;

  /// No equipment: the only request is spare parts by product line.
  final bool partsByProductLine;

  /// Lines the customer can order parts or units for.
  final List<String> orderLines;
  final List<QuickLink> quickLinks;
  final List<RequestTypeCard> requestTypes;

  bool get canOrderParts => quickLinks.any((q) => q.type == 'spare_parts') || partsByProductLine;
}

/// Units per product line (`fleet[]`).
@immutable
class FleetRow {
  const FleetRow({required this.key, required this.name, this.badge, this.hint, this.image, this.count = 0});

  static FleetRow? fromJson(Object? raw) {
    final m = asMap(raw);
    final key = asString(m?['key']);
    if (m == null || key == null) return null;
    return FleetRow(
      key: key,
      name: asString(m['name']) ?? key,
      badge: asString(m['badge']),
      hint: asString(m['hint']),
      image: asString(m['image']),
      count: asInt(m['count']) ?? 0,
    );
  }

  /// Raw line, or `_unassigned`. Used as the `line` filter.
  final String key;
  final String name;

  /// Two letters, shown when there's no picture.
  final String? badge;

  /// e.g. "Excavators & wheel loaders".
  final String? hint;

  /// The product line's picture (absolute URL on the portal's host), if it has one.
  final String? image;
  final int count;
}

/// The customer-facing state colour of a request.
enum RequestTone {
  waiting,
  booked,
  active,
  held,
  done,
  stopped,
  unknown;

  static RequestTone parse(Object? raw) => switch (asString(raw)) {
    'waiting' => waiting,
    'booked' => booked,
    'active' => active,
    'held' => held,
    'done' => done,
    'stopped' => stopped,
    _ => unknown,
  };
}

/// A request in a list (overview, history, /requests).
@immutable
class RequestSummary {
  const RequestSummary({
    required this.id,
    this.number,
    this.type,
    this.unit,
    this.status,
    this.tone = RequestTone.unknown,
    this.isParts = false,
    this.isBreakdown = false,
    this.isAmc = false,
    this.raisedOn,
    this.raisedBy,
    this.technician,
    this.visit,
    this.billing,
  });

  static RequestSummary? fromJson(Object? raw) {
    final m = asMap(raw);
    final id = asId(m?['id']);
    if (m == null || id.isEmpty) return null;
    return RequestSummary(
      id: id,
      number: asString(m['number']),
      type: asString(m['type']),
      unit: asString(m['unit']),
      status: asString(m['status']),
      tone: RequestTone.parse(m['tone']),
      isParts: _b(m['is_parts']),
      isBreakdown: _b(m['is_breakdown']),
      isAmc: _b(m['is_amc']),
      raisedOn: asString(m['raised_on']),
      raisedBy: asString(m['raised_by']),
      technician: asString(m['technician']),
      visit: asString(m['visit']),
      billing: switch (asString(m['billing'])) {
        final b? when b == 'amc' || b == 'paid' => b,
        _ => null,
      },
    );
  }

  final String id;
  final String? number;

  /// `amc` (covered by the unit's AMC), `paid`, or null (not asked).
  final String? billing;

  /// Label, e.g. "Spare parts".
  final String? type;

  /// "Name (SERIAL)".
  final String? unit;

  /// Customer wording, e.g. "Visit booked".
  final String? status;
  final RequestTone tone;
  final bool isParts;

  /// Breakdown, or urgent.
  final bool isBreakdown;
  final bool isAmc;

  /// Display date, e.g. "5 Mar 2026".
  final String? raisedOn;
  final String? raisedBy;
  final String? technician;
  final String? visit;
}

/// "Rate your last service" (`overview.feedback_due`).
@immutable
class FeedbackDue {
  const FeedbackDue({required this.requestId, this.number, this.type, this.unit});

  final String requestId;
  final String? number;
  final String? type;
  final String? unit;
}

/// GET /overview.
@immutable
class CustomerOverview {
  const CustomerOverview({
    this.units = 0,
    this.openRequests = 0,
    this.openBreakdowns = 0,
    this.completed90Days = 0,
    this.fleet = const [],
    this.recent = const [],
    this.feedbackDue,
  });

  factory CustomerOverview.fromJson(Object? raw) {
    final m = asMap(raw);
    final s = asMap(m?['summary']);
    final f = asMap(m?['feedback_due']);
    final fid = asId(f?['request_id']);
    return CustomerOverview(
      units: asInt(s?['units']) ?? 0,
      openRequests: asInt(s?['open_requests']) ?? 0,
      openBreakdowns: asInt(s?['open_breakdowns']) ?? 0,
      completed90Days: asInt(s?['completed_90_days']) ?? 0,
      fleet: asMapList(m?['fleet']).map(FleetRow.fromJson).nonNulls.toList(),
      recent: asMapList(m?['open_requests']).map(RequestSummary.fromJson).nonNulls.toList(),
      feedbackDue: f == null || fid.isEmpty
          ? null
          : FeedbackDue(
              requestId: fid,
              number: asString(f['number']),
              type: asString(f['type']),
              unit: asString(f['unit']),
            ),
    );
  }

  final int units;
  final int openRequests;
  final int openBreakdowns;
  final int completed90Days;
  final List<FleetRow> fleet;

  /// Up to 6 open requests, urgent first.
  final List<RequestSummary> recent;
  final FeedbackDue? feedbackDue;
}

/// A unit of equipment (`/equipment` items and `/equipment/{id}.unit`).
@immutable
class EquipmentUnit {
  const EquipmentUnit({
    required this.id,
    required this.name,
    this.line,
    this.lineKey,
    this.manufacturer,
    this.model,
    this.serialNumber,
    this.site,
    this.installedOn,
    this.openRequests = 0,
    this.amcLabel,
    this.amcUntil,
    this.onAmc = false,
  });

  static EquipmentUnit? fromJson(Object? raw) {
    final m = asMap(raw);
    final id = asId(m?['id']);
    if (m == null || id.isEmpty) return null;
    final amc = asMap(m['amc']);
    return EquipmentUnit(
      id: id,
      name: asString(m['name']) ?? '',
      line: asString(m['line']),
      lineKey: asString(m['line_key']),
      manufacturer: asString(m['manufacturer']),
      model: asString(m['model']),
      serialNumber: asString(m['serial_number']),
      site: asString(m['site']),
      installedOn: asString(m['installed_on']),
      openRequests: asInt(m['open_requests']) ?? 0,
      onAmc: amc != null,
      amcLabel: asString(amc?['label']),
      amcUntil: asDateTime(amc?['until']),
    );
  }

  final String id;
  final String name;

  /// Display line, e.g. "DEVELON".
  final String? line;
  final String? lineKey;
  final String? manufacturer;
  final String? model;
  final String? serialNumber;
  final String? site;
  final String? installedOn;
  final int openRequests;

  /// Under an active AMC.
  final bool onAmc;
  final String? amcLabel;
  final DateTime? amcUntil;
}

@immutable
class EquipmentPage {
  const EquipmentPage({this.units = const [], this.meta = const PageMeta(), this.fleet = const []});

  factory EquipmentPage.fromJson(Object? raw) {
    final m = asMap(raw);
    return EquipmentPage(
      units: asMapList(m?['data']).map(EquipmentUnit.fromJson).nonNulls.toList(),
      meta: PageMeta.fromJson(m?['meta']),
      fleet: asMapList(m?['fleet']).map(FleetRow.fromJson).nonNulls.toList(),
    );
  }

  final List<EquipmentUnit> units;
  final PageMeta meta;
  final List<FleetRow> fleet;
}

/// GET /equipment/{id}.
@immutable
class EquipmentDetail {
  const EquipmentDetail({
    required this.unit,
    this.requestTypes = const [],
    this.history = const [],
    this.unitLines = const [],
    this.unitsDefaultCode,
    this.unitsDefaultName,
    this.unitsAvailable = false,
  });

  static EquipmentDetail? fromJson(Object? raw) {
    final m = asMap(raw);
    final unit = EquipmentUnit.fromJson(m?['unit']);
    if (m == null || unit == null) return null;
    return EquipmentDetail(
      unit: unit,
      requestTypes: asMapList(m['request_types']).map(RequestTypeCard.fromJson).nonNulls.toList(),
      history: asMapList(m['history']).map(RequestSummary.fromJson).nonNulls.toList(),
      unitLines: _strings(m['unit_lines']),
      unitsAvailable: asMap(m['units_default']) != null,
      unitsDefaultCode: asString(asMap(m['units_default'])?['code']),
      unitsDefaultName: asString(asMap(m['units_default'])?['name']),
    );
  }

  final EquipmentUnit unit;

  /// `units_default`: "another one like this unit". With a [unitsDefaultCode] it is
  /// sent as `units[]={code, qty, default: 1}`; without, as `same_unit=1`.
  final bool unitsAvailable;
  final String? unitsDefaultCode;
  final String? unitsDefaultName;
  final List<RequestTypeCard> requestTypes;
  final List<RequestSummary> history;
  final List<String> unitLines;
}

@immutable
class RequestsPage {
  const RequestsPage({this.items = const [], this.meta = const PageMeta(), this.openCount = 0});

  factory RequestsPage.fromJson(Object? raw) {
    final m = asMap(raw);
    return RequestsPage(
      items: asMapList(m?['data']).map(RequestSummary.fromJson).nonNulls.toList(),
      meta: PageMeta.fromJson(m?['meta']),
      openCount: asInt(m?['open_count']) ?? 0,
    );
  }

  final List<RequestSummary> items;
  final PageMeta meta;

  /// For the Requests tab badge.
  final int openCount;
}

/// A step on a request's progress (visit milestones, parts or AMC steps).
@immutable
class ProgressStep {
  const ProgressStep({required this.label, this.done = false, this.at, this.optional = false, this.skipped = false});

  static ProgressStep? fromJson(Object? raw) {
    final m = asMap(raw);
    final label = asString(m?['label']);
    if (m == null || label == null) return null;
    return ProgressStep(
      label: label,
      done: _b(m['done']),
      at: asString(m['at']),
      optional: _b(m['optional']),
      skipped: _b(m['skipped']),
    );
  }

  final String label;
  final bool done;

  /// Display date-time, e.g. "5 Mar 2026, 14:07".
  final String? at;
  final bool optional;

  /// "Not needed".
  final bool skipped;
}

/// A file in the conversation. [url] needs the bearer token.
@immutable
class ThreadFile {
  const ThreadFile({required this.id, required this.name, this.size, this.ext, this.viewable = false, this.url});

  static ThreadFile? fromJson(Object? raw) {
    final m = asMap(raw);
    final id = asId(m?['id']);
    if (m == null || id.isEmpty) return null;
    return ThreadFile(
      id: id,
      name: asString(m['name']) ?? 'file',
      size: asString(m['size']),
      ext: asString(m['ext']),
      viewable: _b(m['viewable']),
      url: asString(m['url']),
    );
  }

  final String id;
  final String name;

  /// e.g. "12 KB".
  final String? size;

  /// e.g. "PDF".
  final String? ext;
  final bool viewable;
  final String? url;
}

/// One conversation message.
@immutable
class ThreadMessage {
  const ThreadMessage({this.mine = false, this.who, this.body = '', this.stage, this.at, this.files = const []});

  factory ThreadMessage.fromJson(Map<String, dynamic> m) => ThreadMessage(
    mine: _b(m['mine']),
    who: asString(m['who']),
    body: asString(m['body']) ?? '',
    stage: asString(m['stage']),
    at: asString(m['at']),
    files: asMapList(m['files']).map(ThreadFile.fromJson).nonNulls.toList(),
  );

  /// Sent by this customer (or a colleague on the same account).
  final bool mine;
  final String? who;
  final String body;
  final String? stage;
  final String? at;
  final List<ThreadFile> files;
}

/// What the customer can do now (`actions`).
@immutable
class RequestActions {
  const RequestActions({
    this.canReply = false,
    this.canConfirmOrder = false,
    this.canAcceptProposal = false,
    this.feedbackDue = false,
    this.feedbackGiven = false,
  });

  factory RequestActions.fromJson(Object? raw) {
    final m = asMap(raw);
    return RequestActions(
      canReply: _b(m?['can_reply']),
      canConfirmOrder: _b(m?['can_confirm_order']),
      canAcceptProposal: _b(m?['can_accept_proposal']),
      feedbackDue: _b(m?['feedback_due']),
      feedbackGiven: _b(m?['feedback_given']),
    );
  }

  final bool canReply;
  final bool canConfirmOrder;
  final bool canAcceptProposal;
  final bool feedbackDue;
  final bool feedbackGiven;
}

/// Upload limits for attachments (`files_allowed`).
@immutable
class FilesAllowed {
  const FilesAllowed({this.extensions = _defaultExtensions, this.maxFiles = 5, this.maxKb = 10240});

  factory FilesAllowed.fromJson(Object? raw) {
    final m = asMap(raw);
    if (m == null) return const FilesAllowed();
    final ext = _strings(m['extensions']).map((e) => e.toLowerCase()).toList();
    return FilesAllowed(
      extensions: ext.isEmpty ? _defaultExtensions : ext,
      maxFiles: asInt(m['max_files']) ?? 5,
      maxKb: asInt(m['max_kb']) ?? 10240,
    );
  }

  static const _defaultExtensions = ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'doc', 'docx', 'xls', 'xlsx', 'csv', 'txt'];

  final List<String> extensions;
  final int maxFiles;
  final int maxKb;
}

/// GET /requests/{id}.
@immutable
class RequestDetail {
  const RequestDetail({
    required this.summary,
    this.description,
    this.site,
    this.preferredDate,
    this.visitTime,
    this.billingText,
    this.isStopped = false,
    this.isUnits = false,
    this.team,
    this.milestones = const [],
    this.partsStageLabel,
    this.partsSteps = const [],
    this.amcStageLabel,
    this.amcSteps = const [],
    this.amcStage,
    this.amcStopped = false,
    this.amcSalesperson,
    this.amcContract,
    this.amcPackage,
    this.unitId,
    this.arrivedAt,
    this.completedAt,
    this.customerComments,
    this.partsCancelled = false,
    this.partsBackOrder = false,
    this.thread = const [],
    this.actions = const RequestActions(),
    this.filesAllowed = const FilesAllowed(),
  });

  static RequestDetail? fromJson(Object? raw) {
    final m = asMap(raw);
    final summary = RequestSummary.fromJson(m);
    if (m == null || summary == null) return null;
    final parts = asMap(m['parts']);
    final amc = asMap(m['amc']);
    List<ProgressStep> steps(Object? v) => asMapList(v).map(ProgressStep.fromJson).nonNulls.toList();
    return RequestDetail(
      summary: summary,
      description: asString(m['description']),
      site: asString(m['site']),
      preferredDate: asString(m['preferred_date']),
      visitTime: asString(m['visit_time']),
      billingText: asString(m['billing_text']),
      isStopped: _b(m['is_stopped']),
      isUnits: _b(m['is_units']),
      team: asString(m['team']),
      milestones: steps(m['milestones']),
      partsStageLabel: asString(parts?['stage_label']),
      partsSteps: steps(parts?['steps']),
      amcStageLabel: asString(amc?['stopped_label']),
      amcSteps: steps(amc?['steps']),
      amcStage: asString(amc?['stage']),
      amcStopped: _b(amc?['stopped']),
      amcSalesperson: asString(amc?['salesperson']),
      amcContract: AmcContractSummary.fromJson(amc?['contract']),
      amcPackage: AmcPackage.fromJson(m['amc_package']),
      unitId: asString(m['unit_id']),
      arrivedAt: asString(m['arrived_at']),
      completedAt: asString(m['completed_at']),
      customerComments: asString(m['customer_comments']),
      partsCancelled: _b(parts?['cancelled']),
      partsBackOrder: _b(parts?['back_order']),
      thread: asMapList(m['thread']).map(ThreadMessage.fromJson).toList(),
      actions: RequestActions.fromJson(m['actions']),
      filesAllowed: FilesAllowed.fromJson(m['files_allowed']),
    );
  }

  final RequestSummary summary;

  /// The problem text (may include system text such as "Raised in the customer app").
  final String? description;
  final String? site;
  final String? preferredDate;
  final String? visitTime;

  /// "Covered by AMC (…)" or "Paid service".
  final String? billingText;
  final bool isStopped;
  final bool isUnits;

  /// "parts team", "sales team" or "service team".
  final String? team;

  /// Visit requests: 7 steps. Empty for parts and AMC requests.
  final List<ProgressStep> milestones;
  final String? partsStageLabel;
  final List<ProgressStep> partsSteps;

  /// The current AMC stage's label. Only meaningful when [amcStopped] ("Not taken up").
  final String? amcStageLabel;
  final List<ProgressStep> amcSteps;

  /// `received`, `follow_up`, `proposal`, `accepted`, `signed`, `declined`, `cancelled`.
  final String? amcStage;
  final bool amcStopped;
  final String? amcSalesperson;

  /// The signed contract (only once signed).
  final AmcContractSummary? amcContract;

  /// The package the AMC request was raised from, if any.
  final AmcPackage? amcPackage;
  final String? unitId;

  /// Display date-times ("12 Nov 2026, 10:05"). For parts, [completedAt] is when they were supplied.
  final String? arrivedAt;
  final String? completedAt;

  /// What the customer wrote when signing the technician's report.
  final String? customerComments;

  /// Parts or units request cancelled: the steps are hidden.
  final bool partsCancelled;
  final bool partsBackOrder;
  final List<ThreadMessage> thread;
  final RequestActions actions;
  final FilesAllowed filesAllowed;

  /// The steps to show: visit milestones, else parts, else AMC.
  List<ProgressStep> get steps => milestones.isNotEmpty ? milestones : (partsSteps.isNotEmpty ? partsSteps : amcSteps);
}

/// A part from GET /requests/parts-search.
@immutable
class PartHit {
  const PartHit({required this.code, required this.name});

  final String code;
  final String name;
}

/// An AMC package offered for a unit. Visits, duration and price are display text
/// ("2 visits a year (every 6 months)", "1 year", "KES 12,000 a year" or "Price on quotation").
@immutable
class AmcPackage {
  const AmcPackage({
    required this.id,
    required this.name,
    this.description,
    this.inclusions = const [],
    this.visits,
    this.duration,
    this.price,
  });

  static AmcPackage? fromJson(Object? raw) {
    final m = asMap(raw);
    final id = asId(m?['id']);
    if (m == null || id.isEmpty) return null;
    return AmcPackage(
      id: id,
      name: asString(m['name']) ?? id,
      description: asString(m['description']),
      inclusions: _strings(m['inclusions']),
      visits: asString(m['visits']),
      duration: asString(m['duration']),
      price: asString(m['price']),
    );
  }

  final String id;
  final String name;
  final String? description;
  final List<String> inclusions;
  final String? visits;
  final String? duration;
  final String? price;
}

/// A signed AMC contract on a request (`amc.contract`).
@immutable
class AmcContractSummary {
  const AmcContractSummary({this.number, this.name, this.from, this.to, this.coverage = const []});

  static AmcContractSummary? fromJson(Object? raw) {
    final m = asMap(raw);
    if (m == null) return null;
    return AmcContractSummary(
      number: asString(m['number']),
      name: asString(m['name']),
      from: asString(m['from']),
      to: asString(m['to']),
      coverage: _strings(m['coverage']),
    );
  }

  final String? number;
  final String? name;

  /// Display dates, e.g. "11 Nov 2026".
  final String? from;
  final String? to;
  final List<String> coverage;
}

/// GET /equipment/{id}/amc: the packages, or (unit already on an AMC) the question
/// "change your current AMC?" first.
@immutable
class AmcOptions {
  const AmcOptions({
    this.unitName,
    this.currentLabel,
    this.currentEnd,
    this.askChange = false,
    this.changing = false,
    this.packages = const [],
    this.customAllowed = true,
  });

  factory AmcOptions.fromJson(Object? raw) {
    final m = asMap(raw);
    final cur = asMap(m?['current_amc']);
    return AmcOptions(
      unitName: asString(asMap(m?['unit'])?['name']),
      currentLabel: asString(cur?['label']),
      currentEnd: asDateTime(cur?['end_date']),
      askChange: _b(m?['ask_change']),
      changing: _b(m?['changing']),
      packages: asMapList(m?['packages']).map(AmcPackage.fromJson).nonNulls.toList(),
      customAllowed: asBool(m?['custom_allowed']) ?? true,
    );
  }

  final String? unitName;
  final String? currentLabel;
  final DateTime? currentEnd;

  /// The unit already has an AMC: ask before listing packages.
  final bool askChange;

  /// Listing packages to replace the current AMC (send `amc_change=1`).
  final bool changing;
  final List<AmcPackage> packages;
  final bool customAllowed;
}

/// A choice in a feedback list.
@immutable
class Choice {
  const Choice({required this.value, required this.label});

  final String value;
  final String label;
}

/// GET /requests/feedback-options.
@immutable
class FeedbackOptions {
  const FeedbackOptions({this.branches = const [], this.classifications = const [], this.defaultPhone = ''});

  factory FeedbackOptions.fromJson(Object? raw) {
    final m = asMap(raw);
    List<Choice> choices(Object? v) => [
      for (final c in asMapList(v))
        if (asString(c['value']) case final value?) Choice(value: value, label: asString(c['label']) ?? value),
    ];
    return FeedbackOptions(
      branches: choices(m?['branches']),
      classifications: choices(m?['classifications']),
      defaultPhone: asString(m?['default_phone']) ?? '',
    );
  }

  final List<Choice> branches;
  final List<Choice> classifications;
  final String defaultPhone;
}

/// Where this login is signed in (GET /me/devices).
@immutable
class CustomerDevice {
  const CustomerDevice({
    required this.id,
    required this.name,
    this.lastUsedAt,
    this.expiresAt,
    this.thisDevice = false,
  });

  static CustomerDevice? fromJson(Object? raw) {
    final m = asMap(raw);
    final id = asId(m?['id']);
    if (m == null || id.isEmpty) return null;
    return CustomerDevice(
      id: id,
      name: asString(m['device_name']) ?? '',
      lastUsedAt: asDateTime(m['last_used_at']),
      expiresAt: asDateTime(m['expires_at']),
      thisDevice: _b(m['this_device']),
    );
  }

  final String id;
  final String name;
  final DateTime? lastUsedAt;
  final DateTime? expiresAt;
  final bool thisDevice;
}

/// The reply to POST /requests: the new request, or (created: false) the one
/// already open for that unit and type.
@immutable
class RaiseResult {
  const RaiseResult({required this.created, required this.request, this.message});

  final bool created;
  final RequestDetail request;

  /// The server's sentence, e.g. "Request FSJ-… sent. You'll see each update here …".
  final String? message;
}
