// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  CartDao? _cartDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 2,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Cart` (`id` TEXT, `vendorId` TEXT, `cartItem` TEXT, `quantity` INTEGER, `discountPrice` REAL, `price` REAL, `gst` INTEGER, PRIMARY KEY (`id`))');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `product` (`id` TEXT, `name` TEXT, `price` TEXT, `discountPrice` TEXT, `offPercentage` TEXT, `unit` TEXT, `taxRate` INTEGER, `isActive` INTEGER, `stock` INTEGER, `description` TEXT, `mainImageUrl` TEXT, `productType` TEXT, `images` TEXT, `categoryIds` TEXT, `attributes` TEXT, PRIMARY KEY (`id`))');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  CartDao get cartDao {
    return _cartDaoInstance ??= _$CartDao(database, changeListener);
  }
}

class _$CartDao extends CartDao {
  _$CartDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _cartInsertionAdapter = InsertionAdapter(
            database,
            'Cart',
            (Cart item) => <String, Object?>{
                  'id': item.id,
                  'vendorId': item.vendorId,
                  'cartItem': _productTypeConverter.encode(item.cartItem),
                  'quantity': item.quantity,
                  'discountPrice': item.discountPrice,
                  'price': item.price,
                  'gst': item.gst
                }),
        _cartUpdateAdapter = UpdateAdapter(
            database,
            'Cart',
            ['id'],
            (Cart item) => <String, Object?>{
                  'id': item.id,
                  'vendorId': item.vendorId,
                  'cartItem': _productTypeConverter.encode(item.cartItem),
                  'quantity': item.quantity,
                  'discountPrice': item.discountPrice,
                  'price': item.price,
                  'gst': item.gst
                }),
        _cartDeletionAdapter = DeletionAdapter(
            database,
            'Cart',
            ['id'],
            (Cart item) => <String, Object?>{
                  'id': item.id,
                  'vendorId': item.vendorId,
                  'cartItem': _productTypeConverter.encode(item.cartItem),
                  'quantity': item.quantity,
                  'discountPrice': item.discountPrice,
                  'price': item.price,
                  'gst': item.gst
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Cart> _cartInsertionAdapter;

  final UpdateAdapter<Cart> _cartUpdateAdapter;

  final DeletionAdapter<Cart> _cartDeletionAdapter;

  @override
  Future<void> deleteCartByVendor(String vendorId) async {
    await _queryAdapter.queryNoReturn('DELETE FROM Cart WHERE vendorId = ?1',
        arguments: [vendorId]);
  }

  @override
  Future<void> deleteAllCartItems() async {
    await _queryAdapter.queryNoReturn('DELETE FROM Cart');
  }

  @override
  Future<List<Cart>> getCart(String vendorId) async {
    return _queryAdapter.queryList('SELECT * FROM Cart WHERE vendorId = ?1',
        mapper: (Map<String, Object?> row) => Cart(
            id: row['id'] as String?,
            vendorId: row['vendorId'] as String?,
            quantity: row['quantity'] as int?,
            cartItem: _productTypeConverter.decode(row['cartItem'] as String),
            discountPrice: row['discountPrice'] as double?,
            price: row['price'] as double?,
            gst: row['gst'] as int?),
        arguments: [vendorId]);
  }

  @override
  Future<Cart?> getCartById(String id) async {
    return _queryAdapter.query(
        'SELECT * FROM Cart WHERE id = ?1 AND vendorId IS NOT NULL',
        mapper: (Map<String, Object?> row) => Cart(
            id: row['id'] as String?,
            vendorId: row['vendorId'] as String?,
            quantity: row['quantity'] as int?,
            cartItem: _productTypeConverter.decode(row['cartItem'] as String),
            discountPrice: row['discountPrice'] as double?,
            price: row['price'] as double?,
            gst: row['gst'] as int?),
        arguments: [id]);
  }

  @override
  Future<int?> getTotalQuantity(String vendorId) async {
    return _queryAdapter.query(
        'SELECT SUM(quantity) FROM Cart WHERE vendorId = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [vendorId]);
  }

  @override
  Future<int?> getTotalCartProducts(String vendorId) async {
    return _queryAdapter.query('SELECT COUNT(*) FROM Cart WHERE vendorId = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as int,
        arguments: [vendorId]);
  }

  @override
  Future<double?> getTotalCartValue(String vendorId) async {
    return _queryAdapter.query(
        'SELECT SUM(discountPrice * quantity) FROM Cart WHERE vendorId = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as double,
        arguments: [vendorId]);
  }

  @override
  Future<double?> getTotalCartMrp(String vendorId) async {
    return _queryAdapter.query(
        'SELECT SUM(price * quantity) FROM Cart WHERE vendorId = ?1',
        mapper: (Map<String, Object?> row) => row.values.first as double,
        arguments: [vendorId]);
  }

  @override
  Future<void> insertCart(Cart cart) async {
    await _cartInsertionAdapter.insert(cart, OnConflictStrategy.replace);
  }

  @override
  Future<void> updateCart(Cart cart) async {
    await _cartUpdateAdapter.update(cart, OnConflictStrategy.abort);
  }

  @override
  Future<void> deleteCart(Cart cart) async {
    await _cartDeletionAdapter.delete(cart);
  }
}

// ignore_for_file: unused_element
final _stringListConverter = StringListConverter();
final _productTypeConverter = ProductTypeConverter();
final _productListTypeConverter = ProductListTypeConverter();
final _addressTypeConverter = AddressTypeConverter();
final _summaryTypeConverter = SummaryTypeConverter();
final _mapStringDynamicConverter = MapStringDynamicConverter();
