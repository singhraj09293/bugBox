import 'package:equatable/equatable.dart';

enum ExportStatus { idle, working, success, empty, denied, failure }

class ExportState extends Equatable {
  final ExportStatus status;
  final String? message;
  const ExportState(this.status, [this.message]);
  @override
  List<Object?> get props => [status, message];
}