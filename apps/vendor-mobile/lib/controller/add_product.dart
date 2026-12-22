import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/categories.dart';
import 'package:vendor/model/product.dart';
import 'package:vendor/routes/routes.dart';
import 'package:vendor/services/product.dart';
import 'package:vendor/utils/type_converter.dart';

class AddProductController extends GetxController {
  RxList<Category> categoryList = <Category>[].obs;
  RxList<Category> selectedCategories = <Category>[].obs;
  RxString selectedUnit = ''.obs;
  RxString selectedProductType = ''.obs;
  Map<String, dynamic> attributes = <String, dynamic>{
    'Return Policy':
        'This Item is non-returnable. For a damaged, defective, incorrect or expired item, you can request a replacement within 24 hours of delivery.\r\nIn case of an incorrect item, you may raise a replacement or return request only if the item is sealed/ unopened/ unused and in original condition.',
    'Disclaimer':
        'Product images are for illustration purposes only; actual items may vary in packaging, appearance, or size. Prices, availability, and offers are subject to change without prior notice. Please check the expiry date and product details before use. All product information on our platform is provided \'AS IS\' by the seller or manufacturer. We strongly recommend reviewing labels, warnings, and usage directions, as actual details may differ. For further information, please contact the manufacturer directly.',
    'Brand': '',
    'Key Feature': '',
    'Ingredients': '',
    'Shelf Life': '',
    'Origin': 'India'
  };

  RxList<String> imageList = <String>[].obs;

  TextEditingController productName = TextEditingController();
  TextEditingController priceText = TextEditingController();
  TextEditingController discountPriceText = TextEditingController();
  TextEditingController descriptionText = TextEditingController();
  TextEditingController inventoryCountText = TextEditingController();
  TextEditingController taxRate = TextEditingController();
  TextEditingController unitText = TextEditingController();

  var isEdit = false;
  late Product updateProduct;

  @override
  Future<void> onInit() async {
    super.onInit();
    await getCategories();
    if (Get.arguments != null) {
      isEdit = true;
      updateProduct = Get.arguments;
      productName.text = updateProduct.name ?? '';
      priceText.text = updateProduct.price ?? '';
      discountPriceText.text = updateProduct.discountPrice ?? '';
      descriptionText.text = updateProduct.description ?? '';
      inventoryCountText.text = (updateProduct.stock ?? 0).toString();
      taxRate.text = (updateProduct.taxRate ?? 0).toString();
      unitText.text = updateProduct.unit ?? '';
      selectedProductType.value = updateProduct.productType ?? '';

      imageList.value = updateProduct.images ?? [];
      selectedCategories.value = categoryList
          .where((category) =>
              updateProduct.categoryIds?.contains(category.id) ?? false)
          .toList();

      if (updateProduct.unit != null) {
        for (var unit in units) {
          if (updateProduct.unit!.endsWith(unit)) {
            selectedUnit.value = unit;
            unitText.text = updateProduct.unit!.replaceFirst(unit, '').trim();
            break;
          }
        }
      }
      attributes = updateProduct.attributes ?? attributes;
    }
  }

  getCategories({isForced = false}) async {
    var categories = await ProductService.getCategories(isForced: isForced);
    categories.categories?.removeWhere((element) => element.isActive == false);
    categoryList.value = categories.categories ?? [];
  }

  final units = [
    "g",
    "kg",
    "ml",
    "l",
    'pcs',
    "unit",
    'small',
    'medium',
    'large',
    "dozen",
    "box",
    "pack",
    "half",
    "full",
    "quarter",
    "slice",
    "piece",
    "serving",
    "bowl",
    "inch",
  ];
  final productTypes = [
    'Grocery',
    'Food',
    'Electronics',
    'Clothing',
    'Footwear'
  ];

  bool isProductValid() {
    String mes = '';
    if (productName.text.isEmpty) {
      mes = 'Product name is empty';
    }
    // else if (selectedCategories.isEmpty) {
    //   mes = 'Please choose category';
    // }
    else if (unitText.text.isEmpty && selectedUnit.value.isEmpty) {
      mes = 'Please insert unit';
    } else if (selectedProductType.value.isEmpty) {
      mes = 'Please select Product Type';
    } else if (priceText.text.isEmpty) {
      mes = 'Please insert price';
    } else if (discountPriceText.text.isEmpty) {
      mes = 'Please insert discount price';
    } else if (inventoryCountText.text.isEmpty) {
      mes = 'Please insert stock';
    }
    // else if (taxRate.text.isEmpty) {
    //   mes = 'Please insert tax rate';
    // }
    else if (descriptionText.text.isEmpty) {
      mes = 'Please insert description of product';
    } else if (imageList.isEmpty) {
      mes = 'Please upload at least one image';
    }
    if (mes == '') {
      return true;
    } else {
      showSnackBar(mes);
      return false;
    }
  }

  createCategory() {
    Get.toNamed(Routes.addCategory)?.then((e) {
      getCategories(isForced: true);
    });
  }

  Future<void> insertProduct() async {
    if (!isProductValid()) return;
    var res = false;
    Product product = Product(
        name: productName.text,
        description: descriptionText.text,
        attributes: attributes,
        categoryIds:
            selectedCategories.map((category) => category.id ?? '').toList(),
        discountPrice: discountPriceText.text,
        images: imageList,
        price: priceText.text,
        stock: toInt(inventoryCountText.text),
        taxRate: toInt(taxRate.text),
        unit: '${unitText.text}${selectedUnit.value}',
        productType: selectedProductType.value);

    if (isEdit) {
      product.id = updateProduct.id;
      product.isActive = updateProduct.isActive;
      res = await ProductService.editProduct(product);
    } else {
      res = await ProductService.createProduct(product);
    }
    if (res) Get.back(result: product);
  }
}
