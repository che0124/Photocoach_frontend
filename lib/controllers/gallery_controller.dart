import 'package:flutter/material.dart';
import 'package:photo_coach/services/gallery_service.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class GalleryController extends ChangeNotifier {
  final GalleryService galleryService;

  GalleryController({required this.galleryService});

  List<String> imageUrls = [];
  bool isLoading = false;

  Future<void> fetchImages() async {
    isLoading = true;
    notifyListeners();

    try {
      final result = await galleryService.fetchImages();
      imageUrls = result;
    } catch (e) {
      _logger.e("載入失敗: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
