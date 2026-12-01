import '../../../item_movement_balance_import.dart';

abstract class MaterialGroupMotionReportSourceEvent extends Equatable {
  const MaterialGroupMotionReportSourceEvent();

  @override
  List<Object?> get props => [];
}

class LoadMaterialGroupMotionReportSources
    extends MaterialGroupMotionReportSourceEvent {
  const LoadMaterialGroupMotionReportSources({this.forceRefresh = false});

  final bool forceRefresh;

  @override
  List<Object?> get props => [forceRefresh];
}

class SelectMaterialGroupMotionReportSource
    extends MaterialGroupMotionReportSourceEvent {
  final int frmNum;

  const SelectMaterialGroupMotionReportSource({required this.frmNum});

  @override
  List<Object?> get props => [frmNum];
}
