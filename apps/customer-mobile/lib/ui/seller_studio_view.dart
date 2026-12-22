import 'package:cached_network_image/cached_network_image.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/services/unified_session_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SellerStudioView extends StatefulWidget {
  const SellerStudioView({super.key});

  @override
  State<SellerStudioView> createState() => _SellerStudioViewState();
}

class _SellerStudioViewState extends State<SellerStudioView> {
  final session = UnifiedSessionService.to;

  int _tabIndex = 0; // 0 = Overview, 1 = Orders, 2 = Catalog
  bool _loading = true;
  bool _togglingStore = false;

  Map<String, dynamic> _metrics = {};
  List<Map<String, dynamic>> _orders = [];
  List<Map<String, dynamic>> _products = [];
  String _orderFilter = 'ALL';
  String _productSearch = '';

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    if (mounted) setState(() => _loading = true);
    final results = await Future.wait([
      session.fetchSellerDashboard(),
      session.fetchSellerOrders(orderStatus: _orderFilter),
      session.fetchSellerProducts(search: _productSearch),
    ]);
    if (!mounted) return;
    setState(() {
      _metrics = results[0] as Map<String, dynamic>;
      _orders = results[1] as List<Map<String, dynamic>>;
      _products = results[2] as List<Map<String, dynamic>>;
      _loading = false;
    });
  }

  Future<void> _toggleStore(bool open) async {
    setState(() => _togglingStore = true);
    final ok = await session.updateStoreOpenStatus(open);
    if (mounted) {
      setState(() => _togglingStore = false);
      showSnackBar(ok
          ? (open ? 'Store is now LIVE for orders' : 'Store paused')
          : 'Failed to update store status');
    }
  }

  Future<void> _handleOrderAction(String orderId, String nextStatus) async {
    final ok = await session.updateSellerOrderStatus(orderId, nextStatus);
    if (ok) {
      showSnackBar('Order updated to $nextStatus');
      _loadAll();
    } else {
      showSnackBar('Could not update order');
    }
  }

  void _openAddProductSheet() {
    final nameCtrl = TextEditingController();
    final mrpCtrl = TextEditingController(text: '499');
    final saleCtrl = TextEditingController(text: '399');
    final stockCtrl = TextEditingController(text: '25');
    final unitCtrl = TextEditingController(text: '1 Piece');
    final descCtrl = TextEditingController();
    bool saving = false;

    Get.bottomSheet(
      StatefulBuilder(builder: (context, setModalState) {
        return Container(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Product to Store',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Product Name *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: mrpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'MRP (₹) *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: saleCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Sale Price (₹) *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock *',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: unitCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Unit (e.g. 1 Kg)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Short Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF065F46),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            if (nameCtrl.text.trim().isEmpty) {
                              showSnackBar('Enter product name');
                              return;
                            }
                            setModalState(() => saving = true);
                            final ok = await session.createSellerProduct(
                              name: nameCtrl.text.trim(),
                              price: mrpCtrl.text.trim(),
                              discountPrice: saleCtrl.text.trim(),
                              stock: int.tryParse(stockCtrl.text.trim()) ?? 10,
                              unit: unitCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                            );
                            if (ok) {
                              Get.back();
                              showSnackBar('Product published live!');
                              _loadAll();
                            } else {
                              setModalState(() => saving = false);
                              showSnackBar('Failed to create product');
                            }
                          },
                    child: Text(
                      saving ? 'Publishing...' : 'Publish to Storefront',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      isScrollControlled: true,
    );
  }

  void _openAddCategoryDialog() {
    final ctrl = TextEditingController();
    Get.defaultDialog(
      title: 'New Category',
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            border: OutlineInputBorder(),
          ),
        ),
      ),
      textConfirm: 'Create',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: const Color(0xFF065F46),
      onConfirm: () async {
        if (ctrl.text.trim().isEmpty) return;
        Get.back();
        final ok = await session.createSellerCategory(ctrl.text.trim());
        showSnackBar(ok ? 'Category added' : 'Could not add category');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vendor = session.linkedVendor.value;
    final storeOpen = vendor?.isStoreOpen ?? true;

    return Column(
      children: [
        // Persistent Seller Mode Header
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF064E3B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.storefront_rounded,
                          color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'SELLER STUDIO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'PIN ${vendor?.businessPinCode ?? 241126}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.75),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            vendor?.businessName ?? 'My Store',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () => session.switchToBuyerMode(),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shopping_bag_outlined,
                                size: 15, color: Color(0xFF0F172A)),
                            SizedBox(width: 5),
                            Text(
                              'Buyer Mode',
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Live Store Status + Segment Tabs
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: storeOpen
                                  ? const Color(0xFF34D399)
                                  : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            storeOpen
                                ? 'Store LIVE • Accepting Orders'
                                : 'Store PAUSED',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Switch(
                        value: storeOpen,
                        activeColor: const Color(0xFF34D399),
                        onChanged: _togglingStore ? null : _toggleStore,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Studio Navigation Tabs
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _tabPill(0, 'Overview', Icons.analytics_outlined),
              const SizedBox(width: 8),
              _tabPill(1, 'Orders (${_orders.length})',
                  Icons.receipt_long_outlined),
              const SizedBox(width: 8),
              _tabPill(2, 'Catalog (${_products.length})',
                  Icons.inventory_2_outlined),
            ],
          ),
        ),

        // Studio Tab Content
        Expanded(
          child: Container(
            color: const Color(0xFFF8FAFC),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadAll,
                    child: _tabIndex == 0
                        ? _buildOverviewTab()
                        : _tabIndex == 1
                            ? _buildOrdersTab()
                            : _buildCatalogTab(),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _tabPill(int idx, String label, IconData icon) {
    final active = _tabIndex == idx;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _tabIndex = idx),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF065F46) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15,
                  color: active ? Colors.white : const Color(0xFF475569)),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: active ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    final totalSale = _metrics['totalSale'] ?? 0;
    final totalOrders = _metrics['totalOrders'] ?? 0;
    final newOrders = _metrics['newOrderCount'] ?? 0;
    final inProcess = _metrics['inProcessOrders'] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
          children: [
            _kpiCard('Total Sales', '₹$totalSale', Icons.currency_rupee_rounded,
                const Color(0xFF059669)),
            _kpiCard('Total Orders', '$totalOrders',
                Icons.shopping_bag_outlined, const Color(0xFF2563EB)),
            _kpiCard('New Orders', '$newOrders',
                Icons.notifications_active_outlined, const Color(0xFFD97706)),
            _kpiCard('In Progress', '$inProcess', Icons.local_shipping_outlined,
                const Color(0xFF7C3AED)),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Quick Store Actions',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF065F46),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _openAddProductSheet,
                icon: const Icon(Icons.add_box_outlined, size: 18),
                label: const Text('Add Product',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0F172A),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _openAddCategoryDialog,
                icon: const Icon(Icons.category_outlined, size: 18),
                label: const Text('Add Category',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _kpiCard(String title, String val, IconData icon, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w600)),
              Icon(icon, size: 18, color: accent),
            ],
          ),
          Text(
            val,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersTab() {
    final statuses = [
      'ALL',
      'AWAITING_CONFIRMATION',
      'IN_PROGRESS',
      'OUT_FOR_DELIVERY',
      'COMPLETED'
    ];
    return Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            itemCount: statuses.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final st = statuses[i];
              final sel = _orderFilter == st;
              return ChoiceChip(
                label: Text(st.replaceAll('_', ' '),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: sel ? Colors.white : const Color(0xFF334155))),
                selected: sel,
                selectedColor: const Color(0xFF065F46),
                backgroundColor: Colors.white,
                onSelected: (_) {
                  _orderFilter = st;
                  _loadAll();
                },
              );
            },
          ),
        ),
        Expanded(
          child: _orders.isEmpty
              ? const Center(
                  child: Text('No orders in this status yet.',
                      style: TextStyle(color: Color(0xFF64748B))),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: _orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final o = _orders[i];
                    final oid = (o['id'] ?? '').toString();
                    final status = (o['orderStatus'] ?? '').toString();
                    final total = o['totalAmount'] ?? 0;
                    final custName = (o['name'] ?? 'Customer').toString();
                    final address = (o['address'] ?? '').toString();
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '#${oid.length > 8 ? oid.substring(oid.length - 8) : oid}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  status.replaceAll('_', ' '),
                                  style: const TextStyle(
                                      color: Color(0xFF047857),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('$custName • ₹$total',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          if (address.isNotEmpty)
                            Text(address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF64748B))),
                          const SizedBox(height: 10),
                          if (status == 'AWAITING_CONFIRMATION')
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF059669),
                                        foregroundColor: Colors.white),
                                    onPressed: () =>
                                        _handleOrderAction(oid, 'IN_PROGRESS'),
                                    child: const Text('Accept'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () =>
                                      _handleOrderAction(oid, 'CANCELLED'),
                                  child: const Text('Reject'),
                                ),
                              ],
                            )
                          else if (status == 'IN_PROGRESS')
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2563EB),
                                    foregroundColor: Colors.white),
                                onPressed: () => _handleOrderAction(
                                    oid, 'OUT_FOR_DELIVERY'),
                                child: const Text('Dispatch Rider'),
                              ),
                            )
                          else if (status == 'OUT_FOR_DELIVERY')
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF059669),
                                    foregroundColor: Colors.white),
                                onPressed: () =>
                                    _handleOrderAction(oid, 'COMPLETED'),
                                child: const Text('Mark Delivered'),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCatalogTab() {
    return Stack(
      children: [
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: TextField(
                onSubmitted: (val) {
                  _productSearch = val.trim();
                  _loadAll();
                },
                decoration: InputDecoration(
                  hintText: 'Search SKU or product name...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 80),
                itemCount: _products.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final p = _products[i];
                  final pid = (p['id'] ?? '').toString();
                  final isActive = p['isActive'] == true;
                  final imgUrl = (p['mainImageUrl'] ?? '').toString();
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: imgUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: imgUrl,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => const Icon(
                                      Icons.inventory_2_outlined,
                                      size: 32),
                                )
                              : const Icon(Icons.inventory_2_outlined,
                                  size: 32),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                (p['name'] ?? '').toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                              Text(
                                '${p['sku'] ?? ''} • ₹${p['discountPrice'] ?? p['price']} • Stock: ${p['stock'] ?? 0}',
                                style: const TextStyle(
                                    fontSize: 11, color: Color(0xFF64748B)),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isActive,
                          activeColor: const Color(0xFF059669),
                          onChanged: (val) async {
                            final ok = await session.toggleSellerProductStatus(
                                pid, val);
                            if (ok) {
                              setState(() => p['isActive'] = val);
                            }
                          },
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF065F46),
            foregroundColor: Colors.white,
            onPressed: _openAddProductSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Item'),
          ),
        ),
      ],
    );
  }
}
