import 'package:supermarkit/presentation/Pages/Home/Profil/Model/profile_model.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileSuccess extends ProfileState {
  final ProfileResponse profileResponse;

  ProfileSuccess({required this.profileResponse});
}

class ProfileLoading extends ProfileState {}

class ProfileError extends ProfileState {
  final String masseg;
  ProfileError({required this.masseg});
}
