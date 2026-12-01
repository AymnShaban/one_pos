import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../data/models/assistant_media.dart';
import 'chat_ui_support.dart';
import 'assistant_avatar.dart';
import 'sent_image.dart';

const double chatBubbleRadius = 16;
const double chatTailRadius = 4;

const List<BoxShadow> chatBubbleShadow = [
  BoxShadow(color: Color(0x1416294D), blurRadius: 12, offset: Offset(0, 3)),
];

class AssistantBubble extends StatelessWidget {
  const AssistantBubble({
    super.key,
    required this.children,
    required this.time,
  });

  final List<Widget> children;
  final DateTime? time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  constraints: BoxConstraints(maxWidth: 560.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    border: Border.all(color: AppColors.line),
                    boxShadow: chatBubbleShadow,
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(chatBubbleRadius),
                      topEnd: Radius.circular(chatBubbleRadius),
                      bottomStart: Radius.circular(chatTailRadius),
                      bottomEnd: Radius.circular(chatBubbleRadius),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _spaced(children),
                  ),
                ),
              ),
              SizedBox(width: 6.w),
              const AssistantAvatar(),
            ].reversed.toList(),
          ),
          if (time != null) ChatTimestamp(time!, startPadding: 44),
        ],
      ),
    );
  }

  static List<Widget> _spaced(List<Widget> c) => c.isEmpty
      ? const []
      : List.generate(
          c.length * 2 - 1,
          (i) => i.isOdd ? const SizedBox(height: 10) : c[i ~/ 2],
        );
}

class UserBubble extends StatelessWidget {
  const UserBubble({
    super.key,
    required this.text,
    required this.time,
    this.images = const [],
  });

  final String text;
  final DateTime? time;

  final List<AssistantImage> images;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 12.h),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          constraints: BoxConstraints(maxWidth: 520.w),
          margin: EdgeInsetsDirectional.only(start: 48.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
          decoration: const BoxDecoration(
            color: AppColors.mainAppColor,
            boxShadow: chatBubbleShadow,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(chatBubbleRadius),
              topEnd: Radius.circular(chatBubbleRadius),
              bottomStart: Radius.circular(chatBubbleRadius),
              bottomEnd: Radius.circular(chatTailRadius),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (images.isNotEmpty)
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(
                    images.length,
                    (i) => SentImage(
                      key: ValueKey('ai_user_image_$i'),
                      image: images[i],
                      size: images.length == 1 ? 180 : 96,
                    ),
                  ),
                ),
              if (images.isNotEmpty && text.isNotEmpty) SizedBox(height: 8.h),
              if (text.isNotEmpty)
                Text(
                  text,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.whiteColor,
                    height: 1.5,
                  ),
                ),
            ],
          ),
        ),
        if (time != null) ChatTimestamp(time!),
      ],
    ),
  );
}

class ChatTimestamp extends StatelessWidget {
  const ChatTimestamp(this.time, {super.key, this.startPadding = 0});

  final DateTime time;
  final double startPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(top: 4, start: startPadding, end: 4),
    child: ChatUi.ltr(
      ChatUi.time(time),
      AppTextTheme.labelSmall.copyWith(color: AppColors.textMuted),
    ),
  );
}
