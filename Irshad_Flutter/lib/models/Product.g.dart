// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'Product.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductAdapter extends TypeAdapter<Product> {
  @override
  final int typeId = 3;

  @override
  Product read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Product(
      id: fields[0] as int,
      name: fields[1] as String,
      desc: fields[2] as String?,
      images: (fields[11] as List?)?.cast<String>(),
      brandName: fields[13] as String,
      price: fields[3] as double,
      pricePercent: fields[4] as double?,
      isDeleted: fields[5] as bool,
      categoryName: fields[6] as String,
      count: fields[7] as int,
      commentCount: fields[8] as int,
      productCode: fields[9] as double,
      features: (fields[10] as List?)?.cast<Productfeatures>(),
      isFAvourite: fields[12] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Product obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.desc)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.pricePercent)
      ..writeByte(5)
      ..write(obj.isDeleted)
      ..writeByte(6)
      ..write(obj.categoryName)
      ..writeByte(7)
      ..write(obj.count)
      ..writeByte(8)
      ..write(obj.commentCount)
      ..writeByte(9)
      ..write(obj.productCode)
      ..writeByte(10)
      ..write(obj.features)
      ..writeByte(11)
      ..write(obj.images)
      ..writeByte(12)
      ..write(obj.isFAvourite)
      ..writeByte(13)
      ..write(obj.brandName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
