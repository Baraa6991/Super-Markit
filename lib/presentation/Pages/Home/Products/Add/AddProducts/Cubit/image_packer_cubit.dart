import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickerCubit extends Cubit<List<File>> {
  ImagePickerCubit() : super([]);

  final ImagePicker _picker = ImagePicker();

  Future<void> pickImages() async {
    final List<XFile>? pickedFiles = await _picker.pickMultiImage(imageQuality: 80);
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      emit(pickedFiles.map((file) => File(file.path)).toList());
    }
  }

  void clearImages() {
    emit([]);
  }
}
