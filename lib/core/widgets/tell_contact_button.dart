import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../design_tokens.dart';
import '../services/contact_message_service.dart';

/// Lets the user tell a contact, ahead of time, that they were added as an
/// emergency contact, so an unexpected call from this phone is answered.
///
/// It only opens the messaging app with a ready text addressed to that
/// contact. Nothing is sent until the user presses Send there, and the app
/// never sends anything on its own.
class TellContactButton extends StatefulWidget {
  const TellContactButton({
    super.key,
    required this.contactName,
    required this.contactPhone,
    this.composerOpener,
  });

  final String contactName;
  final String contactPhone;

  @visibleForTesting
  final Future<bool> Function(String number, String body)? composerOpener;

  /// The ready text the contact receives once the user sends it.
  static String messageBody() => 'contact_heads_up_message'.tr();

  @override
  State<TellContactButton> createState() => _TellContactButtonState();
}

enum _TellState { idle, opened, failed }

class _TellContactButtonState extends State<TellContactButton> {
  _TellState _state = _TellState.idle;

  String get _name => widget.contactName.trim().isEmpty
      ? 'emergency_followup_contact_fallback'.tr()
      : widget.contactName.trim();

  Future<void> _open() async {
    final opener =
        widget.composerOpener ??
        (number, body) => ContactMessageService.openComposer(number, body);
    final ok = await opener(
      widget.contactPhone,
      TellContactButton.messageBody(),
    );
    if (!mounted) return;
    setState(() => _state = ok ? _TellState.opened : _TellState.failed);
  }

  @override
  Widget build(BuildContext context) {
    if (ContactMessageService.composerUri(widget.contactPhone, '') == null) {
      return const SizedBox.shrink();
    }
    final status = switch (_state) {
      _TellState.idle => 'contact_heads_up_hint'.tr(),
      _TellState.opened => 'contact_heads_up_opened'.tr(
        namedArgs: {'name': _name},
      ),
      _TellState.failed => 'contact_heads_up_failed'.tr(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          key: const Key('tell_contact_button'),
          onPressed: _open,
          icon: const Icon(
            Icons.chat_bubble_outline_rounded,
            size: IconSizes.action,
          ),
          label: Text(
            widget.contactName.trim().isEmpty
                ? 'contact_heads_up_button_generic'.tr()
                : 'contact_heads_up_button'.tr(namedArgs: {'name': _name}),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            padding: const EdgeInsets.symmetric(vertical: Spacing.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Radii.input),
            ),
          ),
        ),
        const SizedBox(height: Spacing.xxs),
        Semantics(
          liveRegion: _state != _TellState.idle,
          child: Text(
            status,
            key: const Key('tell_contact_status'),
            style: const TextStyle(
              fontSize: TypeScale.bodySmall,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
