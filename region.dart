// lib/models/region.dart
class Region {
  final int id;
  final String name;
  String ownerId;
  bool hasBonus;

  Region({required this.id, required this.name, this.ownerId = '', this.hasBonus = false});
}
