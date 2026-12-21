import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/permission_gate.dart';
import 'package:agromate/widgets/agromate_button.dart';
import 'package:agromate/widgets/plant_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../utils.dart';
import '../../widgets/agromate_app_bar.dart';
import 'search_view_model.dart';

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => SearchViewState();
}

class SearchViewState extends State<SearchView> {
  final FlutterSecureStorage _secureStorage =
      GetIt.instance<FlutterSecureStorage>();

  late final SearchViewModel _searchPageViewModel;

  @override
  void initState() {
    super.initState();
    _searchPageViewModel = SearchViewModel();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _searchPageViewModel.initialized
          ? null
          : _searchPageViewModel.checkAndFetch(context, _secureStorage),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data == false) {
          return const Scaffold(
            body: Center(child: Text("Please login to continue.")),
          );
        }

        return Scaffold(
          body: Column(
            children: [
              AgromateAppBar(
                title: "Search new plants to plant!",
                subTitle: "The adventure begins here.",
                searchBar: true,
                searchHint: 'Search For Plants',
                onSearchChanged: _searchPageViewModel.onSearchChanged,
                child: const SizedBox.shrink(),
              ),
              Expanded(
                child: Observer(
                  builder: (_) {
                    if (_searchPageViewModel.plants.isEmpty) {
                      return const Center(
                        child: Text(
                          "No plants match your search.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    // Read here: itemBuilder runs outside the Observer tracking
                    final canDelete = GetIt.instance<UserPermissions>().can(
                      Permission.plantDelete,
                    );

                    return ListView.builder(
                      itemCount: _searchPageViewModel.plants.length,
                      itemBuilder: (context, index) {
                        final item = _searchPageViewModel.plants[index];
                        return Dismissible(
                          key: ValueKey(item.id),
                          direction: canDelete
                              ? DismissDirection.endToStart
                              : DismissDirection.none,
                          confirmDismiss: (direction) async {
                            var confirmed = false;
                            await showAlert(
                              context,
                              title: 'Confirm deletion',
                              message:
                                  'Are you sure you want to delete ${item.name}?',
                              confirmText: 'Delete',
                              cancelText: 'Cancel',
                              onProceed: () => confirmed = true,
                              onCancel: () {},
                            );
                            return confirmed;
                          },
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),
                          onDismissed: (direction) {
                            _searchPageViewModel.removePlant(item, context);
                          },
                          child: InkWell(
                            onTap: () async {
                              await _searchPageViewModel.toPlantDetail(
                                item,
                                context,
                              );
                            },
                            child: PlantSearchCard(plant: item),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              PermissionGate(
                permission: Permission.plantCreate,
                child: AgromateButton(
                  text: "Add a new plant to this section",
                  icon: Icons.add,
                  onPressed: () async {
                    _searchPageViewModel.goToPlantEditor(context);
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
