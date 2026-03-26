abstract class AddClassfifationState {}

class AddClassfifcationInitial extends AddClassfifationState {}

class AddClassfifcationSuccess extends AddClassfifationState {
  final String masseg;
  AddClassfifcationSuccess({required this.masseg});
}

class AddClassfifcationLoading extends AddClassfifationState {}

class AddClassfifcationError extends AddClassfifationState {
  final String masseg;
  AddClassfifcationError({required this.masseg});
}
