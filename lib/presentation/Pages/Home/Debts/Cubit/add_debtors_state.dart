

import 'package:equatable/equatable.dart';

class AddDebtorUIState extends Equatable {
  final String name;
  final int isBlocked;
  final bool isLoading;
  final bool isSuccess;
  final String error;

  const AddDebtorUIState({
    required this.name,
    required this.isBlocked,
    required this.isLoading,
    required this.isSuccess,
    required this.error,
  });

  factory AddDebtorUIState.initial() {
    return const AddDebtorUIState(
      name: '',
      isBlocked: 0,
      isLoading: false,
      isSuccess: false,
      error: '',
    );
  }

  AddDebtorUIState copyWith({
    String? name,
    int? isBlocked,
    bool? isLoading,
    bool? isSuccess,
    String? error,
  }) {
    return AddDebtorUIState(
      name: name ?? this.name,
      isBlocked: isBlocked ?? this.isBlocked,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [name, isBlocked, isLoading, isSuccess, error];
}
