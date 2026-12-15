// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticesResponse _$NoticesResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_NoticesResponse', json, ($checkedConvert) {
      final val = _NoticesResponse(
        serverTime: $checkedConvert(
          'server_time',
          (v) => DateTime.parse(v as String),
        ),
        notices: $checkedConvert(
          'notices',
          (v) => (v as List<dynamic>)
              .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'serverTime': 'server_time'});

Map<String, dynamic> _$NoticesResponseToJson(_NoticesResponse instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime.toIso8601String(),
      'notices': instance.notices,
    };

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_NoticeDto',
  json,
  ($checkedConvert) {
    final val = _NoticeDto(
      id: $checkedConvert('id', (v) => v as String),
      category: $checkedConvert(
        'category',
        (v) => $enumDecode(
          _$NoticeCategoryEnumMap,
          v,
          unknownValue: NoticeCategory.general,
        ),
      ),
      titleEn: $checkedConvert('title_en', (v) => v as String),
      titleBn: $checkedConvert('title_bn', (v) => v as String),
      bodyEn: $checkedConvert('body_en', (v) => v as String),
      bodyBn: $checkedConvert('body_bn', (v) => v as String),
      publishedAt: $checkedConvert(
        'published_at',
        (v) => DateTime.parse(v as String),
      ),
      isRead: $checkedConvert('is_read', (v) => v as bool),
      attachmentUrl: $checkedConvert('attachment_url', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'titleEn': 'title_en',
    'titleBn': 'title_bn',
    'bodyEn': 'body_en',
    'bodyBn': 'body_bn',
    'publishedAt': 'published_at',
    'isRead': 'is_read',
    'attachmentUrl': 'attachment_url',
  },
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': _$NoticeCategoryEnumMap[instance.category]!,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt.toIso8601String(),
      'is_read': instance.isRead,
      'attachment_url': instance.attachmentUrl,
    };

const _$NoticeCategoryEnumMap = {
  NoticeCategory.classes: 'classes',
  NoticeCategory.exams: 'exams',
  NoticeCategory.general: 'general',
};
