import '../../models/Plant.dart';

class PlantDetailModel {
  final Plant plant;

  PlantDetailModel({required this.plant});

  bool get plantHasDocs => plant.docsUrl != null;
}
