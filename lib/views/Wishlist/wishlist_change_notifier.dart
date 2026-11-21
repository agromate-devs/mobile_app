part of 'wishlist_model.dart';

// Shared through GetIt: lets the other pages add a plant to the wishlist
// without accessing the whole wishlist model.
// It's part of the wishlist model library, so it can update the model of the
// open wishlist page while keeping that operation private
class WishlistChangeNotifier {
  // Model of the latest wishlist page. Null while it hasn't been opened:
  // the plants are loaded from the backend when it's opened
  // (it will contains also the plant that were put in the wishlist while model here was null)
  _WishlistModel? _wishlistModel;

  void addPlant(Plant plant) => _wishlistModel?._addPlant(plant);
}
