import 'dart:convert';
import 'dart:typed_data';

class AssistantImage {
  const AssistantImage({
    required this.bytes,
    required this.mimeType,
    this.name = 'image',
  });

  final Uint8List bytes;
  final String mimeType;
  final String name;

  String get dataUrl => 'data:$mimeType;base64,${base64Encode(bytes)}';
}

enum ImageRejection { unsupportedType, tooLarge, tooMany, empty }

class AssistantMediaPolicy {
  const AssistantMediaPolicy({
    this.maxImagesPerMessage = 4,
    this.maxImageBytes = 4 * 1024 * 1024,
    this.maxImageDimension = 1600,
    this.imageQuality = 82,
    this.maxRecording = const Duration(seconds: 60),
  });

  final int maxImagesPerMessage;

  final int maxImageBytes;

  final double maxImageDimension;

  final int imageQuality;

  final Duration maxRecording;

  static const supportedImageTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
  };

  static String? sniffImageType(Uint8List b) {
    bool at(int offset, List<int> sig) {
      if (b.length < offset + sig.length) return false;
      for (var i = 0; i < sig.length; i++) {
        if (b[offset + i] != sig[i]) return false;
      }
      return true;
    }

    if (at(0, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (at(0, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return 'image/png';
    }
    if (at(0, const [0x52, 0x49, 0x46, 0x46]) &&
        at(8, const [0x57, 0x45, 0x42, 0x50])) {
      return 'image/webp';
    }
    if (at(4, const [0x66, 0x74, 0x79, 0x70]) && b.length >= 12) {
      final brand = String.fromCharCodes(b.sublist(8, 12));
      if (const {'heic', 'heix', 'hevc', 'heim', 'heis'}.contains(brand)) {
        return 'image/heic';
      }
      if (const {'mif1', 'msf1'}.contains(brand)) return 'image/heif';
    }
    return null;
  }

  ({AssistantImage? image, ImageRejection? rejection}) accept(
    Uint8List bytes, {
    required int alreadyAttached,
    String name = 'image',
  }) {
    if (alreadyAttached >= maxImagesPerMessage) {
      return (image: null, rejection: ImageRejection.tooMany);
    }
    if (bytes.isEmpty) return (image: null, rejection: ImageRejection.empty);
    final type = sniffImageType(bytes);
    if (type == null) {
      return (image: null, rejection: ImageRejection.unsupportedType);
    }
    if (bytes.length > maxImageBytes) {
      return (image: null, rejection: ImageRejection.tooLarge);
    }
    return (
      image: AssistantImage(bytes: bytes, mimeType: type, name: name),
      rejection: null,
    );
  }
}

Uint8List pcm16ToWav(
  Uint8List pcm, {
  int sampleRate = 16000,
  int channels = 1,
}) {
  final header = ByteData(44);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      header.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  final byteRate = sampleRate * channels * 2;
  ascii(0, 'RIFF');
  header.setUint32(4, 36 + pcm.length, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, channels, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, byteRate, Endian.little);
  header.setUint16(32, channels * 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, pcm.length, Endian.little);
  return Uint8List.fromList([...header.buffer.asUint8List(), ...pcm]);
}
