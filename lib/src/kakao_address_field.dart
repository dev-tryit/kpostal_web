import 'package:flutter/widgets.dart';

import '../model/kakao_address.dart';
import 'constants.dart';
import 'show_kakao_address.dart';

/// Builds the visible part of a [KakaoAddressField].
///
/// [address] is the current value or `null`. Call [openSearch] to open the
/// search, for example from the `onTap` of your own `TextFormField`.
typedef KakaoAddressFieldBuilder = Widget Function(
  BuildContext context,
  KakaoAddress? address,
  VoidCallback openSearch,
);

/// A form field that opens the address search when tapped and shows the
/// picked road name address.
///
/// The search opens with [showKakaoAddressSearch], so it is a bottom sheet on
/// narrow screens and a dialog on wide ones.
///
/// ```dart
/// KakaoAddressField(
///   onChanged: (address) => _address = address,
/// )
/// ```
///
/// To match your design system, pass [builder] and call `openSearch` from your
/// own widget.
class KakaoAddressField extends StatefulWidget {
  /// Creates a field that opens the address search on tap.
  const KakaoAddressField({
    super.key,
    required this.onChanged,
    this.initialValue,
    this.hintText = '주소 검색',
    this.title = '주소 검색',
    this.closeLabel = '닫기',
    this.scriptUrl = kDefaultPostcodeScriptUrl,
    this.builder,
  });

  /// Called with the picked address. Not called when the user closes the
  /// search without picking.
  final ValueChanged<KakaoAddress> onChanged;

  /// The address shown before the user picks one.
  final KakaoAddress? initialValue;

  /// Text shown while no address is picked.
  final String hintText;

  /// Title of the search dialog or sheet.
  final String title;

  /// Label of the close button.
  final String closeLabel;

  /// Where the Kakao Postcode script is loaded from.
  final String scriptUrl;

  /// Replaces the default look. See [KakaoAddressFieldBuilder].
  final KakaoAddressFieldBuilder? builder;

  @override
  State<KakaoAddressField> createState() => _KakaoAddressFieldState();
}

class _KakaoAddressFieldState extends State<KakaoAddressField> {
  KakaoAddress? _address;

  @override
  void initState() {
    super.initState();
    _address = widget.initialValue;
  }

  Future<void> _openSearch() async {
    final picked = await showKakaoAddressSearch(
      context,
      title: widget.title,
      closeLabel: widget.closeLabel,
      scriptUrl: widget.scriptUrl,
    );
    if (picked == null || !mounted) return;
    setState(() => _address = picked);
    widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final builder = widget.builder;
    if (builder != null) return builder(context, _address, _openSearch);
    final address = _address;
    final text = address == null
        ? widget.hintText
        : '(${address.postCode}) ${address.roadAddress}';
    return Semantics(
      button: true,
      label: text,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _openSearch,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF8A8A8A)),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: address == null
                    ? const Color(0xFF6B6B6B)
                    : const Color(0xFF1F1F1F),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
