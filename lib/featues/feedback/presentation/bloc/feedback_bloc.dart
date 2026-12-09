import 'package:bug_box/featues/feedback/data/feedback_device_info.dart';
import 'package:bug_box/featues/feedback/data/media_storage_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../domain/feedback_entry.dart';
import '../../domain/feedback_repository.dart';
import 'feedback_event.dart';
import 'feedback_state.dart';

class FeedbackBloc extends Bloc<FeedbackEvent, FeedbackState> {
  final FeedbackRepository _repo;
  final AuthRepository _auth;
  final DeviceInfoService _device;
  final MediaStorageService _storage;

  FeedbackBloc(this._repo, this._auth, this._device, this._storage)
    : super(const FeedbackState()) {
    on<DetailsSubmitted>(
      (e, emit) => emit(
        state.copyWith(name: e.name, email: e.email, contact: e.contact),
      ),
    );

    on<DescriptionSubmitted>(
      (e, emit) =>
          emit(state.copyWith(issue: e.issue, description: e.description)),
    );

    on<MediaAdded>((e, emit) async {
      final savedPath = await _storage.saveCopy(e.uri); // permanent copy
      emit(
        state.copyWith(
          media: [
            ...state.media,
            MediaItem(uri: savedPath, type: e.type),
          ],
        ),
      );
    });

    on<MediaRemoved>((e, emit) {
      final list = [...state.media]..removeAt(e.index);
      emit(state.copyWith(media: list));
    });

    on<FeedbackSubmitted>(_onSubmit);
    on<FeedbackReset>((e, emit) => emit(const FeedbackState()));
  }

  Future<void> _onSubmit(
    FeedbackSubmitted e,
    Emitter<FeedbackState> emit,
  ) async {
    emit(state.copyWith(status: FeedbackStatus.saving));
    try {
      await _repo.saveFeedback(
        FeedbackEntry(
          ownerEmail: _auth.currentUser?.email ?? '',
          name: state.name,
          email: state.email,
          contact: state.contact,
          issue: state.issue,
          description: state.description,
          deviceInfo: await _device.describe(),
          createdAt: DateTime.now(),
          media: state.media,
        ),
      );
      emit(state.copyWith(status: FeedbackStatus.success));
    } catch (_) {
      emit(
        state.copyWith(
          status: FeedbackStatus.failure,
          error: 'Could not save feedback. Please try again.',
        ),
      );
    }
  }
}
