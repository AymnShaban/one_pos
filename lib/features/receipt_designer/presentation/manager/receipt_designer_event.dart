part of 'receipt_designer_bloc.dart';

sealed class ReceiptDesignerEvent {
  ReceiptDesignerEvent() {
    _done.future.ignore();
  }

  final Completer<void> _done = Completer<void>();

  Future<void> get done => _done.future;
}

final class ReceiptDesignerLoadRequested extends ReceiptDesignerEvent {}

final class ReceiptDesignerElementSelected extends ReceiptDesignerEvent {
  ReceiptDesignerElementSelected(this.id);
  final String? id;
}

final class ReceiptDesignerPaperWidthChanged extends ReceiptDesignerEvent {
  ReceiptDesignerPaperWidthChanged(this.paperWidth);
  final ReceiptPaperWidth paperWidth;
}

final class ReceiptDesignerVisibilityToggled extends ReceiptDesignerEvent {
  ReceiptDesignerVisibilityToggled(this.id);
  final String id;
}

final class ReceiptDesignerSelectedElementUpdated extends ReceiptDesignerEvent {
  ReceiptDesignerSelectedElementUpdated({
    this.align,
    this.fontSize,
    this.bold,
    this.customText,
    this.logoHeight,
    this.spacing,
  });
  final ReceiptAlign? align;
  final double? fontSize;
  final bool? bold;
  final String? customText;
  final double? logoHeight;
  final int? spacing;
}

final class ReceiptDesignerElementAdded extends ReceiptDesignerEvent {
  ReceiptDesignerElementAdded(this.type);
  final ReceiptElementType type;
}

final class ReceiptDesignerElementRemoved extends ReceiptDesignerEvent {
  ReceiptDesignerElementRemoved(this.id);
  final String id;
}

final class ReceiptDesignerElementDuplicated extends ReceiptDesignerEvent {
  ReceiptDesignerElementDuplicated(this.id);
  final String id;
}

final class ReceiptDesignerRowsReordered extends ReceiptDesignerEvent {
  ReceiptDesignerRowsReordered(this.oldIndex, this.newIndex);
  final int oldIndex;
  final int newIndex;
}

final class ReceiptDesignerRowColumnCountChanged extends ReceiptDesignerEvent {
  ReceiptDesignerRowColumnCountChanged(this.rowId, this.count);
  final String rowId;
  final int count;
}

final class ReceiptDesignerRowColumnFlexChanged extends ReceiptDesignerEvent {
  ReceiptDesignerRowColumnFlexChanged(this.rowId, this.flexes);
  final String rowId;
  final List<int> flexes;
}

final class ReceiptDesignerElementMoved extends ReceiptDesignerEvent {
  ReceiptDesignerElementMoved(
    this.elementId,
    this.toRowId,
    this.toColumnIndex, {
    this.toElementIndex,
  });
  final String elementId;
  final String toRowId;
  final int toColumnIndex;
  final int? toElementIndex;
}

final class ReceiptDesignerElementMovedToNewRow extends ReceiptDesignerEvent {
  ReceiptDesignerElementMovedToNewRow(this.elementId, {required this.below});
  final String elementId;
  final bool below;
}

final class ReceiptDesignerElementSpacingChanged extends ReceiptDesignerEvent {
  ReceiptDesignerElementSpacingChanged(this.units);
  final int units;
}

final class ReceiptDesignerCompanyUpdated extends ReceiptDesignerEvent {
  ReceiptDesignerCompanyUpdated(this.company);
  final CompanyReceiptConfig company;
}

final class ReceiptDesignerCustomLogoRemoved extends ReceiptDesignerEvent {}

final class ReceiptDesignerSaveRequested extends ReceiptDesignerEvent {}

final class ReceiptDesignerDraftSaveRequested extends ReceiptDesignerEvent {}

final class ReceiptDesignerActivateRequested extends ReceiptDesignerEvent {}

final class ReceiptDesignerResetRequested extends ReceiptDesignerEvent {}
