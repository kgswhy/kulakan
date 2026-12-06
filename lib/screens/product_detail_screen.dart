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
  int? _variantId;
  int _qty = 1;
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

  Variant _selected(_DetailData d) => d.variants.firstWhere(
    (v) => v.id == _variantId,
    orElse: () => d.variants.first,
  );

  Future<void> _addToCart(_DetailData d) async {
    final state = AppScope.read(context);
    final v = _selected(d);
    setState(() => _busy = true);
    try {
      await state.repo.addToCart(state.user!.id, d.product.id, v.id, _qty);
      await state.refresh();
      if (mounted) {
        showMessage(context, 'Ditambahkan ke keranjang ($_qty x ${v.label}).');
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
              qty: _qty,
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
    return ListView(
      children: [
        AspectRatio(aspectRatio: 1, child: ProductImage(p.image)),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (v.discountPercent != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      color: AppColors.green,
                      child: Text(
                        '-${v.discountPercent}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    rupiah(v.price),
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (v.originalPrice != null)
                    Text(
                      rupiah(v.originalPrice!),
                      style: const TextStyle(
                        color: AppColors.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                p.name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: AppColors.green,
                  ),
                  SizedBox(width: 4),
                  Text('Bebas pengembalian', style: TextStyle(fontSize: 13)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pilih varian',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in d.variants)
                    ChoiceChip(
                      label: Text('${option.label} • ${rupiah(option.price)}'),
                      selected: option.id == v.id,
                      onSelected: (_) => setState(() => _variantId = option.id),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Jumlah',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  QtyStepper(
                    qty: _qty,
                    onChanged: (q) => setState(() => _qty = q),
                    min: 1,
                  ),
                ],
              ),
              if (p.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  p.description,
                  style: const TextStyle(color: Color(0xFF555555)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('${p.rating}', style: const TextStyle(fontSize: 18)),
                  const Icon(Icons.star, color: Color(0xFFFFB800), size: 20),
                  const Spacer(),
                  Text(
                    '${p.sold} terjual',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
              const Divider(),
              if (d.reviews.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Belum ada ulasan.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
              for (final r in d.reviews)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.account_circle_outlined,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            r.userName,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(width: 8),
                          for (var i = 0; i < r.rating; i++)
                            const Icon(
                              Icons.star,
                              size: 13,
                              color: Color(0xFFFFB800),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(r.body, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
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
        height: 56,
        child: Row(
          children: [
            Expanded(
              child: Material(
                color: AppColors.teal,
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
              child: Material(
                color: AppColors.green,
                child: InkWell(
                  onTap: onBuy,
                  child: const Center(
                    child: Text(
                      'Beli',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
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
