import 'package:freezed_annotation/freezed_annotation.dart';

part 'note.freezed.dart';
part 'note.g.dart';

/// A recurring event, e.g. a meetup (`catalog.json` → `series`).
@freezed
abstract class Series with _$Series {
  const factory Series({
    required String id,
    @Default('') String title,
    @Default('') String url,
    @Default('') String description,
  }) = _Series;

  factory Series.fromJson(Map<String, dynamic> json) => _$SeriesFromJson(json);
}

/// One project mentioned in a note: either a catalog listing ([id]) or an
/// outside project ([title], with an optional [url]).
@freezed
abstract class NoteItem with _$NoteItem {
  const NoteItem._();

  const factory NoteItem({
    String? id,
    String? title,
    String? url,
    @Default('') String blurb,
  }) = _NoteItem;

  bool get isListing => id != null && id!.isNotEmpty;

  factory NoteItem.fromJson(Map<String, dynamic> json) => _$NoteItemFromJson(json);
}

/// A note written after an event (`catalog.json` → `events`).
@freezed
abstract class Note with _$Note {
  const factory Note({
    required String id,
    String? series,
    @Default('') String title,
    required DateTime date,
    @Default('') String url,
    @Default('') String summary,

    /// File under `data/events/img/`; not bundled with the app yet.
    String? image,
    @JsonKey(name: 'listings') @Default([]) List<NoteItem> items,
  }) = _Note;

  factory Note.fromJson(Map<String, dynamic> json) => _$NoteFromJson(json);
}

const _hrMonths = [
  'siječnja', 'veljače', 'ožujka', 'travnja', 'svibnja', 'lipnja',
  'srpnja', 'kolovoza', 'rujna', 'listopada', 'studenoga', 'prosinca',
];

/// "12. studenoga 2026." — the same format as the website's `hr_date`.
String hrDate(DateTime d) => '${d.day}. ${_hrMonths[d.month - 1]} ${d.year}.';
