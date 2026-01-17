// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'productivity_block.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductivityBlockAdapter extends TypeAdapter<ProductivityBlock> {
  @override
  final int typeId = 0;

  @override
  ProductivityBlock read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductivityBlock(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      timeBlock: fields[2] as TimeBlock,
      productivityLevel: fields[3] as int,
      focusState: fields[4] as FocusState,
      energyLevel: fields[5] as EnergyLevel,
      mainAchievement: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ProductivityBlock obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.timeBlock)
      ..writeByte(3)
      ..write(obj.productivityLevel)
      ..writeByte(4)
      ..write(obj.focusState)
      ..writeByte(5)
      ..write(obj.energyLevel)
      ..writeByte(6)
      ..write(obj.mainAchievement);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductivityBlockAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TimeBlockAdapter extends TypeAdapter<TimeBlock> {
  @override
  final int typeId = 1;

  @override
  TimeBlock read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TimeBlock.morning;
      case 1:
        return TimeBlock.afternoon;
      case 2:
        return TimeBlock.evening;
      default:
        return TimeBlock.morning;
    }
  }

  @override
  void write(BinaryWriter writer, TimeBlock obj) {
    switch (obj) {
      case TimeBlock.morning:
        writer.writeByte(0);
        break;
      case TimeBlock.afternoon:
        writer.writeByte(1);
        break;
      case TimeBlock.evening:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeBlockAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FocusStateAdapter extends TypeAdapter<FocusState> {
  @override
  final int typeId = 2;

  @override
  FocusState read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return FocusState.none;
      case 1:
        return FocusState.socialMedia;
      case 2:
        return FocusState.interruptions;
      case 3:
        return FocusState.fatigue;
      default:
        return FocusState.none;
    }
  }

  @override
  void write(BinaryWriter writer, FocusState obj) {
    switch (obj) {
      case FocusState.none:
        writer.writeByte(0);
        break;
      case FocusState.socialMedia:
        writer.writeByte(1);
        break;
      case FocusState.interruptions:
        writer.writeByte(2);
        break;
      case FocusState.fatigue:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EnergyLevelAdapter extends TypeAdapter<EnergyLevel> {
  @override
  final int typeId = 3;

  @override
  EnergyLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return EnergyLevel.low;
      case 1:
        return EnergyLevel.medium;
      case 2:
        return EnergyLevel.high;
      default:
        return EnergyLevel.medium;
    }
  }

  @override
  void write(BinaryWriter writer, EnergyLevel obj) {
    switch (obj) {
      case EnergyLevel.low:
        writer.writeByte(0);
        break;
      case EnergyLevel.medium:
        writer.writeByte(1);
        break;
      case EnergyLevel.high:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnergyLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
