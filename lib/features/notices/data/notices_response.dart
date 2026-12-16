import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

part 'notices_response.freezed.dart';
part 'notices_response.g.dart';

/// The JSON returned by `GET /notices`.
@freezed
abstract class NoticesResponse with _$NoticesResponse {
  const factory({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponse;

  factory fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseFromJson(json);
}

/// One notice as the API sends it. Kept apart from [Notice] so a change in
/// the API only touches the data layer.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory({
    required String id,
    // A category added on the server later must not break the whole list.
    @JsonKey(unknownEnumValue: NoticeCategory.general)
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? attachmentUrl,
  }) = _NoticeDto;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$NoticeDtoFromJson(json);

  /// [savedIsRead] is the student's last change on this phone. It wins over
  /// the server's flag, and is null if the student never changed this notice.
  Notice toEntity({required bool? savedIsRead}) => Notice(
    id: id,
    category: category,
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: savedIsRead ?? isRead,
    attachmentUrl: attachmentUrl,
  );
}
