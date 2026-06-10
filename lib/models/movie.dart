import 'dart:convert';
import 'dart:typed_data';
import 'enums.dart';
import 'identifiable.dart';

class Movie implements Identifiable {
  final int _id;
  String _title;
  int _year;
  double _rating;
  bool _isAvailable;
  Genre _genre;
  AgeRating _ageRating;
  String? _director;

  Movie({
    required int id,
    required String title,
    required int year,
    required double rating,
    required bool isAvailable,
    required Genre genre,
    required AgeRating ageRating,
    String? director,
  })  : _id = id,
        _title = title,
        _year = year,
        _rating = rating,
        _isAvailable = isAvailable,
        _genre = genre,
        _ageRating = ageRating,
        _director = director;

  @override
  int get id => _id;
  String get title => _title;
  int get year => _year;
  double get rating => _rating;
  bool get isAvailable => _isAvailable;
  Genre get genre => _genre;
  AgeRating get ageRating => _ageRating;
  String? get director => _director;

  set title(String v) => _title = v;
  set year(int v) => _year = v;
  set rating(double v) => _rating = v;
  set isAvailable(bool v) => _isAvailable = v;
  set genre(Genre v) => _genre = v;
  set ageRating(AgeRating v) => _ageRating = v;
  set director(String? v) => _director = v;

  Map<String, dynamic> toMap() => {
        'id': _id,
        'title': _title,
        'year': _year,
        'rating': _rating,
        'isAvailable': _isAvailable,
        'genre': _genre.name,
        'ageRating': _ageRating.name,
        'director': _director,
      };

  factory Movie.fromMap(Map<String, dynamic> map) => Movie(
        id: map['id'] as int,
        title: map['title'] as String,
        year: map['year'] as int,
        rating: (map['rating'] as num).toDouble(),
        isAvailable: map['isAvailable'] as bool,
        genre: Genre.values.byName(map['genre'] as String),
        ageRating: AgeRating.values.byName(map['ageRating'] as String),
        director: map['director'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Movie && _id == other._id;

  @override
  int get hashCode => _id.hashCode;

  @override
  String toString() =>
      'Movie(id=$_id, title=$_title, year=$_year, rating=$_rating, '
      'available=$_isAvailable, genre=$_genre, age=$_ageRating, dir=$_director)';

  List<int> toBytes() {
    final bb = BytesBuilder();
    _writeInt32(bb, _id);
    final titleBytes = utf8.encode(_title);
    _writeInt32(bb, titleBytes.length);
    bb.add(titleBytes);
    _writeInt32(bb, _year);
    _writeFloat64(bb, _rating);
    bb.addByte(_isAvailable ? 0x01 : 0x00);
    bb.addByte(_genre.index);
    bb.addByte(_ageRating.index);
    if (_director != null) {
      bb.addByte(0x01);
      final dirBytes = utf8.encode(_director!);
      _writeInt32(bb, dirBytes.length);
      bb.add(dirBytes);
    } else {
      bb.addByte(0x00);
    }
    return bb.toBytes();
  }

  static Movie fromBytes(List<int> bytes) {
    int offset = 0;
    final id = _readInt32(bytes, offset);
    offset += 4;
    final titleLen = _readInt32(bytes, offset);
    offset += 4;
    final title = utf8.decode(bytes.sublist(offset, offset + titleLen));
    offset += titleLen;
    final year = _readInt32(bytes, offset);
    offset += 4;
    final rating = _readFloat64(bytes, offset);
    offset += 8;
    final isAvailable = bytes[offset] == 0x01;
    offset += 1;
    final genre = Genre.values[bytes[offset]];
    offset += 1;
    final ageRating = AgeRating.values[bytes[offset]];
    offset += 1;
    final dirFlag = bytes[offset];
    offset += 1;
    String? director;
    if (dirFlag == 0x01) {
      final dirLen = _readInt32(bytes, offset);
      offset += 4;
      director = utf8.decode(bytes.sublist(offset, offset + dirLen));
    }
    return Movie(
      id: id,
      title: title,
      year: year,
      rating: rating,
      isAvailable: isAvailable,
      genre: genre,
      ageRating: ageRating,
      director: director,
    );
  }

  static void _writeInt32(BytesBuilder bb, int value) {
    final bd = ByteData(4);
    bd.setInt32(0, value, Endian.big);
    bb.add(bd.buffer.asUint8List());
  }

  static int _readInt32(List<int> bytes, int offset) {
    final bd = ByteData(4);
    for (int i = 0; i < 4; i++) {
      bd.setUint8(i, bytes[offset + i]);
    }
    return bd.getInt32(0, Endian.big);
  }

  static void _writeFloat64(BytesBuilder bb, double value) {
    final bd = ByteData(8);
    bd.setFloat64(0, value, Endian.big);
    bb.add(bd.buffer.asUint8List());
  }

  static double _readFloat64(List<int> bytes, int offset) {
    final bd = ByteData(8);
    for (int i = 0; i < 8; i++) {
      bd.setUint8(i, bytes[offset + i]);
    }
    return bd.getFloat64(0, Endian.big);
  }
}
