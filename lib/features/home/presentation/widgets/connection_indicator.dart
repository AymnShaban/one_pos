import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/network/connection_status_bloc.dart';

class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({super.key, this.create});

  final ConnectionStatusBloc Function()? create;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConnectionStatusBloc>(
      create: (_) => create?.call() ?? ConnectionStatusBloc(),
      child: BlocBuilder<ConnectionStatusBloc, bool>(
        builder: (context, isOnline) {
          final status = isOnline
              ? 'home.connected'.tr()
              : 'home.disconnected'.tr();
          return Tooltip(
            message: status,
            child: Row(
              key: ValueKey('connection_indicator_$isOnline'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white70, fontSize: 11.sp),
                  ),
                ),
                SizedBox(width: 6.w),
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isOnline ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
