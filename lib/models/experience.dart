import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// One entry of the Experience section, matching `ExperienceSerializer` in
/// my Django backend (`/api/v1/experiences/`).
///
/// `FieldRename.snake` maps [startedAt] and [endedAt] to the `started_at` and
/// `ended_at` keys DRF uses. [id] and [startedAt] are set by Django, so they
/// are read from responses but never written into a request body.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    required this.title,
    required this.description,
    this.category = Experience.defaultCategory,
    this.thumbnail = '',
    this.endedAt,
    this.startedAt,
    this.id,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// The category choices of the Django model, in the same order, mapped
  /// from the value stored in the database to the label people see.
  ///
  /// "resesarch" is spelled that way in the Django model's choices, and
  /// existing rows store it, so the app sends that exact value.
  static const Map<String, String> categories = {
    'internship': 'Internship',
    'resesarch': 'Research',
    'volunteer': 'Volunteer',
    'part-time': 'Part-Time',
    'full-time': 'Full-Time',
    'freelance': 'Freelance',
  };

  /// The Django model's default category.
  static const String defaultCategory = 'full-time';

  /// UUID assigned by Django. Null until the experience is saved.
  @JsonKey(includeToJson: false)
  final String? id;

  /// The role or position, such as "IDS Teaching Assistant".
  final String title;
  final String description;

  /// One of the keys of [categories], such as "part-time". The constructor
  /// default is also used when the JSON leaves it out.
  final String category;

  /// Link to an image for the experience. Empty when there is none.
  @JsonKey(defaultValue: '')
  final String thumbnail;

  /// When the entry was created on the server (`auto_now_add`).
  @JsonKey(includeToJson: false)
  @_CalendarDateConverter()
  final DateTime? startedAt;

  /// The day the experience ended. Null while it is still ongoing, and sent
  /// as `null` so Django stores it that way.
  @_CalendarDateConverter()
  final DateTime? endedAt;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);

  /// The label for [category], or the raw value if the server ever sends a
  /// category this version of the app doesn't know.
  String get categoryLabel => categories[category] ?? category;

  bool get isOngoing => endedAt == null;
  bool get hasThumbnail => thumbnail.isNotEmpty;
}

/// Reads and writes a calendar day as midnight UTC.
///
/// Django stores `ended_at` as a UTC date-time. A date picked on the phone is
/// a local midnight, which would become the previous day in UTC for anyone
/// east of Greenwich (Jakarta is UTC+7). Sending the picked year, month and
/// day as UTC midnight, and reading the UTC year, month and day back, keeps
/// the same day on the phone, the server and the website.
class _CalendarDateConverter implements JsonConverter<DateTime?, String?> {
  const _CalendarDateConverter();

  @override
  DateTime? fromJson(String? json) {
    if (json == null) return null;
    final utc = DateTime.parse(json).toUtc();
    return DateTime(utc.year, utc.month, utc.day);
  }

  @override
  String? toJson(DateTime? date) => date == null
      ? null
      : DateTime.utc(date.year, date.month, date.day).toIso8601String();
}
