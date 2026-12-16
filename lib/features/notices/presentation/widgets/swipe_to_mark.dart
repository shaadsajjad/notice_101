import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/localization/locale_keys.g.dart';
import 'package:notice_101/app/theme/app_spacing.dart';

/// Lets the user swipe a card either way to switch it between read and unread.
///
/// The card always slides back, because marking a notice does not delete it.
class SwipeToMark extends StatefulWidget {
  const new({
    required this.id,
    required this.isRead,
    required this.onSwiped,
    required this.child,
    super.key,
  });

  final String id;
  final bool isRead;
  final VoidCallback onSwiped;
  final Widget child;

  @override
  State<SwipeToMark> createState() => _SwipeToMarkState();
}

class _SwipeToMarkState extends State<SwipeToMark> {
  /// What the notice was when it was swiped. Keeps the text behind the card
  /// from changing while the card slides back. Null when the card is at rest.
  bool? _wasRead;

  Future<bool> _onSwiped(DismissDirection _) async {
    setState(() => _wasRead = widget.isRead);
    widget.onSwiped();
    return false;
  }

  void _onMoved(DismissUpdateDetails details) {
    if (details.progress == 0 && _wasRead != null) {
      setState(() => _wasRead = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRead = _wasRead ?? widget.isRead;

    return Dismissible(
      key: ValueKey(widget.id),
      confirmDismiss: _onSwiped,
      onUpdate: _onMoved,
      background: _Hint(
        isRead: isRead,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _Hint(
        isRead: isRead,
        alignment: AlignmentDirectional.centerEnd,
      ),
      child: widget.child,
    );
  }
}

/// Says what the swipe will do, on the side the card is moving away from.
class _Hint extends StatelessWidget {
  const new({required this.isRead, required this.alignment});

  final bool isRead;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isRead
                ? Icons.mark_email_unread_outlined
                : Icons.mark_email_read_outlined,
            color: colors.onPrimaryContainer,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              context.tr(
                isRead
                    ? LocaleKeys.notices_swipe_unread
                    : LocaleKeys.notices_swipe_read,
              ),
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
