import 'package:dukannwalaa/model/cart.dart';
import 'package:floor/floor.dart';

@dao
abstract class CartDao {
  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertCart(Cart cart);

  @update
  Future<void> updateCart(Cart cart);

  @Query('DELETE FROM Cart WHERE vendorId = :vendorId')
  Future<void> deleteCartByVendor(String vendorId);


  //Delete All Items from Cart
  @Query('DELETE FROM Cart')
  Future<void> deleteAllCartItems();

  @delete
  Future<void> deleteCart(Cart cart);

  @Query('SELECT * FROM Cart WHERE vendorId = :vendorId')
  Future<List<Cart>> getCart(String vendorId);

  @Query('SELECT * FROM Cart WHERE id = :id AND vendorId IS NOT NULL')
  Future<Cart?> getCartById(String id);

  @Query('SELECT SUM(quantity) FROM Cart WHERE vendorId = :vendorId')
  Future<int?> getTotalQuantity(String vendorId);

  @Query('SELECT COUNT(*) FROM Cart WHERE vendorId = :vendorId')
  Future<int?> getTotalCartProducts(String vendorId);

  @Query(
      'SELECT SUM(discountPrice * quantity) FROM Cart WHERE vendorId = :vendorId')
  Future<double?> getTotalCartValue(String vendorId);

  @Query('SELECT SUM(price * quantity) FROM Cart WHERE vendorId = :vendorId')
  Future<double?> getTotalCartMrp(String vendorId);
}
