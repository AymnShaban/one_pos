import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'keyboard_accessory_bar.dart';
import 'keyboard_focus.dart';

class AppKeyboardScope extends StatefulWidget {
  const AppKeyboardScope({super.key, required this.child});

  final Widget child;

  static const double swipeDismissDistance = 32;

  @override
  State<AppKeyboardScope> createState() => _AppKeyboardScopeState();
}

typedef _Accessory = ({bool navigation, bool hasPrevious, bool hasNext});

class _AppKeyboardScopeState extends State<AppKeyboardScope>
    with WidgetsBindingObserver {
  late final _TapTracker _taps = _TapTracker();
  late final Map<Type, Action<Intent>> _actions = {
    EditableTextTapOutsideIntent: _TapDownOutsideAction(_taps),
    EditableTextTapUpOutsideIntent: _TapUpOutsideAction(_taps),
  };

  _Accessory? _accessory;
  double _swipeDown = 0;
  double _lastInset = 0;

  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;
  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onFocusChanged() {
    final next = _isIOS ? _accessoryFor(KeyboardFocus.focusedEditable) : null;
    if (next != _accessory && mounted) setState(() => _accessory = next);
  }

  _Accessory? _accessoryFor(FocusNode? node) {
    final editable = KeyboardFocus.editableOf(node);
    if (node == null || editable == null) return null;
    final peers = KeyboardFocus.peersOf(node);
    final navigation = peers.length > 1;
    final needsDone =
        KeyboardFocus.lacksReturnKey(editable) || editable.maxLines != 1;
    if (!navigation && !needsDone) return null;
    final i = peers.indexOf(node);
    return (
      navigation: navigation,
      hasPrevious: i > 0,
      hasNext: i < peers.length - 1,
    );
  }

  double _bottomInset() {
    final view = View.maybeOf(context);
    return view == null ? 0 : view.viewInsets.bottom / view.devicePixelRatio;
  }

  @override
  void didChangeMetrics() {
    if (!_isAndroid) return;
    final inset = _bottomInset();
    final wasOpen = _lastInset > 0;
    _lastInset = inset;
    if (!wasOpen || inset > 0) return;
    final node = KeyboardFocus.focusedEditable;
    if (node == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _bottomInset() == 0 && node.hasPrimaryFocus) {
        node.unfocus();
      }
    });
  }

  bool _onScroll(ScrollNotification n) {
    if (!_isIOS || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollStartNotification) _swipeDown = 0;
    final drag = switch (n) {
      ScrollUpdateNotification(:final dragDetails) => dragDetails,
      OverscrollNotification(:final dragDetails) => dragDetails,
      _ => null,
    };
    if (drag == null) return false;
    _swipeDown = math.max(0, _swipeDown + drag.delta.dy);
    if (_swipeDown < AppKeyboardScope.swipeDismissDistance) return false;
    _swipeDown = 0;
    final insideField =
        n.context?.findAncestorStateOfType<EditableTextState>() != null;
    if (!insideField) KeyboardFocus.dismiss();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final accessory = _accessory;
    final showBar = accessory != null && keyboard > 0;
    return Actions(
      actions: _actions,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaQuery(
              data: showBar
                  ? media.copyWith(
                      viewInsets: media.viewInsets.copyWith(
                        bottom: keyboard + KeyboardAccessoryBar.height,
                      ),
                    )
                  : media,
              child: widget.child,
            ),
            if (showBar)
              Positioned(
                left: 0,
                right: 0,
                bottom: keyboard,
                child: KeyboardAccessoryBar(
                  showNavigation: accessory.navigation,
                  onPrevious: accessory.hasPrevious
                      ? () => KeyboardFocus.move(forward: false)
                      : null,
                  onNext: accessory.hasNext
                      ? () => KeyboardFocus.move(forward: true)
                      : null,
                  onDone: KeyboardFocus.dismiss,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TapTracker {
  int? _pointer;
  Offset _downAt = Offset.zero;

  void down(PointerDownEvent event) {
    _pointer = event.pointer;
    _downAt = event.position;
  }

  bool isTap(PointerUpEvent event) {
    final tap =
        event.pointer == _pointer &&
        (event.position - _downAt).distance <= kTouchSlop;
    _pointer = null;
    return tap;
  }
}

class _TapDownOutsideAction
    extends ContextAction<EditableTextTapOutsideIntent> {
  _TapDownOutsideAction(this._taps);

  final _TapTracker _taps;

  @override
  Object? invoke(EditableTextTapOutsideIntent intent, [BuildContext? context]) {
    _taps.down(intent.pointerDownEvent);
    final fallback = callingAction;
    return fallback is ContextAction<EditableTextTapOutsideIntent>
        ? fallback.invoke(intent, context)
        : fallback?.invoke(intent);
  }
}

class _TapUpOutsideAction
    extends ContextAction<EditableTextTapUpOutsideIntent> {
  _TapUpOutsideAction(this._taps);

  final _TapTracker _taps;

  @override
  Object? invoke(
    EditableTextTapUpOutsideIntent intent, [
    BuildContext? context,
  ]) {
    if (_taps.isTap(intent.pointerUpEvent) && intent.focusNode.hasFocus) {
      intent.focusNode.unfocus();
    }
    return null;
  }
}
