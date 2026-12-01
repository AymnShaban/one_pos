import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionText extends StatelessWidget {
  const AppVersionText({super.key, this.prefix, required this.style});

  final String? prefix;
  final TextStyle style;

  static final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        final version = info == null
            ? ''
            : 'v${info.version}${info.buildNumber.isEmpty ? '' : ' (${info.buildNumber})'}';
        final text = prefix == null || version.isEmpty
            ? version
            : '$prefix · $version';
        return Text(
          text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: style,
        );
      },
    );
  }
}
