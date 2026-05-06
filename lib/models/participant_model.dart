import 'package:hive/hive.dart';

part 'participant_model.g.dart';

@HiveType(typeId: 1)
class ParticipantModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  ParticipantModel({
    required this.id,
    required this.name,
  });
}
