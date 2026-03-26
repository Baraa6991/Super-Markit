abstract class AddCatogaryState {}

/// 🟢 الحالة الابتدائية
class AddCatogaryInitial extends AddCatogaryState {}

/// 🟡 حالة التحميل (عند إرسال الطلب)
class AddCatogaryLoading extends AddCatogaryState {}

/// 🟢 حالة النجاح مع رسالة
class AddCatogarySuccess extends AddCatogaryState {
  final String masseg;
  AddCatogarySuccess({required this.masseg});
}

/// 🔴 حالة الخطأ مع رسالة
class AddCatogaryError extends AddCatogaryState {
  final String masseg;
  AddCatogaryError({required this.masseg});
}
