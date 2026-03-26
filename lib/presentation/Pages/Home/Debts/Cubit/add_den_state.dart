abstract class AddDenState {}

class AddDenInitial extends AddDenState {}

class AddDenLoading extends AddDenState {}

class AddDenSuccess extends AddDenState {}

class AddDenError extends AddDenState {
  final String masseg;
  AddDenError({required this.masseg});
}
