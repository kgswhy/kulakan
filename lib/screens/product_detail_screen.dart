import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class _DetailData {
  const _DetailData(this.product, this.variants, this.reviews);
  final Product product;
  final List<Variant> variants;
  final List<Review> reviews;
}

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<_DetailData> _data;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    final repo = AppScope.read(context).repo;
    _data = () async {
      final results = await Future.wait([
        repo.product(widget.productId),
        repo.variants(widget.productId),
        repo.reviews(widget.productId),
      ]);
      return _DetailData(
        results[0] as Product,
        results[1] as List<Variant>,
        results[2] as List<Review>,
      );
    }();
  }

  /// The cheapest variant; the variant can be changed later in the cart.
  Variant _selected(_DetailData d) =>
      d.variants.reduce((a, b) => b.price < a.price ? b : a);

  Future<void> _addToCart(_DetailData d) async {
    final state = AppScope.read(context);
    final v = _selected(d);
    setState(() => _busy = true);
    try {
      await state.repo.addToCart(state.user!.id, d.product.id, v.id, 1);
      await state.refresh();
      if (mounted) {
        showMessage(context, 'Ditambahkan ke keranjang (${v.label}).');
      }
    } catch (e) {
      if (mounted) showMessage(context, 'Gagal menambahkan ke keranjang: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _buyNow(_DetailData d) {
    final v = _selected(d);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          lines: [
            CheckoutLine(
              productId: d.product.id,
              variantId: v.id,
              qty: 1,
              productName: d.product.name,
              image: d.product.image,
              variantLabel: v.label,
              price: v.price,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: AsyncView<_DetailData>(
        future: _data,
        onRetry: () => setState(_load),
        builder: (context, d) => _buildBody(d, _selected(d)),
      ),
      // In the bottomNavigationBar slot so snackbars sit above it, not over it.
      bottomNavigationBar: FutureBuilder<_DetailData>(
        future: _data,
        builder: (context, snap) {
          final d = snap.data;
          if (d == null) return const SizedBox.shrink();
          return _BottomBar(
            busy: _busy,
            onAddToCart: () => _addToCart(d),
            onBuy: () => _buyNow(d),
          );
        },
      ),
    );
  }

  Widget _buildBody(_DetailData d, Variant v) {
    final p = d.product;
    final sesuai = d.reviews.where((r) => r.rating >= 4).length;
    return ListView(
      children: [
        AspectRatio(aspectRatio: 1, child: ProductImage(p.image)),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (v.discountPercent != null) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.green,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        '-${v.discountPercent}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Rp',
                          style: TextStyle(fontSize: 12),
                        ),
                        TextSpan(text: rupiah(v.price).substring(2)),
                      ],
                    ),
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  if (v.originalPrice != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text(
                        rupiah(v.originalPrice!),
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                p.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 20,
                    color: AppColors.green,
                  ),
                  SizedBox(width: 4),
                  Text('Bebas pengembalian', style: TextStyle(fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        Container(height: 4, color: const Color(0xFFD9D9D9)),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(4, 2, 10, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('${p.rating}', style: const TextStyle(fontSize: 14)),
                  const Icon(Icons.star, color: Color(0xFFFFB800), size: 16),
                  const Spacer(),
                  Text(
                    'Membantu (${d.reviews.length})',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.muted),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Barang sesuai ($sesuai)',
                  style: const TextStyle(fontSize: 8, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (d.reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Belum ada ulasan.',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              for (final r in d.reviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_circle_outlined,
                            size: 13,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            r.userName,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 2, top: 2),
                        child: Text(
                          r.body,
                          style: const TextStyle(fontSize: 8),
                        ),
                      ),
                      if (p.image != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 2, top: 4),
                          child: Row(
                            children: [
                              for (var i = 0; i < 3; i++)
                                Padding(
                                  padding: const EdgeInsets.only(right: 13),
                                  child: ProductImage(p.image, size: 60),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.busy,
    required this.onAddToCart,
    required this.onBuy,
  });

  final bool busy;
  final VoidCallback onAddToCart;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 46,
        child: Row(
          children: [
            Expanded(
              flex: 59,
              child: Material(
                color: AppColors.detailTeal,
                child: InkWell(
                  onTap: busy ? null : onAddToCart,
                  child: Center(
                    child: busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.add_shopping_cart,
                            color: Colors.white,
                            semanticLabel: 'Tambah ke keranjang',
                          ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 41,
              child: Material(
                color: AppColors.green,
                child: InkWell(
                  onTap: onBuy,
                  child: const Center(
                    child: Text(
                      'Beli',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "- [n] +" stepper used on detail and cart.
class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChanged,
    this.min = 0,
  });

  final int qty;
  final ValueChanged<int> onChanged;
  final int min;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Kurangi',
          visualDensity: VisualDensity.compact,
          onPressed: qty > min ? () => onChanged(qty - 1) : null,
          icon: const Icon(Icons.remove, size: 18),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 28),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          color: const Color(0xFFE6E6E6),
          alignment: Alignment.center,
          child: Text('$qty'),
        ),
        IconButton(
          tooltip: 'Tambah',
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(qty + 1),
          icon: const Icon(Icons.add, size: 18),
        ),
      ],
    );
  }
}
