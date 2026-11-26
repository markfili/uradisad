// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Series _$SeriesFromJson(Map<String, dynamic> json) => _Series(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      url: json['url'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );

Map<String, dynamic> _$SeriesToJson(_Series instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'url': instance.url,
      'description': instance.description,
    };

_NoteItem _$NoteItemFromJson(Map<String, dynamic> json) => _NoteItem(
      id: json['id'] as String?,
      title: json['title'] as String?,
      url: json['url'] as String?,
      blurb: json['blurb'] as String? ?? '',
    );

Map<String, dynamic> _$NoteItemToJson(_NoteItem instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'url': instance.url,
      'blurb': instance.blurb,
    };

_Note _$NoteFromJson(Map<String, dynamic> json) => _Note(
      id: json['id'] as String,
      series: json['series'] as String?,
      title: json['title'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      url: json['url'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      image: json['image'] as String?,
      items: (json['listings'] as List<dynamic>?)
              ?.map((e) => NoteItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$NoteToJson(_Note instance) => <String, dynamic>{
      'id': instance.id,
      'series': instance.series,
      'title': instance.title,
      'date': instance.date.toIso8601String(),
      'url': instance.url,
      'summary': instance.summary,
      'image': instance.image,
      'listings': instance.items,
    };
