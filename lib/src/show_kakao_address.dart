import 'package:flutter/widgets.dart';

import '../model/kakao_address.dart';
import '../widget/kakao_address_widget.dart';
import 'constants.dart';

const Color _barrierColor = Color(0x8A000000);
const Color _surfaceColor = Color(0xFFFFFFFF);
const Color _textColor = Color(0xFF1F1F1F);
const Color _dividerColor = Color(0xFFE6E6E6);

/// Screen width below which [showKakaoAddressSearch] uses a bottom sheet.
const double kKakaoAddressSheetBreakpoint = 600;

/// Opens the address search in the form that fits the screen.
///
/// Uses [showKakaoAddressBottomSheet] when the screen is narrower than
/// [kKakaoAddressSheetBreakpoint], and [showKakaoAddressDialog] otherwise.
/// Returns the picked address, or `null` when the user closes the search.
///
/// ```dart
/// final address = await showKakaoAddressSearch(context);
/// ```
Future<KakaoAddress?> showKakaoAddressSearch(
  BuildContext context, {
  String title = '주소 검색',
  String closeLabel = '닫기',
  String scriptUrl = kDefaultPostcodeScriptUrl,
}) {
  final narrow =
      MediaQuery.sizeOf(context).width < kKakaoAddressSheetBreakpoint;
  return narrow
      ? showKakaoAddressBottomSheet(
          context,
          title: title,
          closeLabel: closeLabel,
          scriptUrl: scriptUrl,
        )
      : showKakaoAddressDialog(
          context,
          title: title,
          closeLabel: closeLabel,
          scriptUrl: scriptUrl,
        );
}

/// Opens the address search in a centered dialog.
///
/// Returns the picked address, or `null` when the user closes the dialog.
///
/// ```dart
/// final address = await showKakaoAddressDialog(context);
/// if (address != null) print(address.roadAddress);
/// ```
Future<KakaoAddress?> showKakaoAddressDialog(
  BuildContext context, {
  String title = '주소 검색',
  String closeLabel = '닫기',
  double maxWidth = 520,
  double maxHeight = 640,
  bool barrierDismissible = true,
  String scriptUrl = kDefaultPostcodeScriptUrl,
}) {
  return showGeneralDialog<KakaoAddress>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: closeLabel,
    barrierColor: _barrierColor,
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (context, _, __) => SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
            child: _AddressPanel(
              title: title,
              closeLabel: closeLabel,
              scriptUrl: scriptUrl,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// Opens the address search in a sheet that slides up from the bottom.
///
/// Works well on mobile web. Returns the picked address, or `null` when the
/// user closes the sheet.
Future<KakaoAddress?> showKakaoAddressBottomSheet(
  BuildContext context, {
  String title = '주소 검색',
  String closeLabel = '닫기',
  double heightFactor = 0.9,
  double maxWidth = 640,
  bool barrierDismissible = true,
  String scriptUrl = kDefaultPostcodeScriptUrl,
}) {
  return showGeneralDialog<KakaoAddress>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: closeLabel,
    barrierColor: _barrierColor,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (context, _, __) => Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        heightFactor: heightFactor,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: _AddressPanel(
            title: title,
            closeLabel: closeLabel,
            scriptUrl: scriptUrl,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      ),
      child: child,
    ),
  );
}

class _AddressPanel extends StatelessWidget {
  const _AddressPanel({
    required this.title,
    required this.closeLabel,
    required this.scriptUrl,
    required this.borderRadius,
  });

  final String title;
  final String closeLabel;
  final String scriptUrl;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    // The modal barrier's semantics node covers the whole screen. Flutter Web
    // places semantics nodes above platform views, so with accessibility on
    // that node would swallow clicks meant for the Kakao iframe. Blocking the
    // semantics painted before this panel removes it. The close button stays.
    return BlockSemantics(child: _buildPanel(context));
  }

  Widget _buildPanel(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: _surfaceColor,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: _textColor,
            fontSize: 16,
            decoration: TextDecoration.none,
          ),
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Semantics(
                      button: true,
                      label: closeLabel,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => Navigator.of(context).pop(),
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Center(
                              child: Text('✕', style: TextStyle(fontSize: 18)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(
                height: 1,
                width: double.infinity,
                child: ColoredBox(color: _dividerColor),
              ),
              Expanded(
                child: KakaoAddressWidget(
                  scriptUrl: scriptUrl,
                  onComplete: (address) =>
                      Navigator.of(context).pop<KakaoAddress>(address),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
