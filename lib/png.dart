import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Produce portable 8-bit RGBA PNGs. Compute both checksums in Dart because
// some emulated Android runtimes emit bad zlib checksums in engine PNGs.
final _crcTable = Uint32List.fromList(
  List.generate(256, (index) {
    var v = index;
    for (int b = 0; b < 8; b++) {
      v = (v & 1) == 0 ? v >> 1 : (v >> 1) ^ 0xedb88320;
    }
    return v;
  }),
);

Uint8List _word(int x) => (ByteData(4)..setUint32(0, x)).buffer.asUint8List();

Uint8List encodeDrawing(Map<String, Object> source) {
  final w = source['width'] as int, h = source['height'] as int;
  final pixels = source['pixels'] as Uint8List;
  if (w <= 0 || h <= 0 || pixels.length != 4 * w * h)
    throw ArgumentError('Invalid image');
  final bytes = BytesBuilder(copy: false)
    ..add(const [137, 80, 78, 71, 13, 10, 26, 10]);
  void chunk(String type, List<int> data) {
    final kind = ascii.encode(type);
    var crc = 0xffffffff;
    for (final n in kind) {
      crc = _crcTable[(crc ^ n) & 255] ^ (crc >> 8);
    }
    for (final n in data) {
      crc = _crcTable[(crc ^ n) & 255] ^ (crc >> 8);
    }
    bytes
      ..add(_word(data.length))
      ..add(kind)
      ..add(data)
      ..add(_word(crc ^ 0xffffffff));
  }

  chunk('IHDR', [..._word(w), ..._word(h), 8, 6, 0, 0, 0]);
  final stride = 4 * w;
  final scanlines = Uint8List((stride + 1) * h);
  var a = 1, b = 0;
  for (int y = 0; y < h; y++) {
    final start = y * (stride + 1);
    // PNG filter 0 on the first line, Up on subsequent lines.
    scanlines[start] = y == 0 ? 0 : 2;
    for (int x = 0; x < stride; x++) {
      final at = y * stride + x;
      scanlines[start + 1 + x] =
          pixels[at] - (y == 0 ? 0 : pixels[at - stride]);
    }
    for (int i = start; i <= start + stride; i++) {
      a += scanlines[i];
      b += a;
    }
    a %= 65521;
    b %= 65521;
  }
  final compressed = ZLibEncoder(raw: true, level: 6).convert(scanlines);
  chunk(
    'IDAT',
    (BytesBuilder(copy: false)
          ..add(const [0x78, 0x9c])
          ..add(compressed)
          ..add(_word((b << 16) | a)))
        .takeBytes(),
  );
  chunk('IEND', const []);
  return bytes.takeBytes();
}

// Decode the non-interlaced RGBA format used by both sketchbooks. Use raw
// DEFLATE and validate Adler-32 in Dart for the same reason as the encoder.
// The fixed canvas dimensions bound the amount of output we accept.
Uint8List? readDrawing(Uint8List data) {
  final view = ByteData.sublistView(data);
  if (data.length < 45 ||
      view.getUint32(16) != 960 ||
      view.getUint32(20) != 960 ||
      data[24] != 8 ||
      data[25] != 6 ||
      data[26] != 0 ||
      data[27] != 0 ||
      data[28] != 0)
    return null;
  final encoded = BytesBuilder(copy: false);
  for (int pos = 8; pos + 12 <= data.length;) {
    final n = view.getUint32(pos);
    if (pos + 12 + n > data.length) throw const FormatException();
    if (view.getUint32(pos + 4) == 0x49444154) {
      encoded.add(Uint8List.sublistView(data, pos + 8, pos + 8 + n));
    }
    pos += 12 + n;
  }
  final z = encoded.takeBytes();
  if (z.length < 7 ||
      (z[0] & 15) != 8 ||
      (z[1] & 32) != 0 ||
      (256 * z[0] + z[1]) % 31 != 0)
    throw const FormatException();
  const stride = 960 * 4, limit = 960 * (stride + 1);
  final buffer = BytesBuilder(copy: false);
  final decoder = ZLibDecoder(
    raw: true,
  ).startChunkedConversion(_BoundedSink(buffer, limit));
  decoder.add(Uint8List.sublistView(z, 2, z.length - 4));
  decoder.close();
  final scanlines = buffer.takeBytes();
  if (scanlines.length != limit) throw const FormatException();
  int a = 1, b = 0;
  final rgba = Uint8List(960 * stride);
  for (int y = 0; y < 960; y++) {
    final start = y * (stride + 1), filter = scanlines[start];
    if (filter > 4) throw const FormatException();
    for (int j = start; j <= start + stride; j++) {
      a += scanlines[j];
      b += a;
    }
    a %= 65521;
    b %= 65521;
    for (int x = 0; x < stride; x++) {
      final p = y * stride + x;
      final left = x < 4 ? 0 : rgba[p - 4], up = y == 0 ? 0 : rgba[p - stride];
      int value = scanlines[start + x + 1];
      switch (filter) {
        case 1:
          value += left;
        case 2:
          value += up;
        case 3:
          value += (left + up) >> 1;
        case 4:
          final corner = x < 4 || y == 0 ? 0 : rgba[p - stride - 4];
          final dl = (up - corner).abs(),
              du = (left - corner).abs(),
              dc = (left + up - corner * 2).abs();
          value += dl <= du && dl <= dc
              ? left
              : du <= dc
              ? up
              : corner;
      }
      rgba[p] = value;
    }
  }
  if (((b << 16) | a) != ByteData.sublistView(z).getUint32(z.length - 4))
    throw const FormatException('PNG checksum');
  return rgba;
}

class _BoundedSink implements Sink<List<int>> {
  final BytesBuilder buffer;
  final int maxBytes;
  _BoundedSink(this.buffer, this.maxBytes);
  @override
  void add(List<int> chunk) {
    if (buffer.length + chunk.length > maxBytes)
      throw const FormatException('Oversize PNG');
    buffer.add(chunk);
  }

  @override
  void close() {}
}
