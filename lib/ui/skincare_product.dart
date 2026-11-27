import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glow_glass/bloc/product/bloc/product_bloc.dart';
import 'package:glow_glass/model/product_model.dart';

class GlowUp extends StatelessWidget {
  const GlowUp({super.key});

  @override
  Widget build(BuildContext context) {
    return const WebViewportWrapper(child: HomeScreen());
  }
}

/// Centers the mobile UI cleanly on a desktop web browser
class WebViewportWrapper extends StatelessWidget {
  final Widget child;
  const WebViewportWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD8D0C5),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 860),
          decoration: BoxDecoration(
            color: const Color(0xFFF4EFEA),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }
}

// ============================================================================
// SCREEN 1: HOME CATALOG (WIRED TO ProductBloc + MAKEUP API)
// ============================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _categories = ['All', 'Foundation', 'Lipstick', 'Mascara', 'Blush'];
  String _selected = 'All';

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(LoadProducts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4EFEA),
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Nav
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.menu, size: 22, color: Color(0xFF171614)),
                    Text(
                      'Glow Glass',
                      style: TextStyle(
                        fontSize: 20,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF171614),
                      ),
                    ),
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 22,
                      color: Color(0xFF171614),
                    ),
                  ],
                ),
              ),
              // Hero Title
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'Glow Up with \nMaybeline',
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF171614),
                        ),
                      ),
                    ),
                    Icon(Icons.search, size: 24, color: Color(0xFF171614)),
                  ],
                ),
              ),
              // Filter Chips
              SizedBox(
                height: 36,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = _categories[i];
                    final active = _selected == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selected = cat),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF171614)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Text(
                              cat,
                              style: TextStyle(
                                fontSize: 13,
                                color: active
                                    ? Colors.white
                                    : const Color(0xFF171614),
                              ),
                            ),
                            if (cat != 'All') ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.close,
                                size: 13,
                                color: active
                                    ? Colors.white70
                                    : const Color(0xFF8E877F),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              // Product Grid from ProductBloc
              Expanded(
                child: BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state is ProductLoading || state is ProductInitial) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF171614),
                        ),
                      );
                    }

                    if (state is ProductError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.red),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => context
                                    .read<ProductBloc>()
                                    .add(LoadProducts()),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (state is ProductLoaded) {
                      final items = _selected == 'All'
                          ? state.products
                          : state.products
                                .where(
                                  (p) =>
                                      p.category.toLowerCase() ==
                                      _selected.toLowerCase(),
                                )
                                .toList();

                      if (items.isEmpty) {
                        return const Center(child: Text('No products found'));
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.64,
                            ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return _ProductTile(product: items[index]);
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
          // Floating Bottom Nav
          Positioned(
            left: 24,
            right: 24,
            bottom: 20,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF171614),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const Icon(
                    Icons.home_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                  const Icon(
                    Icons.favorite_border,
                    color: Colors.white60,
                    size: 22,
                  ),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WebViewportWrapper(
                          child: CartPreviewScreen(),
                        ),
                      ),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      color: Colors.white60,
                      size: 22,
                    ),
                  ),
                  const Icon(
                    Icons.person_outline,
                    color: Colors.white60,
                    size: 22,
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

class _ProductTile extends StatelessWidget {
  final ProductModel product;
  const _ProductTile({required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              WebViewportWrapper(child: ProductDetailScreen(product: product)),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFE6DDD0),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF171614),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${product.brand} · ${product.category}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF8E877F)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _ProductImage(url: product.imageUrl),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF171614),
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Color(0xFF171614),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String url;
  const _ProductImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return const Icon(Icons.spa_outlined, size: 48, color: Color(0xFF5A4E42));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.spa_outlined, size: 48, color: Color(0xFF5A4E42)),
      ),
    );
  }
}

// ============================================================================
// SCREEN 2: PRODUCT DETAIL
// ============================================================================

class ProductDetailScreen extends StatefulWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = ['Description', 'How To Use', 'Ingredients'];
    final contents = [
      widget.product.description,
      'Apply evenly onto clean, dry skin. Blend gently for a smooth, natural finish.',
      'Aqua (Water), Niacinamide, Glycerin, Panthenol, Sodium Hyaluronate, Tocopherol.',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFEA),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _roundBtn(Icons.chevron_left, () => Navigator.pop(context)),
                Expanded(
                  child: Text(
                    widget.product.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                _roundBtn(Icons.notifications_none_rounded, () {}),
              ],
            ),
          ),
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _ProductImage(url: widget.product.imageUrl),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        widget.product.category,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'By ${widget.product.brand}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF8E877F),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(tabs.length, (i) {
                      final active = _tab == i;
                      return GestureDetector(
                        onTap: () => setState(() => _tab = i),
                        child: Container(
                          padding: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: active
                                    ? const Color(0xFF171614)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                          ),
                          child: Text(
                            tabs[i],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: active
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: active
                                  ? const Color(0xFF171614)
                                  : const Color(0xFF8E877F),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        contents[_tab],
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: Color(0xFF4A4642),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF171614),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Price',
                      style: TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                    Text(
                      '\$${widget.product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF171614),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 34,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const WebViewportWrapper(child: CartPreviewScreen()),
                    ),
                  ),
                  child: const Text(
                    'Add to Cart',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: const Color(0xFF171614)),
    ),
  );
}

// ============================================================================
// SCREEN 3: STATIC CART PREVIEW
// ============================================================================

class CartPreviewScreen extends StatelessWidget {
  const CartPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sampleItems = [
      ProductModel(
        id: '1',
        brand: 'Maybelline',
        name: 'Fit Me Matte + Poreless Foundation',
        category: 'Foundation',
        description:
            'Lightweight liquid foundation for a natural matte finish.',
        price: 10.99,
        imageUrl: '',
      ),
      ProductModel(
        id: '2',
        brand: 'Maybelline',
        name: 'SuperStay Matte Ink Lip Color',
        category: 'Lipstick',
        description: 'Long-wearing saturated matte liquid lipstick.',
        price: 11.49,
        imageUrl: '',
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4EFEA),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, size: 26),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'My cart',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                const Icon(Icons.notifications_none_rounded, size: 22),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: sampleItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                final item = sampleItems[i];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 74,
                        height: 88,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6DDD0),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: _ProductImage(url: item.imageUrl),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Color(0xFF8E877F),
                                ),
                              ],
                            ),
                            Text(
                              item.category,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF8E877F),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '\$${item.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(0xFFF4EFEA),
                                      child: Icon(
                                        Icons.add,
                                        size: 13,
                                        color: Colors.black,
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Text(
                                        '1',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: Color(0xFFF4EFEA),
                                      child: Icon(
                                        Icons.remove,
                                        size: 13,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Column(
              children: [
                _SummaryLine('Delivery:', '\$5.00'),
                SizedBox(height: 8),
                _SummaryLine('Discount:', '\$2.00'),
                SizedBox(height: 8),
                _SummaryLine('Total:', '\$27.48'),
                Divider(height: 24, color: Color(0xFFDAD2C8)),
                _SummaryLine('Subtotal:', '\$25.48', bold: true),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF171614),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$27.48',
                      style: TextStyle(
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.white54,
                      ),
                    ),
                    Text(
                      '\$25.48',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF171614),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: () {},
                  child: const Text(
                    'Checkout',
                    style: TextStyle(fontWeight: FontWeight.w600),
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

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _SummaryLine(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            color: bold ? const Color(0xFF171614) : const Color(0xFF6B655E),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 20 : 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
