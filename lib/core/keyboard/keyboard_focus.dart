import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class KeyboardFocus {
  static EditableText? editableOf(FocusNode? node) {
    final ctx = node?.context;
    if (ctx == null || !ctx.mounted) return null;
    final editable = ctx.findAncestorWidgetOfExactType<EditableText>();
    return editable != null && identical(editable.focusNode, node)
        ? editable
        : null;
  }

  static bool isEditable(FocusNode? node) {
    final editable = editableOf(node);
    return editable != null && !editable.readOnly && node!.canRequestFocus;
  }

  static FocusNode? get focusedEditable {
    final node = FocusManager.instance.primaryFocus;
    return isEditable(node) ? node : null;
  }

  static bool lacksReturnKey(EditableText editable) {
    final type = editable.keyboardType;
    if (type.index == TextInputType.phone.index) return true;
    return type.index == TextInputType.number.index && type.signed != true;
  }

  static List<FocusNode> peersOf(FocusNode node) {
    final scope = node.nearestScope;
    if (scope == null) return [node];
    final peers = scope.traversalDescendants
        .where((n) => identical(n, node) || isEditable(n))
        .where((n) => n.context?.findRenderObject()?.attached ?? false)
        .toList();
    if (!peers.contains(node)) peers.add(node);
    final direction =
        Directionality.maybeOf(node.context!) ?? TextDirection.ltr;
    return _readingOrder(peers, direction);
  }

  static FocusNode? neighbourOf(FocusNode node, {required bool forward}) {
    final peers = peersOf(node);
    final i = peers.indexOf(node) + (forward ? 1 : -1);
    return i >= 0 && i < peers.length ? peers[i] : null;
  }

  static bool move({required bool forward}) {
    final current = focusedEditable;
    if (current == null) return false;
    final target = neighbourOf(current, forward: forward);
    if (target == null) return false;
    target.requestFocus();
    return true;
  }

  static void nextOrDone() {
    if (!move(forward: true)) dismiss();
  }

  static void dismiss() => focusedEditable?.unfocus();

  static List<FocusNode> _readingOrder(
    List<FocusNode> nodes,
    TextDirection direction,
  ) {
    final byTop = [...nodes]..sort((a, b) => a.rect.top.compareTo(b.rect.top));
    final rows = <List<FocusNode>>[];
    for (final node in byTop) {
      if (rows.isNotEmpty && _sameRow(rows.last.first.rect, node.rect)) {
        rows.last.add(node);
      } else {
        rows.add([node]);
      }
    }
    final rtl = direction == TextDirection.rtl;
    return [
      for (final row in rows)
        ...(row..sort(
          (a, b) => rtl
              ? b.rect.right.compareTo(a.rect.right)
              : a.rect.left.compareTo(b.rect.left),
        )),
    ];
  }

  static bool _sameRow(Rect a, Rect b) {
    final overlap = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
    return overlap > math.min(a.height, b.height) / 2;
  }
}
