abstract class ProfileEditState {}

class ProfileEditInitial extends ProfileEditState {}

class ProfileEditLoading extends ProfileEditState {}

class ProfileEditSuccess extends ProfileEditState {
  final String message;
  final String? imageUrl;

  ProfileEditSuccess({required this.message, this.imageUrl});
}

class ProfileEditError extends ProfileEditState {
  final String message;
  ProfileEditError({required this.message});
}
