// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activism_source.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActivismSourceAuthor _$ActivismSourceAuthorFromJson(
        Map<String, dynamic> json) =>
    _ActivismSourceAuthor(
      name: json['name'] as String,
      url: json['url'] as String?,
    );

Map<String, dynamic> _$ActivismSourceAuthorToJson(
        _ActivismSourceAuthor instance) =>
    <String, dynamic>{
      'name': instance.name,
      'url': instance.url,
    };

_ActivismSource _$ActivismSourceFromJson(Map<String, dynamic> json) =>
    _ActivismSource(
      id: json['id'] as String? ?? '',
      image: json['image'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      link: json['url'] as String? ?? '',
      domains: (json['domains'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      ways:
          (json['ways'] as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
      kind: json['kind'] as String? ?? '',
      region: json['region'] as String? ?? '',
      by: json['by'] == null
          ? null
          : ActivismSourceAuthor.fromJson(json['by'] as Map<String, dynamic>),
      organizer: json['organizer'] as String?,
      socials: json['socials'] as Map<String, dynamic>?,
      seenAt: (json['seenAt'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$ActivismSourceToJson(_ActivismSource instance) =>
    <String, dynamic>{
      'id': instance.id,
      'image': instance.image,
      'title': instance.title,
      'description': instance.description,
      'url': instance.link,
      'domains': instance.domains,
      'ways': instance.ways,
      'kind': instance.kind,
      'region': instance.region,
      'by': instance.by,
      'organizer': instance.organizer,
      'socials': instance.socials,
      'seenAt': instance.seenAt,
    };
