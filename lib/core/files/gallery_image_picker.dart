import 'package:image_picker/image_picker.dart';

/// Picks a full-resolution image from the system gallery so barcodes/QR codes
/// can be decoded from it (screenshots, shared pictures).
abstract class GalleryImagePicker {
  Future<String?> pickFromGallery();
}

class DeviceGalleryImagePicker implements GalleryImagePicker {
  const DeviceGalleryImagePicker();

  @override
  Future<String?> pickFromGallery() async {
    final XFile? picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    return picked?.path;
  }
}
