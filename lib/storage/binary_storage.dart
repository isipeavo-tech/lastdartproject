import 'dart:io';
import 'dart:typed_data';
import '../exceptions/app_exceptions.dart';

class BinaryStorage<T> {
  final String filePath;
  final List<int> Function(T) encoder;
  final T Function(List<int>) decoder;

  BinaryStorage({
    required this.filePath,
    required this.encoder,
    required this.decoder,
  });

  Future<void> save(List<T> items) async {
    final bb = BytesBuilder();
    _writeInt32(bb, items.length);
    for (var item in items) {
      final itemBytes = encoder(item);
      _writeInt32(bb, itemBytes.length);
      bb.add(itemBytes);
    }
    final file = File(filePath);
    final sink = file.openWrite();
    sink.add(bb.toBytes());
    await sink.close();
  }

  Future<List<T>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw StorageException('File not found: ${file.path}');
    }
    final bytes = await file.readAsBytes();
    if (bytes.length < 4) return [];
    int offset = 0;
    final count = _readInt32(bytes, offset);
    offset += 4;
    final result = <T>[];
    for (int i = 0; i < count && offset < bytes.length; i++) {
      if (offset + 4 > bytes.length) break;
      final recordLen = _readInt32(bytes, offset);
      offset += 4;
      if (offset + recordLen > bytes.length) break;
      final recordBytes = bytes.sublist(offset, offset + recordLen);
      offset += recordLen;
      result.add(decoder(recordBytes));
    }
    return result;
  }

  void _writeInt32(BytesBuilder bb, int value) {
    final bd = ByteData(4);
    bd.setInt32(0, value, Endian.big);
    bb.add(bd.buffer.asUint8List());
  }

  int _readInt32(List<int> bytes, int offset) {
    final bd = ByteData(4);
    for (int i = 0; i < 4; i++) {
      bd.setUint8(i, bytes[offset + i]);
    }
    return bd.getInt32(0, Endian.big);
  }
}
