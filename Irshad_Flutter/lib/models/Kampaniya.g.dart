// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Kampaniya.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class KampaniyaAdapter extends TypeAdapter<Kampaniya> {
  @override
  final int typeId = 1;

  @override
  Kampaniya read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Kampaniya(
      imageUrl: fields[0] as String,
      title: fields[1] as String,
      id: fields[4] as int,
      dateTime: fields[3] as String,
      desc: fields[2] as String,
      startTime: fields[5] as String?,
      products: (fields[6] as List?)?.cast<Product>(),
    );
  }

  @override
  void write(BinaryWriter writer, Kampaniya obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.imageUrl)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.desc)
      ..writeByte(3)
      ..write(obj.dateTime)
      ..writeByte(4)
      ..write(obj.id)
      ..writeByte(5)
      ..write(obj.startTime)
      ..writeByte(6)
      ..write(obj.products);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KampaniyaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
