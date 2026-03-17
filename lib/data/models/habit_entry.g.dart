// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_entry.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HabitEntryAdapter extends TypeAdapter<HabitEntry> {
  @override
  final int typeId = 0;

  @override
  HabitEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitEntry(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      water: fields[2] as String?,
      coffee: fields[3] as String?,
      fasting: fields[4] as String?,
      exercise: fields[5] as String?,
      sleep: fields[6] as String?,
      screenHygiene: fields[7] as String?,
      mood: fields[8] as String?,
      waterNotes: fields[9] as String?,
      coffeeNotes: fields[10] as String?,
      fastingNotes: fields[11] as String?,
      exerciseNotes: fields[12] as String?,
      sleepNotes: fields[13] as String?,
      screenHygieneNotes: fields[14] as String?,
      moodNotes: fields[15] as String?,
      createdAt: fields[16] as DateTime,
      updatedAt: fields[17] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, HabitEntry obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.water)
      ..writeByte(3)
      ..write(obj.coffee)
      ..writeByte(4)
      ..write(obj.fasting)
      ..writeByte(5)
      ..write(obj.exercise)
      ..writeByte(6)
      ..write(obj.sleep)
      ..writeByte(7)
      ..write(obj.screenHygiene)
      ..writeByte(8)
      ..write(obj.mood)
      ..writeByte(9)
      ..write(obj.waterNotes)
      ..writeByte(10)
      ..write(obj.coffeeNotes)
      ..writeByte(11)
      ..write(obj.fastingNotes)
      ..writeByte(12)
      ..write(obj.exerciseNotes)
      ..writeByte(13)
      ..write(obj.sleepNotes)
      ..writeByte(14)
      ..write(obj.screenHygieneNotes)
      ..writeByte(15)
      ..write(obj.moodNotes)
      ..writeByte(16)
      ..write(obj.createdAt)
      ..writeByte(17)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitEntryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
