import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

List<Permission> bluetoothPrinterPermissions({TargetPlatform? platform}) =>
    (platform ?? defaultTargetPlatform) == TargetPlatform.iOS
    ? [Permission.bluetooth]
    : [Permission.bluetoothConnect, Permission.bluetoothScan];
