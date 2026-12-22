import 'package:dukannwalaa/database/card_dao.dart';
import 'package:dukannwalaa/database/database.dart';
import 'package:dukannwalaa/database/init_database.dart';

class DataProvider {
  Future<CartDao?> getCartDao() async {
    AppDatabase? appDatabase = await InitDatabase().init();
    return appDatabase?.cartDao;
  }

}
