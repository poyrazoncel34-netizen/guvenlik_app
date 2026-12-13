import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../design_tokens.dart';
import '../services/android_intent_service.dart';
import '../services/contact_message_service.dart';
import '../services/contact_service.dart';
import '../services/help_message_builder.dart';

typedef ComposerOpener = Future<bool> Function(String number, String body);

/// What the user can do right after the call step: send their location to
/// the contact in a text they send themselves, reach the other saved contacts,
/// and open the dialer with 112 typed in.
///
/// Nothing here runs by itself. Each button opens another app (messaging or
/// dialer) where the user presses Send or Call. The panic dispatch has already
/// finished by the time this is shown, so nothing here can delay or change it.
class EmergencyFollowUpActions extends StatefulWidget {
  const EmergencyFollowUpActions({
    super.key,
    required this.primaryName,
    required this.primaryPhone,
    this.inputs,
    this.contactsLoader,
    this.composerOpener,
    this.dialerOpener,
    this.emergencyDialerOpener,
    this.clock,
  });

  final String primaryName;
  final String primaryPhone;

  @visibleForTesting
  final HelpMessageInputs? inputs;
  @visibleForTesting
  final Future<List<EmergencyContact>> Function()? contactsLoader;
  @visibleForTesting
  final ComposerOpener? composerOpener;
  @visibleForTesting
  final Future<bool> Function(String number)? dialerOpener;
  @visibleForTesting
  final Future<bool> Function()? emergencyDialerOpener;
  @visibleForTesting
  final DateTime Function()? clock;

  /// The longest the user waits for a position after pressing send. Past it
  /// the message opens without one: a late text beats no text.
  static const Duration locationWait = Duration(seconds: 12);

  @override
  State<EmergencyFollowUpActions> createState() =>
      _EmergencyFollowUpActionsState();
}

enum _MessageState { idle, preparing, opened, failed }

class _EmergencyFollowUpActionsState extends State<EmergencyFollowUpActions> {
  late final HelpMessageInputs _inputs = widget.inputs ?? HelpMessageInputs();
  Future<HelpMessageLocation?>? _silentLocation;
  HelpMessageLocation? _location;
  bool _locationSettled = false;
  List<EmergencyContact> _others = const [];
  _MessageState _state = _MessageState.idle;
  String? _lastRecipient;

  bool get _primaryMessageable =>
      AndroidIntentService.normalizedCallableOrNull(widget.primaryPhone) !=
      null;

  @override
  void initState() {
    super.initState();
    // Fetch early, without a permission prompt, so the press is instant when
    // location was already allowed. Never awaited here.
    _silentLocation = _inputs.location(mayPrompt: false);
    unawaited(_loadOthers());
  }

  Future<void> _loadOthers() async {
    try {
      final all =
          await (widget.contactsLoader ?? ContactService.getContactRecords)();
      final primary = AndroidIntentService.normalizedCallableOrNull(
        widget.primaryPhone,
      );
      final others = all
          .where((contact) {
            final number = AndroidIntentService.normalizedCallableOrNull(
              contact.phone,
            );
            return number != null && number != primary;
          })
          .toList(growable: false);
      if (mounted) setState(() => _others = others);
    } catch (_) {
      // The other contacts are an extra; an unreadable store hides them.
    }
  }

  Future<HelpMessageLocation?> _resolveLocation() async {
    if (_locationSettled) return _location;
    HelpMessageLocation? found;
    try {
      found = await _silentLocation;
      found ??= await _inputs
          .location(mayPrompt: true)
          .timeout(EmergencyFollowUpActions.locationWait);
    } catch (_) {
      found = null;
    }
    _location = found;
    _locationSettled = true;
    return found;
  }

  Future<void> _sendTo(String name, String phone) async {
    if (_state == _MessageState.preparing) return;
    setState(() {
      _state = _MessageState.preparing;
      _lastRecipient = name;
    });
    final location = await _resolveLocation();
    final battery = await _inputs.batteryPercent();
    final body = HelpMessageBuilder.build(
      tr: (key, args) => key.tr(namedArgs: args),
      now: (widget.clock ?? DateTime.now)(),
      location: location,
      batteryPercent: battery,
    );
    final opened =
        await (widget.composerOpener ?? ContactMessageService.openComposer)(
          phone,
          body,
        );
    if (!mounted) return;
    setState(
      () => _state = opened ? _MessageState.opened : _MessageState.failed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.primaryName.trim().isEmpty
        ? 'emergency_followup_contact_fallback'.tr()
        : widget.primaryName.trim();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: Spacing.md),
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(Radii.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              'emergency_followup_title'.tr(),
              style: const TextStyle(
                color: Colors.white70,
                fontSize: TypeScale.body,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: Spacing.sm),
          if (_primaryMessageable)
            ElevatedButton.icon(
              key: const Key('followup_send_location'),
              onPressed: _state == _MessageState.preparing
                  ? null
                  : () => _sendTo(name, widget.primaryPhone),
              icon: _state == _MessageState.preparing
                  ? const SizedBox(
                      width: IconSizes.listItem,
                      height: IconSizes.listItem,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.share_location_rounded,
                      size: IconSizes.action,
                    ),
              label: Text(
                _state == _MessageState.preparing
                    ? 'emergency_followup_preparing'.tr()
                    : 'emergency_followup_send_location'.tr(
                        namedArgs: {'name': name},
                      ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Radii.md),
                ),
              ),
            ),
          if (_state == _MessageState.opened || _state == _MessageState.failed)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.xs),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  (_state == _MessageState.opened
                          ? 'emergency_followup_message_opened'
                          : 'emergency_followup_message_failed')
                      .tr(namedArgs: {'name': _lastRecipient ?? name}),
                  style: TextStyle(
                    color: _state == _MessageState.opened
                        ? Colors.white70
                        : AppColors.warning,
                    fontSize: TypeScale.bodySmall,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          for (final contact in _others) _otherContactRow(contact),
          const SizedBox(height: Spacing.xs),
          OutlinedButton.icon(
            key: const Key('followup_call_112'),
            onPressed: () => unawaited(
              (widget.emergencyDialerOpener ??
                  AndroidIntentService.openEmergencyServicesDialer)(),
            ),
            icon: const Icon(Icons.local_phone_rounded, size: IconSizes.action),
            label: Text('emergency_services_call_button'.tr()),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: AppColors.emergency),
              padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.md),
              ),
            ),
          ),
          const SizedBox(height: Spacing.xxs),
          Text(
            'emergency_services_call_hint'.tr(),
            style: const TextStyle(
              color: Colors.white54,
              fontSize: TypeScale.caption,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _otherContactRow(EmergencyContact contact) {
    final name = contact.name.trim().isEmpty
        ? 'emergency_followup_contact_fallback'.tr()
        : contact.name.trim();
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: TypeScale.bodyLarge,
              ),
            ),
          ),
          IconButton(
            tooltip: 'emergency_followup_call_other'.tr(
              namedArgs: {'name': name},
            ),
            onPressed: () => unawaited(
              (widget.dialerOpener ?? AndroidIntentService.openDialer)(
                contact.phone,
              ),
            ),
            icon: const Icon(Icons.call_rounded, color: Colors.white70),
          ),
          IconButton(
            tooltip: 'emergency_followup_message_other'.tr(
              namedArgs: {'name': name},
            ),
            onPressed: _state == _MessageState.preparing
                ? null
                : () => _sendTo(name, contact.phone),
            icon: const Icon(
              Icons.share_location_rounded,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
