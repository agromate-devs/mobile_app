import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/utils/plant_image_repository.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:flutter/material.dart';

import '../../models/Plant.dart';
import 'plant_detail_view_model.dart';
import 'widgets/plant_characteristics_section.dart';
import 'widgets/plant_detail_footer.dart';
import 'widgets/plant_detail_header.dart';

class PlantDetail extends StatelessWidget {
  final PlantDetailViewModel viewModel;

  PlantDetail({super.key, required Plant plant})
    : viewModel = PlantDetailViewModel(plant: plant);

  @override
  Widget build(BuildContext context) {
    final plant = viewModel.plant;

    return FutureBuilder(
      future: PlantImageRepository.fetchImageWithAuth(plant.image),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError || snapshot.data == null) {
          return Center(
            child: Text(
              "Failed to load plant image.",
              style: TextStyle(fontSize: 16, color: Colors.red[400]),
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PlantDetailHeader(
                    image: snapshot.data!,
                    onWishlistTap: () => viewModel.addToWishlist(context),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                    child: Text(
                      'Image Copyright: ${plant.imageCopyright}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plant.name,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          plant.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                            height: 1.6,
                          ),
                        ),
                        if (viewModel.hasDocs) ...[
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: () => viewModel.openDocs(context),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            icon: const Icon(Icons.menu_book_outlined),
                            label: const Text('Read the full guide'),
                          ),
                        ],
                        const SizedBox(height: 24),
                        PlantCharacteristicsSection(plant: plant),
                        const SizedBox(height: 24),
                        PlantDetailFooter(
                          onPlantTap: () => viewModel.goToPairing(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: PermissionGate(
            permission: Permission.plantUpdate,
            child: FloatingActionButton(
              heroTag: 'edit_fab',
              onPressed: () {
                viewModel.goToPlantEditor(context);
              },
              child: const Icon(Icons.edit),
            ),
          ),
        );
      },
    );
  }
}
