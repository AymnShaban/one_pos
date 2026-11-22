import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helper/helper.dart';
import '../../data_source/nfc_activation_reader.dart';
import '../../helper/activation_code_parser.dart';

/// Bottom sheet that drives an NFC read session and resolves to a **normalized**
/// activation code, or `null` when cancelled / failed.
///
/// It owns the [NfcActivationReader] lifecycle and stops the session when
/// dismissed, so camera/NFC resources are always released. Reading a tag does
/// not activate anything — the returned code is placed in the manual field and
/// still submitted through the existing backend validation.
class NfcActivationSheet extends StatefulWidget {
  const NfcActivationSheet({super.key});

  /// Opens the sheet and resolves to a normalized activation code, or null.
  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const NfcActivationSheet(),
    );
  }

  @override
  State<NfcActivationSheet> createState() => _NfcActivationSheetState();
}

class _NfcActivationSheetState extends State<NfcActivationSheet> {
  final NfcActivationReader _reader = NfcActivationReader();
  String? _errorKey;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  Future<void> _startSession() async {
    setState(() {
      _errorKey = null;
      _checking = true;
    });

    final available = await _reader.isAvailable();
    if (!mounted) return;
    if (!available) {
      setState(() {
        _errorKey = 'auth.nfc_unavailable';
        _checking = false;
      });
      return;
    }

    setState(() => _checking = false);

    await _reader.start(
      onRead: (raw) {
        if (!mounted) return;
        final code = parseActivationCode(raw);
        if (code == null) {
          setState(() => _errorKey = 'auth.invalid_activation_code');
        } else {
          Navigator.of(context).pop(code);
        }
      },
      onError: (status) {
        if (!mounted) return;
        setState(() {
          _errorKey = status == NfcReadStatus.unavailable
              ? 'auth.nfc_unavailable'
              : 'auth.nfc_read_error';
        });
      },
    );
  }

  @override
  void dispose() {
    _reader.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _errorKey != null;
    final accent = hasError ? AppColors.red : AppColors.blue;

    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: AppColors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 24.h),
          Container(
            width: 96.w,
            height: 96.w,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasError ? Icons.error_outline_rounded : Icons.contactless_rounded,
              color: accent,
              size: 46.sp,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'auth.nfc_activation'.tr(),
            style: AppTextTheme.titleSmallBold.copyWith(color: AppColors.black),
          ),
          SizedBox(height: 8.h),
          if (hasError) ...[
            Text(
              _errorKey!.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(color: AppColors.red),
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.grey),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'common.cancel'.tr(),
                      style:
                          AppTextTheme.caption.copyWith(color: AppColors.grey),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _startSession,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.mainAppColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'common.retry'.tr(),
                      style:
                          AppTextTheme.caption.copyWith(color: AppColors.white),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            Text(
              'auth.nfc_instruction'.tr(),
              textAlign: TextAlign.center,
              style: AppTextTheme.body2.copyWith(color: AppColors.grey),
            ),
            SizedBox(height: 24.h),
            if (_checking)
              CircularProgressIndicator(color: AppColors.mainAppColor)
            else
              Text(
                'auth.nfc_reading'.tr(),
                style: AppTextTheme.body2Bold.copyWith(color: AppColors.blue),
              ),
            SizedBox(height: 20.h),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'common.cancel'.tr(),
                style: AppTextTheme.body2.copyWith(color: AppColors.grey),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
