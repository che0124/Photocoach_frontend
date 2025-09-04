import 'package:flutter/material.dart';
import 'package:photo_coach/controllers/gallery_controller.dart';
import 'package:provider/provider.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  List<String> imageUrls = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    final controller = context.read<GalleryController>();
    controller.fetchImages();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GalleryController>();

    return Scaffold(
      appBar: AppBar(title: const Text("作品集")),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : controller.imageUrls.isEmpty
          ? const Center(child: Text("尚無作品"))
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: controller.imageUrls.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                return Image.network(controller.imageUrls[index]);
              },
            ),
    );
  }
}
