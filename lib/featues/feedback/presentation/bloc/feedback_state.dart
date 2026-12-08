import 'package:equatable/equatable.dart';
import '../../domain/feedback_entry.dart';

enum FeedbackStatus { editing, saving, success, failure }

class FeedbackState extends Equatable {
  final String name, email, contact, issue, description;
  final List<MediaItem> media;
  final FeedbackStatus status;
  final String? error;

  const FeedbackState({
    this.name = '',
    this.email = '',
    this.contact = '',
    this.issue = '',
    this.description = '',
    this.media = const [],
    this.status = FeedbackStatus.editing,
    this.error,
  });

 
  FeedbackState copyWith({
    String? name,
    String? email,
    String? contact,
    String? issue,
    String? description,
    List<MediaItem>? media,
    FeedbackStatus? status,
    String? error,
  }) {
    return FeedbackState(
      name: name ?? this.name,
      email: email ?? this.email,
      contact: contact ?? this.contact,
      issue: issue ?? this.issue,
      description: description ?? this.description,
      media: media ?? this.media,
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    name,
    email,
    contact,
    issue,
    description,
    media,
    status,
    error,
  ];
}
