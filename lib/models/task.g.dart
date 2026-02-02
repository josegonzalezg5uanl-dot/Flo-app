// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 6;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      priority: fields[3] as TaskPriority,
      isCompleted: fields[4] as bool,
      createdAt: fields[5] as DateTime,
      completedAt: fields[6] as DateTime?,
      blockId: fields[7] as String?,
      estimatedMinutes: fields[8] as int?,
      actualMinutes: fields[9] as int?,
      isTimerRunning: fields[10] as bool? ?? false,
      timerStartTime: fields[11] as DateTime?,
      accumulatedSeconds: fields[12] as int? ?? 0,
      subtaskIds: (fields[13] as List?)?.cast<String>(),
      parentTaskId: fields[14] as String?,
      progressPercentage: fields[15] as int? ?? 0,
      recommendedTools: (fields[16] as List?)?.cast<String>(),
      predictedMinutes: fields[17] as int?,
      difficultyLevel: fields[18] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.priority)
      ..writeByte(4)
      ..write(obj.isCompleted)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.completedAt)
      ..writeByte(7)
      ..write(obj.blockId)
      ..writeByte(8)
      ..write(obj.estimatedMinutes)
      ..writeByte(9)
      ..write(obj.actualMinutes)
      ..writeByte(10)
      ..write(obj.isTimerRunning)
      ..writeByte(11)
      ..write(obj.timerStartTime)
      ..writeByte(12)
      ..write(obj.accumulatedSeconds)
      ..writeByte(13)
      ..write(obj.subtaskIds)
      ..writeByte(14)
      ..write(obj.parentTaskId)
      ..writeByte(15)
      ..write(obj.progressPercentage)
      ..writeByte(16)
      ..write(obj.recommendedTools)
      ..writeByte(17)
      ..write(obj.predictedMinutes)
      ..writeByte(18)
      ..write(obj.difficultyLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskPriorityAdapter extends TypeAdapter<TaskPriority> {
  @override
  final int typeId = 7;

  @override
  TaskPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TaskPriority.q1;
      case 1:
        return TaskPriority.q2;
      case 2:
        return TaskPriority.q3;
      case 3:
        return TaskPriority.q4;
      default:
        return TaskPriority.q1;
    }
  }

  @override
  void write(BinaryWriter writer, TaskPriority obj) {
    switch (obj) {
      case TaskPriority.q1:
        writer.writeByte(0);
        break;
      case TaskPriority.q2:
        writer.writeByte(1);
        break;
      case TaskPriority.q3:
        writer.writeByte(2);
        break;
      case TaskPriority.q4:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
