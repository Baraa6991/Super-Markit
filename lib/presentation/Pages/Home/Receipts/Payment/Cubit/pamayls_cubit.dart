// import 'package:flutter_bloc/flutter_bloc.dart';

// class PaymentCubit extends Cubit<List<String>> {
//   PaymentCubit() : super([]);

//   void addPayment() {
//     final updated = List<String>.from(state);
//     updated.add('');
//     // ignore: avoid_print
//     print("➕ [PaymentCubit] addPayment -> $updated");
//     emit(updated);
//   }

//   void removePayment(int index) {
//     final updated = List<String>.from(state);
//     if (index >= 0 && index < updated.length) {
//       updated.removeAt(index);
//       // ignore: avoid_print
//       print("🗑 [PaymentCubit] removePayment[$index] -> $updated");
//       emit(updated);
//     }
//   }

//   void updatePayment(int index, String value) {
//     final updated = List<String>.from(state);
//     if (index >= 0 && index < updated.length) {
//       updated[index] = value;
//       // ignore: avoid_print
//       print("✏️ [PaymentCubit] updatePayment[$index]=$value -> $updated");
//       emit(updated);
//     }
//   }
// }