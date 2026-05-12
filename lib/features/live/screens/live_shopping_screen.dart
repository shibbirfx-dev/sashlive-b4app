import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';

// --- Live Shopping Screen -----------------------------------------------------
class LiveShoppingScreen extends StatefulWidget {
  const LiveShoppingScreen({super.key});
  @override
  State<LiveShoppingScreen> createState() => _LiveShoppingScreenState();
}

class _LiveShoppingScreenState extends State<LiveShoppingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final RxString _selectedCategory = 'All'.obs;

  static const _categories = [
    'All',
    'Fashion',
    'Beauty',
    'Electronics',
    'Food',
    'Accessories',
  ];

  static final _products = [
    const _Product(
      id: 'p1',
      name: 'Wireless Earbuds Pro',
      price: 49.99,
      originalPrice: 89.99,
      image: 'https://picsum.photos/seed/prod1/300/300',
      category: 'Electronics',
      sold: 234,
      rating: 4.8,
      isLive: true,
      hostName: 'Luna Star',
    ),
    const _Product(
      id: 'p2',
      name: 'Glow Serum Set',
      price: 29.99,
      originalPrice: 59.99,
      image: 'https://picsum.photos/seed/prod2/300/300',
      category: 'Beauty',
      sold: 567,
      rating: 4.9,
      isLive: true,
      hostName: 'Sofia',
    ),
    const _Product(
      id: 'p3',
      name: 'Oversized Hoodie',
      price: 34.99,
      originalPrice: 54.99,
      image: 'https://picsum.photos/seed/prod3/300/300',
      category: 'Fashion',
      sold: 189,
      rating: 4.7,
      isLive: false,
      hostName: 'Kai 🎵',
    ),
    const _Product(
      id: 'p4',
      name: 'Smart Watch Series 5',
      price: 129.99,
      originalPrice: 199.99,
      image: 'https://picsum.photos/seed/prod4/300/300',
      category: 'Electronics',
      sold: 89,
      rating: 4.6,
      isLive: true,
      hostName: 'Alex Gamer',
    ),
    const _Product(
      id: 'p5',
      name: 'Artisan Coffee Bundle',
      price: 24.99,
      originalPrice: 39.99,
      image: 'https://picsum.photos/seed/prod5/300/300',
      category: 'Food',
      sold: 432,
      rating: 4.9,
      isLive: false,
      hostName: 'Luna Star',
    ),
    const _Product(
      id: 'p6',
      name: 'Crystal Necklace Set',
      price: 19.99,
      originalPrice: 34.99,
      image: 'https://picsum.photos/seed/prod6/300/300',
      category: 'Accessories',
      sold: 678,
      rating: 4.8,
      isLive: true,
      hostName: 'Sofia',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<_Product> get _filtered {
    if (_selectedCategory.value == 'All') return _products;
    return _products
        .where((p) => p.category == _selectedCategory.value)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Live Shopping',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Shopping cart',
            icon:
                const Icon(Icons.shopping_cart_rounded, color: AppColors.white),
            onPressed: () => _showCart(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'Live Deals'),
            Tab(text: 'All Products'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _LiveDealsTab(products: _products.where((p) => p.isLive).toList()),
          _AllProductsTab(
            products: _products,
            filtered: _filtered,
            selectedCategory: _selectedCategory,
            categories: _categories,
          ),
        ],
      ),
    );
  }

  void _showCart(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _CartSheet(),
    );
  }
}

// --- Live Deals Tab -----------------------------------------------------------
class _LiveDealsTab extends StatelessWidget {
  final List<_Product> products;
  const _LiveDealsTab({required this.products});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Live now banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: AppColors.liveGradient,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.live_tv_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔴 LIVE Shopping Now',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Watch hosts showcase products live!',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Live Deals',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...products.map((p) => _ProductCard(product: p, isLiveView: true)),
      ],
    );
  }
}

// --- All Products Tab ---------------------------------------------------------
class _AllProductsTab extends StatelessWidget {
  final List<_Product> products;
  final List<_Product> filtered;
  final RxString selectedCategory;
  final List<String> categories;
  const _AllProductsTab({
    required this.products,
    required this.filtered,
    required this.selectedCategory,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category filter
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final c = categories[i];
              return Obx(() {
                final isSelected = selectedCategory.value == c;
                return GestureDetector(
                  onTap: () => selectedCategory.value = c,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected ? Colors.transparent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      c,
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        ),
        Expanded(
          child: Obx(() {
            final list = filtered;
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => _ProductGridCard(product: list[i]),
            );
          }),
        ),
      ],
    );
  }
}

// --- Product Card (List) ------------------------------------------------------
class _ProductCard extends StatelessWidget {
  final _Product product;
  final bool isLiveView;
  const _ProductCard({required this.product, this.isLiveView = false});

  @override
  Widget build(BuildContext context) {
    final discount =
        ((1 - product.price / product.originalPrice) * 100).toInt();
    return GestureDetector(
      onTap: () => _showProductSheet(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Image.network(
                    product.image,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 80,
                      height: 80,
                      color: AppColors.surface,
                      child: const Icon(Icons.image_rounded,
                          color: AppColors.grey),
                    ),
                  ),
                  if (product.isLive)
                    Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.liveRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '\$${product.originalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 11,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '-$discount%',
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.coinGold,
                        size: 12,
                      ),
                      Text(
                        ' ${product.rating}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const Text(
                        ' · ',
                        style: TextStyle(color: AppColors.grey, fontSize: 11),
                      ),
                      Text(
                        '${product.sold} sold',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 8,
                        backgroundImage:
                            NetworkImage('https://i.pravatar.cc/150?img=5'),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        product.hostName,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                // If host is live, pin the product to the stream
                if (Get.isRegistered<LiveController>()) {
                  final liveCtrl = Get.find<LiveController>();
                  if (liveCtrl.isHost.value && liveCtrl.isLive.value) {
                    liveCtrl.pinProduct({
                      'id': product.id,
                      'name': product.name,
                      'price': product.price,
                      'image': product.image,
                    });
                    return;
                  }
                }
                Get.snackbar(
                  '🛒 Added to Cart',
                  '${product.name} added to your cart',
                  backgroundColor: AppColors.success.withValues(alpha: 0.9),
                  colorText: Colors.white,
                  duration: const Duration(seconds: 2),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Obx(() {
                  final isLiveHost = Get.isRegistered<LiveController>() &&
                      Get.find<LiveController>().isHost.value &&
                      Get.find<LiveController>().isLive.value;
                  return Icon(
                    isLiveHost
                        ? Icons.push_pin_rounded
                        : Icons.add_shopping_cart_rounded,
                    color: Colors.white,
                    size: 18,
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ProductDetailSheet(product: product),
    );
  }
}

// --- Product Grid Card --------------------------------------------------------
class _ProductGridCard extends StatelessWidget {
  final _Product product;
  const _ProductGridCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final discount =
        ((1 - product.price / product.originalPrice) * 100).toInt();
    return GestureDetector(
      onTap: () => showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => _ProductDetailSheet(product: product),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                    child: Image.network(
                      product.image,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.image_rounded,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ),
                  if (product.isLive)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.liveRed,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '-$discount%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          Get.snackbar(
                            '🛒 Added!',
                            '${product.name} added to cart',
                            backgroundColor:
                                AppColors.success.withValues(alpha: 0.9),
                            colorText: Colors.white,
                            duration: const Duration(seconds: 2),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Product Detail Sheet -----------------------------------------------------
class _ProductDetailSheet extends StatelessWidget {
  final _Product product;
  const _ProductDetailSheet({required this.product});

  @override
  Widget build(BuildContext context) {
    final discount =
        ((1 - product.price / product.originalPrice) * 100).toInt();
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      product.image,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        height: 220,
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.image_rounded,
                          color: AppColors.grey,
                          size: 60,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product.name,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '\$${product.originalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-$discount% OFF',
                          style: const TextStyle(
                            color: AppColors.error,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.coinGold,
                        size: 16,
                      ),
                      Text(
                        ' ${product.rating} · ${product.sold} sold',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Sold by',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundImage:
                            NetworkImage('https://i.pravatar.cc/150?img=5'),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        product.hostName,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (product.isLive) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.liveRed,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LIVE NOW',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Buy button
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Get.snackbar(
                      '?? Added to Cart',
                      '${product.name} added to your cart',
                      backgroundColor: AppColors.success.withValues(alpha: 0.9),
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.shopping_cart_rounded,
                      color: AppColors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      Get.back();
                      Get.snackbar(
                        '? Order Placed!',
                        'Your order for ${product.name} has been placed',
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.9),
                        colorText: Colors.white,
                        duration: const Duration(seconds: 3),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text(
                          'Buy Now',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Cart Sheet ---------------------------------------------------------------
class _CartSheet extends StatelessWidget {
  const _CartSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A1A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_cart_rounded,
                  color: AppColors.white,
                  size: 22,
                ),
                SizedBox(width: 10),
                Text(
                  'Your Cart',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: AppColors.grey,
                    size: 56,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Product {
  final String id;
  final String name;
  final double price;
  final double originalPrice;
  final String image;
  final String category;
  final int sold;
  final double rating;
  final bool isLive;
  final String hostName;
  const _Product({
    required this.id,
    required this.name,
    required this.price,
    required this.originalPrice,
    required this.image,
    required this.category,
    required this.sold,
    required this.rating,
    required this.isLive,
    required this.hostName,
  });
}
