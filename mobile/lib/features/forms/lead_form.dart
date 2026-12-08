import 'package:flutter/material.dart';

import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/network/site_api.dart';

final class LeadForm extends StatefulWidget {
  const LeadForm({
    required this.source,
    required this.messageLabel,
    required this.submitLabel,
    this.messageHint,
    this.extraFieldLabel,
    this.extraOptions = const <String>[],
    this.defaultMessage = '',
    super.key,
  });

  final String source;
  final String messageLabel;
  final String submitLabel;
  final String? messageHint;
  final String? extraFieldLabel;
  final List<String> extraOptions;
  final String defaultMessage;

  @override
  State<LeadForm> createState() => _LeadFormState();
}

final class _LeadFormState extends State<LeadForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _email = TextEditingController();
  late final TextEditingController _message = TextEditingController(
    text: widget.defaultMessage,
  );
  int _option = 0;
  bool _busy = false;

  Future<void> _submit() async {
    final String message = _message.text.trim();
    if (_name.text.trim().length < 2 ||
        _phone.text.trim().length < 9 ||
        message.length < 5) {
      showAppMessage(context, 'اكتب الاسم والجوال والرسالة', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final String chosen = widget.extraOptions.isEmpty
          ? ''
          : widget.extraOptions[_option];
      await SiteApi().sendLead(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        source: chosen.isEmpty ? widget.source : '${widget.source} | $chosen',
        message: message,
      );
      if (!mounted) {
        return;
      }
      showAppMessage(context, 'وصلنا طلبك، بنتواصل معك قريباً');
      _name.clear();
      _phone.clear();
      _email.clear();
      _message.text = widget.defaultMessage;
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          error.toString().split(':').last.trim(),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppTextField(
          controller: _name,
          label: 'الاسم',
          hint: 'اسمك أو اسم المنشأة',
        ),
        const SizedBox(height: AppSpacing.x3),
        AppTextField(
          controller: _phone,
          label: 'الجوال',
          hint: '05xxxxxxxx',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppSpacing.x3),
        AppTextField(
          controller: _email,
          label: 'البريد الإلكتروني',
          hint: 'اختياري',
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
        ),
        if (widget.extraOptions.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.x3),
          Text(
            widget.extraFieldLabel ?? 'اختر',
            style: AppTypography.label.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: AppSpacing.x2),
          Wrap(
            spacing: AppSpacing.x2,
            runSpacing: AppSpacing.x2,
            children: <Widget>[
              for (int index = 0; index < widget.extraOptions.length; index++)
                AppChip(
                  label: widget.extraOptions[index],
                  selected: index == _option,
                  onTap: () => setState(() => _option = index),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.x3),
        AppTextField(
          controller: _message,
          label: widget.messageLabel,
          hint: widget.messageHint,
          maxLines: 4,
        ),
        const SizedBox(height: AppSpacing.x4),
        AppButton(
          label: widget.submitLabel,
          expand: true,
          busy: _busy,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}

final class CheckLine extends StatelessWidget {
  const CheckLine({required this.title, this.text, super.key});

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.check, size: 18, color: palette.primary),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.body.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (text != null)
                  Text(
                    text!,
                    style: AppTypography.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class FormCard extends StatelessWidget {
  const FormCard({
    required this.title,
    required this.subtitle,
    required this.child,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.title.copyWith(color: palette.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: AppTypography.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.x4),
          child,
        ],
      ),
    );
  }
}
