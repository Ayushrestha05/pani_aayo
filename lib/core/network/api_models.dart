// Hand-written API models matching nepal_water_distribution/server/app.py.
// All fields tolerate the backend's nullable values.

String _s(Map<String, dynamic> j, String k) => (j[k] ?? '').toString();
String? _sn(Map<String, dynamic> j, String k) => j[k]?.toString();
int _i(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? 0;
}

int? _in(Map<String, dynamic> j, String k) => j[k] == null ? null : _i(j, k);
double? _dn(Map<String, dynamic> j, String k) {
  final v = j[k];
  if (v is num) return v.toDouble();
  return v == null ? null : double.tryParse('$v');
}

double _d(Map<String, dynamic> j, String k) => _dn(j, k) ?? 0;
List<String> _ls(Map<String, dynamic> j, String k) =>
    ((j[k] as List?) ?? const []).map((e) => e.toString()).toList();
List<int> _li(Map<String, dynamic> j, String k) => ((j[k] as List?) ?? const [])
    .map((e) => e is num ? e.toInt() : int.tryParse('$e') ?? 0)
    .toList();

class HealthStatus {
  const HealthStatus({
    required this.status,
    required this.db,
    this.schedules = 0,
    this.scheduleRows = 0,
    this.geocodedAreas = 0,
    this.totalAreas = 0,
  });
  final String status;
  final String db;
  final int schedules;
  final int scheduleRows;
  final int geocodedAreas;
  final int totalAreas;
  factory HealthStatus.fromJson(Map<String, dynamic> j) => HealthStatus(
    status: _s(j, 'status'),
    db: _s(j, 'db'),
    schedules: _i(j, 'schedules'),
    scheduleRows: _i(j, 'schedule_rows'),
    geocodedAreas: _i(j, 'geocoded_areas'),
    totalAreas: _i(j, 'total_areas'),
  );
  Map<String, dynamic> toJson() => {
    'status': status,
    'db': db,
    'schedules': schedules,
    'schedule_rows': scheduleRows,
    'geocoded_areas': geocodedAreas,
    'total_areas': totalAreas,
  };
}

class LatestSchedule {
  const LatestSchedule({
    required this.id,
    required this.title,
    this.bsYear,
    required this.bsMonth,
    this.bsMonthNum,
    required this.ext,
  });
  final int id;
  final String title;
  final int? bsYear;
  final String bsMonth;
  final int? bsMonthNum;
  final String ext;
  factory LatestSchedule.fromJson(Map<String, dynamic> j) => LatestSchedule(
    id: _i(j, 'id'),
    title: _s(j, 'title'),
    bsYear: _in(j, 'bs_year'),
    bsMonth: _s(j, 'bs_month'),
    bsMonthNum: _in(j, 'bs_month_num'),
    ext: _s(j, 'ext'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'bs_year': bsYear,
    'bs_month': bsMonth,
    'bs_month_num': bsMonthNum,
    'ext': ext,
  };
}

class BranchInfo {
  const BranchInfo({
    required this.branch,
    this.latestSchedule,
    required this.rowCount,
  });
  final String branch;
  final LatestSchedule? latestSchedule;
  final int rowCount;
  factory BranchInfo.fromJson(Map<String, dynamic> j) => BranchInfo(
    branch: _s(j, 'branch'),
    latestSchedule: j['latest_schedule'] == null
        ? null
        : LatestSchedule.fromJson(
            Map<String, dynamic>.from(j['latest_schedule'] as Map),
          ),
    rowCount: _i(j, 'row_count'),
  );
  Map<String, dynamic> toJson() => {
    'branch': branch,
    'latest_schedule': latestSchedule?.toJson(),
    'row_count': rowCount,
  };
}

class AreaInfo {
  const AreaInfo({
    required this.id,
    required this.branch,
    required this.nameNe,
    this.nameEn = '',
    this.lat,
    this.lng,
    this.geocodeSource = '',
  });
  final int id;
  final String branch;
  final String nameNe;
  final String nameEn;
  final double? lat;
  final double? lng;
  final String geocodeSource;
  factory AreaInfo.fromJson(Map<String, dynamic> j) => AreaInfo(
    id: _i(j, 'id'),
    branch: _s(j, 'branch'),
    nameNe: _s(j, 'name_ne'),
    nameEn: _s(j, 'name_en'),
    lat: _dn(j, 'lat'),
    lng: _dn(j, 'lng'),
    geocodeSource: _s(j, 'geocode_source'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'branch': branch,
    'name_ne': nameNe,
    'name_en': nameEn,
    'lat': lat,
    'lng': lng,
    'geocode_source': geocodeSource,
  };
}

class SupplyWindow {
  const SupplyWindow({
    required this.bsDate,
    required this.adDate,
    required this.weekday,
    required this.startAt,
    this.endAt,
    this.timeRaw = '',
  });
  final String bsDate;
  final String adDate;
  final String weekday;
  final String startAt;
  final String? endAt;
  final String timeRaw;
  factory SupplyWindow.fromJson(Map<String, dynamic> j) => SupplyWindow(
    bsDate: _s(j, 'bs_date'),
    adDate: _s(j, 'ad_date'),
    weekday: _s(j, 'weekday'),
    startAt: _s(j, 'start_at'),
    endAt: _sn(j, 'end_at'),
    timeRaw: _s(j, 'time_raw'),
  );
  Map<String, dynamic> toJson() => {
    'bs_date': bsDate,
    'ad_date': adDate,
    'weekday': weekday,
    'start_at': startAt,
    'end_at': endAt,
    'time_raw': timeRaw,
  };
}

class CrowdSummary {
  const CrowdSummary({this.waterFlowing = 0, this.dryTap = 0});
  final int waterFlowing;
  final int dryTap;
  factory CrowdSummary.fromJson(Map<String, dynamic> j) => CrowdSummary(
    waterFlowing: _i(j, 'water_flowing'),
    dryTap: _i(j, 'dry_tap'),
  );
  Map<String, dynamic> toJson() => {
    'water_flowing': waterFlowing,
    'dry_tap': dryTap,
  };
}

class ScheduleRow {
  const ScheduleRow({
    required this.rowId,
    required this.scheduleId,
    required this.branch,
    this.bsYear,
    required this.bsMonth,
    this.zone = '',
    required this.areas,
    this.daysRaw = '',
    this.days = const [],
    this.weekdays = const [],
    this.timeRaw = '',
    this.contactName = '',
    this.contactPhone = '',
    this.remarks = '',
    this.verificationStatus = 'draft',
    this.upcomingWindows = const [],
    required this.crowdReports6h,
  });
  final int rowId;
  final int scheduleId;
  final String branch;
  final int? bsYear;
  final String bsMonth;
  final String zone;
  final String areas;
  final String daysRaw;
  final List<int> days;
  final List<String> weekdays;
  final String timeRaw;
  final String contactName;
  final String contactPhone;
  final String remarks;
  final String verificationStatus;
  final List<SupplyWindow> upcomingWindows;
  final CrowdSummary crowdReports6h;

  SupplyWindow? get nextWindow =>
      upcomingWindows.isEmpty ? null : upcomingWindows.first;

  factory ScheduleRow.fromJson(Map<String, dynamic> j) => ScheduleRow(
    rowId: _i(j, 'row_id'),
    scheduleId: _i(j, 'schedule_id'),
    branch: _s(j, 'branch'),
    bsYear: _in(j, 'bs_year'),
    bsMonth: _s(j, 'bs_month'),
    zone: _s(j, 'zone'),
    areas: _s(j, 'areas'),
    daysRaw: _s(j, 'days_raw'),
    days: _li(j, 'days'),
    weekdays: _ls(j, 'weekdays'),
    timeRaw: _s(j, 'time_raw'),
    contactName: _s(j, 'contact_name'),
    contactPhone: _s(j, 'contact_phone'),
    remarks: _s(j, 'remarks'),
    verificationStatus: _s(j, 'verification_status').isEmpty
        ? 'draft'
        : _s(j, 'verification_status'),
    upcomingWindows: ((j['upcoming_windows'] as List?) ?? const [])
        .map((e) => SupplyWindow.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    crowdReports6h: j['crowd_reports_6h'] == null
        ? const CrowdSummary()
        : CrowdSummary.fromJson(
            Map<String, dynamic>.from(j['crowd_reports_6h'] as Map),
          ),
  );
  Map<String, dynamic> toJson() => {
    'row_id': rowId,
    'schedule_id': scheduleId,
    'branch': branch,
    'bs_year': bsYear,
    'bs_month': bsMonth,
    'zone': zone,
    'areas': areas,
    'days_raw': daysRaw,
    'days': days,
    'weekdays': weekdays,
    'time_raw': timeRaw,
    'contact_name': contactName,
    'contact_phone': contactPhone,
    'remarks': remarks,
    'verification_status': verificationStatus,
    'upcoming_windows': upcomingWindows.map((w) => w.toJson()).toList(),
    'crowd_reports_6h': crowdReports6h.toJson(),
  };
}

class MatchedArea {
  const MatchedArea({
    required this.id,
    required this.branch,
    required this.nameNe,
    this.nameEn = '',
    this.lat,
    this.lng,
    this.geocodeSource = '',
    this.geocodeConfidence = 0,
  });
  final int id;
  final String branch;
  final String nameNe;
  final String nameEn;
  final double? lat;
  final double? lng;
  final String geocodeSource;
  final double geocodeConfidence;
  factory MatchedArea.fromJson(Map<String, dynamic> j) => MatchedArea(
    id: _i(j, 'id'),
    branch: _s(j, 'branch'),
    nameNe: _s(j, 'name_ne'),
    nameEn: _s(j, 'name_en'),
    lat: _dn(j, 'lat'),
    lng: _dn(j, 'lng'),
    geocodeSource: _s(j, 'geocode_source'),
    geocodeConfidence: _d(j, 'geocode_confidence'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'branch': branch,
    'name_ne': nameNe,
    'name_en': nameEn,
    'lat': lat,
    'lng': lng,
    'geocode_source': geocodeSource,
    'geocode_confidence': geocodeConfidence,
  };
}

class NearbyZone {
  const NearbyZone({
    required this.branch,
    this.zone = '',
    required this.distanceM,
    required this.matchedArea,
    this.scheduleRow,
  });
  final String branch;
  final String zone;
  final double distanceM;
  final MatchedArea matchedArea;
  final ScheduleRow? scheduleRow;
  factory NearbyZone.fromJson(Map<String, dynamic> j) => NearbyZone(
    branch: _s(j, 'branch'),
    zone: _s(j, 'zone'),
    distanceM: _d(j, 'distance_m'),
    matchedArea: MatchedArea.fromJson(
      Map<String, dynamic>.from(j['matched_area'] as Map),
    ),
    scheduleRow: j['schedule_row'] == null
        ? null
        : ScheduleRow.fromJson(
            Map<String, dynamic>.from(j['schedule_row'] as Map),
          ),
  );
  Map<String, dynamic> toJson() => {
    'branch': branch,
    'zone': zone,
    'distance_m': distanceM,
    'matched_area': matchedArea.toJson(),
    'schedule_row': scheduleRow?.toJson(),
  };
}

class KuklNotice {
  const KuklNotice({
    required this.id,
    required this.url,
    required this.title,
    this.dateBs = '',
    this.category,
    this.isCitizenRelevant,
    this.affectedBranches = const [],
    this.affectedAreas = const [],
    this.summaryEn,
    this.summaryNe,
  });
  final int id;
  final String url;
  final String title;
  final String dateBs;
  final String? category;
  final int? isCitizenRelevant;
  final List<String> affectedBranches;
  final List<String> affectedAreas;
  final String? summaryEn;
  final String? summaryNe;
  factory KuklNotice.fromJson(Map<String, dynamic> j) => KuklNotice(
    id: _i(j, 'id'),
    url: _s(j, 'url'),
    title: _s(j, 'title'),
    dateBs: _s(j, 'date_bs'),
    category: _sn(j, 'category'),
    isCitizenRelevant: _in(j, 'is_citizen_relevant'),
    affectedBranches: _ls(j, 'affected_branches'),
    affectedAreas: _ls(j, 'affected_areas'),
    summaryEn: _sn(j, 'summary_en'),
    summaryNe: _sn(j, 'summary_ne'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'url': url,
    'title': title,
    'date_bs': dateBs,
    'category': category,
    'is_citizen_relevant': isCitizenRelevant,
    'affected_branches': affectedBranches,
    'affected_areas': affectedAreas,
    'summary_en': summaryEn,
    'summary_ne': summaryNe,
  };
}

class AlertSubscription {
  const AlertSubscription({
    required this.id,
    required this.channel,
    required this.target,
    required this.branch,
    this.areaQuery = '',
    this.leadMinutes = 60,
    this.notifyNotices = 1,
    this.active = 1,
    this.createdAt = '',
  });
  final int id;
  final String channel;
  final String target;
  final String branch;
  final String areaQuery;
  final int leadMinutes;
  final int notifyNotices;
  final int active;
  final String createdAt;
  factory AlertSubscription.fromJson(Map<String, dynamic> j) =>
      AlertSubscription(
        id: _i(j, 'id'),
        channel: _s(j, 'channel'),
        target: _s(j, 'target'),
        branch: _s(j, 'branch'),
        areaQuery: _s(j, 'area_query'),
        leadMinutes: _i(j, 'lead_minutes'),
        notifyNotices: _i(j, 'notify_notices'),
        active: _i(j, 'active'),
        createdAt: _s(j, 'created_at'),
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'channel': channel,
    'target': target,
    'branch': branch,
    'area_query': areaQuery,
    'lead_minutes': leadMinutes,
    'notify_notices': notifyNotices,
    'active': active,
    'created_at': createdAt,
  };
  Map<String, dynamic> toCreateJson() => {
    'channel': channel,
    'target': target,
    'branch': branch,
    'area_query': areaQuery,
    'lead_minutes': leadMinutes,
    'notify_notices': notifyNotices == 1,
  };
}

enum TapStatus {
  waterFlowing('water_flowing'),
  dryTap('dry_tap');

  const TapStatus(this.apiValue);
  final String apiValue;
  static TapStatus fromApi(String v) =>
      v == 'dry_tap' ? TapStatus.dryTap : TapStatus.waterFlowing;
}

class TapReport {
  const TapReport({
    required this.id,
    required this.branch,
    required this.area,
    this.zone = '',
    required this.status,
    this.note = '',
    this.reportedAt = '',
  });
  final int id;
  final String branch;
  final String area;
  final String zone;
  final TapStatus status;
  final String note;
  final String reportedAt;
  factory TapReport.fromJson(Map<String, dynamic> j) => TapReport(
    id: _i(j, 'id'),
    branch: _s(j, 'branch'),
    area: _s(j, 'area'),
    zone: _s(j, 'zone'),
    status: TapStatus.fromApi(_s(j, 'status')),
    note: _s(j, 'note'),
    reportedAt: _s(j, 'reported_at'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'branch': branch,
    'area': area,
    'zone': zone,
    'status': status.apiValue,
    'note': note,
    'reported_at': reportedAt,
  };
}

class HelplineContact {
  const HelplineContact({
    this.contactName = '',
    required this.contactPhone,
    this.branch = '',
    this.zones = const [],
    this.sampleAreas = const [],
  });
  final String contactName;
  final String contactPhone;
  final String branch;
  final List<String> zones;
  final List<String> sampleAreas;
  factory HelplineContact.fromJson(Map<String, dynamic> j) => HelplineContact(
    contactName: _s(j, 'contact_name'),
    contactPhone: _s(j, 'contact_phone'),
    branch: _s(j, 'branch'),
    zones: _ls(j, 'zones'),
    sampleAreas: _ls(j, 'sample_areas'),
  );
  Map<String, dynamic> toJson() => {
    'contact_name': contactName,
    'contact_phone': contactPhone,
    'branch': branch,
    'zones': zones,
    'sample_areas': sampleAreas,
  };
}

class HelplineNotice {
  const HelplineNotice({
    required this.id,
    this.title = '',
    this.dateBs = '',
    this.category,
    this.summaryEn,
    this.summaryNe,
    this.affectedBranches = const [],
    this.url = '',
  });
  final int id;
  final String title;
  final String dateBs;
  final String? category;
  final String? summaryEn;
  final String? summaryNe;
  final List<String> affectedBranches;
  final String url;
  factory HelplineNotice.fromJson(Map<String, dynamic> j) => HelplineNotice(
    id: _i(j, 'id'),
    title: _s(j, 'title'),
    dateBs: _s(j, 'date_bs'),
    category: _sn(j, 'category'),
    summaryEn: _sn(j, 'summary_en'),
    summaryNe: _sn(j, 'summary_ne'),
    affectedBranches: _ls(j, 'affected_branches'),
    url: _s(j, 'url'),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date_bs': dateBs,
    'category': category,
    'summary_en': summaryEn,
    'summary_ne': summaryNe,
    'affected_branches': affectedBranches,
    'url': url,
  };
}

class HelplineDirectory {
  const HelplineDirectory({
    this.contacts = const [],
    this.tankerNotices = const [],
    this.supplyDisruptionNotices = const [],
  });
  final List<HelplineContact> contacts;
  final List<HelplineNotice> tankerNotices;
  final List<HelplineNotice> supplyDisruptionNotices;
  factory HelplineDirectory.fromJson(Map<String, dynamic> j) =>
      HelplineDirectory(
        contacts: ((j['contacts'] as List?) ?? const [])
            .map(
              (e) =>
                  HelplineContact.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        tankerNotices: ((j['tanker_notices'] as List?) ?? const [])
            .map(
              (e) =>
                  HelplineNotice.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
        supplyDisruptionNotices:
            ((j['supply_disruption_notices'] as List?) ?? const [])
                .map(
                  (e) => HelplineNotice.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList(),
      );
  Map<String, dynamic> toJson() => {
    'contacts': contacts.map((c) => c.toJson()).toList(),
    'tanker_notices': tankerNotices.map((n) => n.toJson()).toList(),
    'supply_disruption_notices': supplyDisruptionNotices
        .map((n) => n.toJson())
        .toList(),
  };
}

class BranchReliability {
  const BranchReliability({
    required this.branch,
    this.schedulesCount = 0,
    this.activeRows = 0,
    this.totalRows = 0,
    this.avgSupplyDaysPerMonth,
    this.avgIntervalDays,
    this.drySeasonAvgDays,
    this.monsoonAvgDays,
    this.latestScheduleId,
    this.latestBsYear,
    this.latestBsMonth,
    this.latestBsMonthNum,
  });
  final String branch;
  final int schedulesCount;
  final int activeRows;
  final int totalRows;
  final double? avgSupplyDaysPerMonth;
  final double? avgIntervalDays;
  final double? drySeasonAvgDays;
  final double? monsoonAvgDays;
  final int? latestScheduleId;
  final int? latestBsYear;
  final String? latestBsMonth;
  final int? latestBsMonthNum;
  factory BranchReliability.fromJson(Map<String, dynamic> j) =>
      BranchReliability(
        branch: _s(j, 'branch'),
        schedulesCount: _i(j, 'schedules_count'),
        activeRows: _i(j, 'active_rows'),
        totalRows: _i(j, 'total_rows'),
        avgSupplyDaysPerMonth: _dn(j, 'avg_supply_days_per_month'),
        avgIntervalDays: _dn(j, 'avg_interval_days'),
        drySeasonAvgDays: _dn(j, 'dry_season_avg_days'),
        monsoonAvgDays: _dn(j, 'monsoon_avg_days'),
        latestScheduleId: _in(j, 'latest_schedule_id'),
        latestBsYear: _in(j, 'latest_bs_year'),
        latestBsMonth: _sn(j, 'latest_bs_month'),
        latestBsMonthNum: _in(j, 'latest_bs_month_num'),
      );
  Map<String, dynamic> toJson() => {
    'branch': branch,
    'schedules_count': schedulesCount,
    'active_rows': activeRows,
    'total_rows': totalRows,
    'avg_supply_days_per_month': avgSupplyDaysPerMonth,
    'avg_interval_days': avgIntervalDays,
    'dry_season_avg_days': drySeasonAvgDays,
    'monsoon_avg_days': monsoonAvgDays,
    'latest_schedule_id': latestScheduleId,
    'latest_bs_year': latestBsYear,
    'latest_bs_month': latestBsMonth,
    'latest_bs_month_num': latestBsMonthNum,
  };
}

class HistoryPoint {
  const HistoryPoint({
    this.bsYear,
    this.bsMonth = '',
    this.bsMonthNum,
    this.schedulesCount = 0,
    this.rowsCount = 0,
    this.avgIntervalDays,
  });
  final int? bsYear;
  final String bsMonth;
  final int? bsMonthNum;
  final int schedulesCount;
  final int rowsCount;
  final double? avgIntervalDays;
  factory HistoryPoint.fromJson(Map<String, dynamic> j) => HistoryPoint(
    bsYear: _in(j, 'bs_year'),
    bsMonth: _s(j, 'bs_month'),
    bsMonthNum: _in(j, 'bs_month_num'),
    schedulesCount: _i(j, 'schedules_count'),
    rowsCount: _i(j, 'rows_count'),
    avgIntervalDays: _dn(j, 'avg_interval_days'),
  );
  Map<String, dynamic> toJson() => {
    'bs_year': bsYear,
    'bs_month': bsMonth,
    'bs_month_num': bsMonthNum,
    'schedules_count': schedulesCount,
    'rows_count': rowsCount,
    'avg_interval_days': avgIntervalDays,
  };
}

class CrowdRatio {
  const CrowdRatio({
    this.waterFlowing = 0,
    this.dryTap = 0,
    this.total = 0,
    this.waterFlowingRatio,
  });
  final int waterFlowing;
  final int dryTap;
  final int total;
  final double? waterFlowingRatio;
  factory CrowdRatio.fromJson(Map<String, dynamic> j) => CrowdRatio(
    waterFlowing: _i(j, 'water_flowing'),
    dryTap: _i(j, 'dry_tap'),
    total: _i(j, 'total'),
    waterFlowingRatio: _dn(j, 'water_flowing_ratio'),
  );
  Map<String, dynamic> toJson() => {
    'water_flowing': waterFlowing,
    'dry_tap': dryTap,
    'total': total,
    'water_flowing_ratio': waterFlowingRatio,
  };
}

class AreaHistory {
  const AreaHistory({
    required this.branch,
    required this.query,
    this.history = const [],
    this.crowd = const CrowdRatio(),
  });
  final String branch;
  final String query;
  final List<HistoryPoint> history;
  final CrowdRatio crowd;
  factory AreaHistory.fromJson(Map<String, dynamic> j) => AreaHistory(
    branch: _s(j, 'branch'),
    query: _s(j, 'query'),
    history: ((j['history'] as List?) ?? const [])
        .map((e) => HistoryPoint.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    crowd: j['crowd'] == null
        ? const CrowdRatio()
        : CrowdRatio.fromJson(Map<String, dynamic>.from(j['crowd'] as Map)),
  );
  Map<String, dynamic> toJson() => {
    'branch': branch,
    'query': query,
    'history': history.map((h) => h.toJson()).toList(),
    'crowd': crowd.toJson(),
  };
}

class ScheduleSummary {
  const ScheduleSummary({
    required this.scheduleId,
    this.title = '',
    this.bsYear,
    this.bsMonth = '',
    this.bsMonthNum,
  });
  final int scheduleId;
  final String title;
  final int? bsYear;
  final String bsMonth;
  final int? bsMonthNum;
  factory ScheduleSummary.fromJson(Map<String, dynamic> j) => ScheduleSummary(
    scheduleId: _i(j, 'schedule_id'),
    title: _s(j, 'title'),
    bsYear: _in(j, 'bs_year'),
    bsMonth: _s(j, 'bs_month'),
    bsMonthNum: _in(j, 'bs_month_num'),
  );
  Map<String, dynamic> toJson() => {
    'schedule_id': scheduleId,
    'title': title,
    'bs_year': bsYear,
    'bs_month': bsMonth,
    'bs_month_num': bsMonthNum,
  };
}

class RowChange {
  const RowChange({
    this.days = const [],
    this.weekdays = const [],
    this.timeRaw = '',
  });
  final List<int> days;
  final List<String> weekdays;
  final String timeRaw;
  factory RowChange.fromJson(Map<String, dynamic> j) => RowChange(
    days: _li(j, 'days'),
    weekdays: _ls(j, 'weekdays'),
    timeRaw: _s(j, 'time_raw'),
  );
  Map<String, dynamic> toJson() => {
    'days': days,
    'weekdays': weekdays,
    'time_raw': timeRaw,
  };
  String describe() => [
    if (days.isNotEmpty) days.join(', '),
    if (weekdays.isNotEmpty) weekdays.join(', '),
    if (timeRaw.isNotEmpty) timeRaw,
  ].join(' · ');
}

class ChangedRow {
  const ChangedRow({
    this.zone = '',
    this.areas = '',
    required this.before,
    required this.after,
  });
  final String zone;
  final String areas;
  final RowChange before;
  final RowChange after;
  factory ChangedRow.fromJson(Map<String, dynamic> j) => ChangedRow(
    zone: _s(j, 'zone'),
    areas: _s(j, 'areas'),
    before: RowChange.fromJson(
      Map<String, dynamic>.from((j['before'] as Map?) ?? const {}),
    ),
    after: RowChange.fromJson(
      Map<String, dynamic>.from((j['after'] as Map?) ?? const {}),
    ),
  );
  Map<String, dynamic> toJson() => {
    'zone': zone,
    'areas': areas,
    'before': before.toJson(),
    'after': after.toJson(),
  };
}

class ScheduleDiff {
  const ScheduleDiff({
    required this.branch,
    this.latest,
    this.previous,
    this.addedAreas = const [],
    this.removedAreas = const [],
    this.changedRows = const [],
  });
  final String branch;
  final ScheduleSummary? latest;
  final ScheduleSummary? previous;
  final List<String> addedAreas;
  final List<String> removedAreas;
  final List<ChangedRow> changedRows;
  factory ScheduleDiff.fromJson(Map<String, dynamic> j) => ScheduleDiff(
    branch: _s(j, 'branch'),
    latest: j['latest'] == null
        ? null
        : ScheduleSummary.fromJson(
            Map<String, dynamic>.from(j['latest'] as Map),
          ),
    previous: j['previous'] == null
        ? null
        : ScheduleSummary.fromJson(
            Map<String, dynamic>.from(j['previous'] as Map),
          ),
    addedAreas: _ls(j, 'added_areas'),
    removedAreas: _ls(j, 'removed_areas'),
    changedRows: ((j['changed_rows'] as List?) ?? const [])
        .map((e) => ChangedRow.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
  Map<String, dynamic> toJson() => {
    'branch': branch,
    'latest': latest?.toJson(),
    'previous': previous?.toJson(),
    'added_areas': addedAreas,
    'removed_areas': removedAreas,
    'changed_rows': changedRows.map((c) => c.toJson()).toList(),
  };
}
