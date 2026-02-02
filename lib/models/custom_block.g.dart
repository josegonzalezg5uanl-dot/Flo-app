// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_block.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomBlockAdapter extends TypeAdapter<CustomBlock> {
  @override
  final int typeId = 8;

  @override
  CustomBlock read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomBlock(
      id: fields[0] as String,
      name: fields[1] as String,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime,
      taskIds: (fields[4] as List).cast<String>(),
      isRecurring: fields[5] as bool,
      createdAt: fields[6] as DateTime,
      productivityLevel: fields[7] as int?,
      notes: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomBlock obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.startTime)
      ..writeByte(3)
      ..write(obj.endTime)
      ..writeByte(4)
      ..write(obj.taskIds)
      ..writeByte(5)
      ..write(obj.isRecurring)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.productivityLevel)
      ..writeByte(8)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomBlockAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
