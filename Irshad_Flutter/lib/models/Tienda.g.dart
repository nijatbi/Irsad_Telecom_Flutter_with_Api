// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Tienda.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TiendaAdapter extends TypeAdapter<Tienda> {
  @override
  final int typeId = 2;

  @override
  Tienda read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Tienda(
      Name: fields[0] as String,
      id: fields[2] as int,
      Location: fields[1] as String,
      isDeleted: fields[3] as bool,
      workTime: fields[4] as String,
      langandLong: fields[5] as String,
      cityName: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Tienda obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.Name)
      ..writeByte(1)
      ..write(obj.Location)
      ..writeByte(2)
      ..write(obj.id)
      ..writeByte(3)
      ..write(obj.isDeleted)
      ..writeByte(4)
      ..write(obj.workTime)
      ..writeByte(5)
      ..write(obj.langandLong)
      ..writeByte(6)
      ..write(obj.cityName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TiendaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
