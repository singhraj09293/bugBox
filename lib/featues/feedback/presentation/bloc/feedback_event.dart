import 'package:equatable/equatable.dart';

abstract class FeedbackEvent extends Equatable {
  const FeedbackEvent();
  @override
  List<Object?> get props => [];
}

class DetailsSubmitted extends FeedbackEvent {
  final String name, email, contact;
  const DetailsSubmitted({
    required this.name,
    required this.email,
    required this.contact,
  });
  @override
  List<Object?> get props => [name, email, contact];
}

class DescriptionSubmitted extends FeedbackEvent {
  final String issue, description;
  const DescriptionSubmitted({required this.issue, required this.description});
  @override
  List<Object?> get props => [issue, description];
}

class MediaAdded extends FeedbackEvent {
  final String uri, type;
  const MediaAdded({required this.uri, required this.type});
  @override
  List<Object?> get props => [uri, type];
}

class MediaRemoved extends FeedbackEvent {
  final int index;
  const MediaRemoved(this.index);
  @override
  List<Object?> get props => [index];
}

class FeedbackSubmitted extends FeedbackEvent {}

class FeedbackReset extends FeedbackEvent {}
