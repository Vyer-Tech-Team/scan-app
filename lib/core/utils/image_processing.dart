import 'dart:typed_data';
import 'dart:isolate';
import 'package:image/image.dart' as img;

class ImageProcessing {
  ImageProcessing._();

  static Future<Uint8List> enhance(Uint8List imageBytes) async {
    return Isolate.run(() => _enhanceSync(imageBytes));
  }

  static Uint8List _enhanceSync(Uint8List imageBytes) {
    var image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;
    image = img.grayscale(image);
    image = img.adjustColor(image, contrast: 1.3);
    image = img.convolution(image, filter: [0, -1, 0, -1, 5, -1, 0, -1, 0]);
    return Uint8List.fromList(img.encodeJpg(image, quality: 95));
  }

  static Future<Uint8List> binarize(Uint8List imageBytes, {int threshold = 128}) async {
    return Isolate.run(() => _binarizeSync(imageBytes, threshold));
  }

  static Uint8List _binarizeSync(Uint8List imageBytes, int threshold) {
    var image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;
    image = img.grayscale(image);
    image = img.luminanceThreshold(image, threshold: threshold / 255.0);
    return Uint8List.fromList(img.encodePng(image));
  }

  static Uint8List cropToZone(Uint8List imageBytes, double left, double top, double width, double height) {
    final image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;
    final x = (left * image.width).round();
    final y = (top * image.height).round();
    final w = (width * image.width).round();
    final h = (height * image.height).round();
    final cropped = img.copyCrop(image, x: x, y: y, width: w, height: h);
    return Uint8List.fromList(img.encodeJpg(cropped, quality: 95));
  }
}
