import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';

/// A centred icon, title and message, used when there is no list to show.
class NoticesMessage extends StatelessWidget {
  /// The school has not published anything yet.
  const new empty({super.key})
    : _icon = Icons.campaign_outlined,
      _title = LocaleKeys.notices_empty_title,
      _message = LocaleKeys.notices_empty_message,
      _onRetry = null;

  /// The Unread filter has nothing left.
  const new caughtUp({super.key})
    : _icon = Icons.done_all,
      _title = LocaleKeys.notices_caught_up_title,
      _message = LocaleKeys.notices_caught_up_message,
      _onRetry = null;

  /// The selected category has no notices.
  const new categoryEmpty({super.key})
    : _icon = Icons.campaign_outlined,
      _title = LocaleKeys.notices_category_empty_title,
      _message = LocaleKeys.notices_category_empty_message,
      _onRetry = null;

  /// The notices could not be loaded.
  const new error({required VoidCallback this._onRetry, super.key})
    : _icon = Icons.warning_amber_rounded,
      _title = LocaleKeys.notices_error_title,
      _message = LocaleKeys.notices_error_message;

  final IconData _icon;
  final String _title;
  final String _message;
  final VoidCallback? _onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isError = _onRetry != null;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppSizes.messageIcon,
              height: AppSizes.messageIcon,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isError
                    ? colors.errorContainer
                    : colors.primaryContainer,
              ),
              child: Icon(
                _icon,
                size: AppSizes.messageIcon / 2,
                color: isError
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              context.tr(_title),
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.tr(_message),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (_onRetry != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _onRetry,
                child: Text(context.tr(LocaleKeys.notices_error_retry)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
