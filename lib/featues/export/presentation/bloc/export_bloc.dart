import 'package:bug_box/featues/export/data/export_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/biometric_service.dart';
import 'export_event.dart';
import 'export_state.dart';

class ExportBloc extends Bloc<ExportEvent, ExportState> {
  final BiometricService _biometric;
  final ExportService _export;

  ExportBloc(this._biometric, this._export)
    : super(const ExportState(ExportStatus.idle)) {
    on<ExportRequested>((event, emit) async {
      if (state.status == ExportStatus.working) return;
      emit(const ExportState(ExportStatus.working));

      final ok = await _biometric.authenticate(); // 1. check the owner first
      if (!ok) {
        emit(
          const ExportState(
            ExportStatus.denied,
            'Authentication failed or cancelled',
          ),
        );
        return;
      }
      try {
        final path = await _export.exportAll(); // 2. then export
        emit(
          path == null
              ? const ExportState(
                  ExportStatus.empty,
                  'No feedback to export yet',
                )
              : ExportState(ExportStatus.success, 'Saved to $path'),
        );
      } catch (_) {
        emit(
          const ExportState(
            ExportStatus.failure,
            'Export failed. Please try again.',
          ),
        );
      }
    });
  }
}
