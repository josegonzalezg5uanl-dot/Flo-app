// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pomodoro_session.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PomodoroSessionAdapter extends TypeAdapter<PomodoroSession> {
  @override
  final int typeId = 4;

  @override
  PomodoroSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PomodoroSession(
      id: fields[0] as String,
      startTime: fields[1] as DateTime,
      endTime: fields[2] as DateTime?,
      duration: fields[3] as int,
      type: fields[4] as PomodoroType,
      completed: fields[5] as bool,
      notes: fields[6] as String?,
      taskPriority: fields[7] as TaskPriority?,
      taskId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, PomodoroSession obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.startTime)
      ..writeByte(2)
      ..write(obj.endTime)
      ..writeByte(3)
      ..write(obj.duration)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.completed)
      ..writeByte(6)
      ..write(obj.notes)
      ..writeByte(7)
      ..write(obj.taskPriority)
      ..writeByte(8)
      ..write(obj.taskId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PomodoroSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PomodoroTypeAdapter extends TypeAdapter<PomodoroType> {
  @override
  final int typeId = 5;

  @override
  PomodoroType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PomodoroType.work;
      case 1:
        return PomodoroType.shortBreak;
      case 2:
        return PomodoroType.longBreak;
      default:
        return PomodoroType.work;
    }
  }

  @override
  void write(BinaryWriter writer, PomodoroType obj) {
    switch (obj) {
      case PomodoroType.work:
        writer.writeByte(0);
        break;
      case PomodoroType.shortBreak:
        writer.writeByte(1);
        break;
      case PomodoroType.longBreak:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PomodoroTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
