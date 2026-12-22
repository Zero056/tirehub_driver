import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'common.dart';
import 'server_sheet.dart';
import 'tire_art.dart';

/// Asphalt header with a large cropped tire, used on the sign-in screen.
class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: ColoredBox(
          color: Road.asphalt,
          child: Stack(children: [
            const PositionedDirectional(end: -90, bottom: -90, child: TireArt(size: 300, marking: '205/55R16 91V')),
            SafeArea(
              bottom: false,
              // Grows with the text when the phone uses a large font size.
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 260),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Align(alignment: AlignmentDirectional.centerEnd, child: LanguageButton(color: Colors.white)),
                    const SizedBox(height: 72),
                    SizedBox(
                      width: 180,
                      child: GestureDetector(
                        onLongPress: () => showServerSheet(context), // the only way in for live builds, see ServerLink
                        child: Text(title, style: context.text.headlineMedium?.copyWith(color: Colors.white, fontSize: 32)),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 180,
                        child: Text(subtitle!, style: context.text.bodyLarge?.copyWith(color: const Color(0xFFD3DCE2))),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
}
