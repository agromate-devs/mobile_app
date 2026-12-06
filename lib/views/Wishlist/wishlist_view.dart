import 'package:agromate/models/user_permissions/user_permissions.dart';
import 'package:agromate/widgets/plant_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../utils.dart';
import '../../widgets/agromate_app_bar.dart';
import 'wishlist_view_model.dart';

class WishListView extends StatefulWidget {
  const WishListView({super.key});

  @override
  State<WishListView> createState() => _WishListViewState();
}

class _WishListViewState extends State<WishListView> {
  final FlutterSecureStorage _secureStorage =
      GetIt.instance<FlutterSecureStorage>();
  late final WishListViewModel _wishListPageViewModel = WishListViewModel();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _wishListPageViewModel.initialized
          ? null
          : _wishListPageViewModel.checkAndFetch(context, _secureStorage),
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
                title: "Search for your favorite plants!",
                subTitle: "Find the plants you love!",
                searchBar: true,
                searchHint: 'Search For Plants',
                onSearchChanged: _wishListPageViewModel.onSearchChanged,
                child: const SizedBox.shrink(),
              ),
              Observer(
                builder: (_) {
                  final plants = _wishListPageViewModel.plants;
                  // Read here: itemBuilder runs outside the Observer tracking
                  final canDelete = hasPermission(Permission.wishlistDelete);

                  return Expanded(
                    child: RefreshIndicator(
                      onRefresh: _wishListPageViewModel.refresh,
                      child: plants.isEmpty
                          ? _WishlistEmptyMessage(
                              message:
                                  _wishListPageViewModel.searchQuery.isNotEmpty
                                  ? "No plants match your search."
                                  : "Wishlist is empty. Go to the search page to add your favorite plants here!",
                            )
                          : ListView.builder(
                              // Pull to refresh must work with a short list too
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: plants.length,
                              itemBuilder: (context, index) {
                                final item = plants[index];
                                return Dismissible(
                                  key: ValueKey(item.id),
                                  direction: canDelete
                                      ? DismissDirection.endToStart
                                      : DismissDirection.none,
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    child: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                  ),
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
                                      onCancel: () => confirmed = false,
                                    );
                                    return confirmed;
                                  },
                                  onDismissed: (direction) {
                                    _wishListPageViewModel.removePlant(
                                      item,
                                      context,
                                    );
                                  },
                                  child: InkWell(
                                    onTap: () {
                                      goToPlantDetail(item, context);
                                    },
                                    child: PlantSearchCard(plant: item),
                                  ),
                                );
                              },
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

// Scrollable so that the RefreshIndicator above it can be pulled
class _WishlistEmptyMessage extends StatelessWidget {
  final String message;

  const _WishlistEmptyMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black54,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
