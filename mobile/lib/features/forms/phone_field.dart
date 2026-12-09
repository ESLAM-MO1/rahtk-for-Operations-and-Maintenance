import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design_system/tokens.dart';

const Map<String, String> dialCountryNames = <String, String>{
  '+966': 'السعودية',
  '+971': 'الإمارات',
  '+965': 'الكويت',
  '+974': 'قطر',
  '+973': 'البحرين',
  '+968': 'عُمان',
  '+962': 'الأردن',
  '+961': 'لبنان',
  '+20': 'مصر',
  '+212': 'المغرب',
  '+213': 'الجزائر',
  '+216': 'تونس',
  '+218': 'ليبيا',
  '+964': 'العراق',
  '+963': 'سوريا',
  '+967': 'اليمن',
  '+970': 'فلسطين',
  '+44': 'المملكة المتحدة',
  '+1': 'الولايات المتحدة',
  '+49': 'ألمانيا',
  '+33': 'فرنسا',
  '+90': 'تركيا',
  '+91': 'الهند',
  '+86': 'الصين',
  '+27': 'جنوب أفريقيا',
};

const List<String> dialCountryCodes = <String>[
  '+966',
  '+971',
  '+965',
  '+974',
  '+973',
  '+968',
  '+962',
  '+961',
  '+20',
  '+212',
  '+213',
  '+216',
  '+218',
  '+964',
  '+963',
  '+967',
  '+970',
  '+44',
  '+1',
  '+49',
  '+33',
  '+90',
  '+91',
  '+86',
  '+27',
];

const Map<String, String> _localPlaceholders = <String, String>{
  '+966': '05xxxxxxxx',
  '+971': '05xxxxxxxx',
  '+965': '9xxxxxxxx',
  '+974': '3xxxxxxxx',
  '+973': '3xxxxxxxx',
  '+968': '9xxxxxxxx',
  '+962': '7xxxxxxxx',
  '+961': '3xxxxxxxx',
  '+20': '1xxxxxxxxxx',
  '+212': '6xxxxxxxxx',
  '+213': '5xxxxxxxxx',
  '+216': '2xxxxxxxxx',
  '+218': '9xxxxxxxxx',
  '+964': '7xxxxxxxxx',
  '+963': '9xxxxxxxxx',
  '+967': '7xxxxxxxxx',
  '+970': '5xxxxxxxxx',
  '+44': '7xxxxxxxxxx',
  '+1': '202xxxxxxxx',
  '+49': '1xxxxxxxxxx',
  '+33': '6xxxxxxxxxx',
  '+90': '5xxxxxxxxxx',
  '+91': '9xxxxxxxxx',
  '+86': '13xxxxxxxxx',
  '+27': '8xxxxxxxxx',
};

final class PhoneInput {
  const PhoneInput({required this.code, required this.local});

  final String code;
  final String local;

  String get value {
    final String digits = local.replaceFirst(RegExp(r'^\+'), '');
    if (digits.isEmpty) {
      return '';
    }
    final String dial = code.replaceFirst(RegExp(r'^\+'), '');
    if (dial == '966') {
      final String stripped = digits.startsWith('966')
          ? digits.substring(3)
          : digits;
      return stripped.startsWith('0') ? stripped : '0$stripped';
    }
    final String localWithoutZero = digits.startsWith('0')
        ? digits.substring(1)
        : digits;
    return '+$dial$localWithoutZero';
  }
}

final class PhoneField extends StatefulWidget {
  const PhoneField({
    this.label = 'رقم الجوال',
    this.hint,
    this.onChanged,
    this.onFieldTapped,
    super.key,
  });

  final String label;
  final String? hint;
  final ValueChanged<PhoneInput>? onChanged;
  final VoidCallback? onFieldTapped;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

final class _PhoneFieldState extends State<PhoneField> {
  static final List<TextInputFormatter> _digitsOnly = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
  ];

  String _code = '+966';
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _emit() =>
      widget.onChanged?.call(PhoneInput(code: _code, local: _controller.text));

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          widget.label,
          style: AppTypography.label.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppSpacing.x2),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 108,
                child: DropdownButton<String>(
                  value: _code,
                  isExpanded: true,
                  dropdownColor: palette.surfaceRaised,
                  items: dialCountryCodes
                      .map(
                        (String code) => DropdownMenuItem<String>(
                          value: code,
                          child: Text(
                            '${dialCountryNames[code]} $code',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (String? next) {
                    if (next == null || next == _code) {
                      return;
                    }
                    setState(() => _code = next);
                    _emit();
                  },
                  style: AppTypography.body.copyWith(
                    color: palette.textPrimary,
                  ),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.phone,
                  inputFormatters: _digitsOnly,
                  textInputAction: TextInputAction.done,
                  onChanged: (String _) => _emit(),
                  onTap: widget.onFieldTapped,
                  decoration: InputDecoration(
                    hintText: widget.hint ?? _localPlaceholders[_code],
                    hintStyle: AppTypography.body.copyWith(
                      color: palette.textDisabled,
                    ),
                    counterText: '',
                  ),
                  style: AppTypography.body.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
