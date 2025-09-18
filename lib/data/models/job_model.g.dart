// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class JobModelAdapter extends TypeAdapter<JobModel> {
  @override
  final int typeId = 2;

  @override
  JobModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return JobModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      companyName: fields[3] as String,
      jobType: fields[10] as JobType,
      monthlyRate: fields[4] as double?,
      hourlyRate: fields[5] as double?,
      isApplied: fields[6] as bool,
      isAccepted: fields[7] as bool,
      applicants: (fields[8] as List?)?.cast<dynamic>(),
      acceptedApplicantIds: (fields[9] as List?)?.cast<dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, JobModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.companyName)
      ..writeByte(4)
      ..write(obj.monthlyRate)
      ..writeByte(5)
      ..write(obj.hourlyRate)
      ..writeByte(6)
      ..write(obj.isApplied)
      ..writeByte(7)
      ..write(obj.isAccepted)
      ..writeByte(8)
      ..write(obj.applicants)
      ..writeByte(9)
      ..write(obj.acceptedApplicantIds)
      ..writeByte(10)
      ..write(obj.jobType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class JobTypeAdapter extends TypeAdapter<JobType> {
  @override
  final int typeId = 4;

  @override
  JobType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return JobType.fullTime;
      case 1:
        return JobType.partTime;
      default:
        return JobType.fullTime;
    }
  }

  @override
  void write(BinaryWriter writer, JobType obj) {
    switch (obj) {
      case JobType.fullTime:
        writer.writeByte(0);
        break;
      case JobType.partTime:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JobTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
