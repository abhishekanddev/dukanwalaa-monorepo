import 'package:dukannwalaa/common/constant/customer.dart';
import 'package:dukannwalaa/database/card_dao.dart';
import 'package:dukannwalaa/model/cart.dart';
import 'package:dukannwalaa/provider/data_provider.dart';

class CartRepository {
  //Cart
  insertCartItem(Cart cart) async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.insertCart(cart);
  }

  updateCartItem(Cart cart) async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.updateCart(cart);
  }

  deleteCartItem(Cart cart) async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.deleteCart(cart);
  }

  Future<int?> getTotalCartProducts() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao
        ?.getTotalCartProducts(UserConstant.currentVendor.id ?? '');
  }

  Future<double?> getTotalCartValue() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao
        ?.getTotalCartValue(UserConstant.currentVendor.id ?? '');
  }

  Future<double?> getTotalCartMrp() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.getTotalCartMrp(UserConstant.currentVendor.id ?? '');
  }

  insertCart(cart) async {
    CartDao? cartDao = await DataProvider().getCartDao();
    cartDao?.insertCart(cart);
  }

  deleteCartForCurrentVendor() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    cartDao?.deleteCartByVendor(UserConstant.currentVendor.id ?? '');
  }

  deleteAllCartEntries() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    cartDao?.deleteAllCartItems();
  }

  Future<List<Cart>?> getCart() async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.getCart(UserConstant.currentVendor.id ?? '');
  }

  Future<Cart?> getCartById(String cartItemId) async {
    CartDao? cartDao = await DataProvider().getCartDao();
    return await cartDao?.getCartById(cartItemId);
  }
}
