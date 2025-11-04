// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ProductFeatures.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductfeaturesAdapter extends TypeAdapter<Productfeatures> {
  @override
  final int typeId = 4;

  @override
  Productfeatures read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Productfeatures(
      key: fields[0] as String,
      value: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Productfeatures obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.key)
      ..writeByte(1)
      ..write(obj.value);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductfeaturesAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
