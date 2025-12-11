import 'dart:io';
import 'package:flutter/material.dart';

class ProfileImageProvider extends ChangeNotifier {
  String? _imagePath;
  File? _imageFile;

  File? get imageFile => _imageFile;
  String? get imagePath => _imagePath;

  void updateProfileImage(String path) {
    _imagePath = path;
    _imageFile = File(path);
    notifyListeners();
  }

  ImageProvider getProfileImage() {
    if (_imageFile != null && _imageFile!.existsSync()) {
      return FileImage(_imageFile!);
    }
    return const AssetImage('assets/profile.jpg');
  }
}