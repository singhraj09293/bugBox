import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String uid, name, email;
  final String? photoUrl;
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl, 
  });

  @override
  List<Object?> get props => [uid, name, email, photoUrl];
}
