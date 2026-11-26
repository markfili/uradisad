import 'package:freezed_annotation/freezed_annotation.dart';

part 'activism_source.freezed.dart';
part 'activism_source.g.dart';

@freezed
abstract class ActivismSourceAuthor with _$ActivismSourceAuthor {
  const factory ActivismSourceAuthor({
    required String name,
    String? url,
  }) = _ActivismSourceAuthor;

  factory ActivismSourceAuthor.fromJson(Map<String, dynamic> json) =>
      _$ActivismSourceAuthorFromJson(json);
}

@freezed
abstract class ActivismSource with _$ActivismSource {
  const factory ActivismSource({
    @Default('') String id,
    @Default('') String image,
    @Default('') String title,
    @Default('') String description,
    @JsonKey(name: 'url') @Default('') String link,

    /// Vocabulary IDs (see `Vocabulary`); the first domain is the primary one.
    @Default([]) List<String> domains,
    @Default([]) List<String> ways,
    @Default('') String kind,
    @Default('') String region,
    ActivismSourceAuthor? by,
    String? organizer,
    Map<String, dynamic>? socials,

    /// IDs of the notes (`events`) that mention this listing.
    @Default([]) List<String> seenAt,
  }) = _ActivismSource;

  factory ActivismSource.fromJson(Map<String, dynamic> json) =>
      _$ActivismSourceFromJson(json);
}
