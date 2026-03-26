abstract class AddCenterState {}

class AddCenterInitial extends AddCenterState {}

class AddCenterSuccess extends AddCenterState {}

class AddCenterLoading extends AddCenterState {}

class AddCenterError extends AddCenterState {
  final String masseg;
  AddCenterError({required this.masseg});
}
