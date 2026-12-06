import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';
import 'product_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with ReloadOnRevision {
  late Future<(List<CartLine>, Map<int, List<Variant>>)> _data;

  @override
  void reload() {
    final state = AppScope.read(context);
    setState(() {
      _data = () async {
        final cart = await state.repo.cart(state.user!.id);
        final variants = <int, List<Variant>>{};
        for (final productId in cart.map((c) => c.productId).toSet()) {
          variants[productId] = await state.repo.variants(productId);
        }
        return (cart, variants);
      }();
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) showMessage(context, 'Gagal menyimpan perubahan: $e');
    }
    if (mounted) await AppScope.read(context).refresh();
  }

  Future<void> _decrement(CartLine line) async {
    if (line.qty > 1) {
      await _run(
        () => AppScope.read(context).repo.setCartQty(line.id, line.qty - 1),
      );
      return;
    }
    final remove = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text(
          '${line.productName} (${line.variantLabel}) akan dihapus dari keranjang.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (remove == true && mounted) {
      await _run(() => AppScope.read(context).repo.setCartQty(line.id, 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Saya')),
      body: AsyncView(
        future: _data,
        onRetry: reload,
        builder: (context, data) {
          final (cart, variants) = data;
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_cart_outlined,
              message: 'Keranjangmu masih kosong.',
              action: FilledButton(
                onPressed: () {
                  state.tab.value = 0;
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
                child: const Text('Mulai belanja'),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.only(top: 6),
            itemCount: cart.length,
            itemBuilder: (_, i) => _CartTile(
              line: cart[i],
              variants: variants[cart[i].productId] ?? const [],
              onSelected: (v) =>
                  _run(() => state.repo.setCartSelected(cart[i].id, v)),
              onVariant: (variantId) => _run(
                () => state.repo.changeCartVariant(cart[i].id, variantId),
              ),
              onIncrement: () => _run(
                () => state.repo.setCartQty(cart[i].id, cart[i].qty + 1),
              ),
              onDecrement: () => _decrement(cart[i]),
            ),
          );
        },
      ),
      // In the bottomNavigationBar slot so snackbars sit above it, not over it.
      bottomNavigationBar: FutureBuilder(
        future: _data,
        builder: (context, snap) {
          final cart = snap.data?.$1;
          if (cart == null || cart.isEmpty) return const SizedBox.shrink();
          final selected = cart.where((c) => c.selected).toList();
          final total = selected.fold(0, (s, c) => s + c.lineTotal);
          final allSelected = selected.length == cart.length;
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(4, 8, 12, 8),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Checkbox(
                    value: allSelected,
                    onChanged: (v) => _run(
                      () => state.repo.setAllCartSelected(
                        state.user!.id,
                        v ?? false,
                      ),
                    ),
                  ),
                  const Text('Semua', style: TextStyle(fontSize: 17)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      rupiah(total),
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: selected.isEmpty
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CheckoutScreen(
                                lines: selected
                                    .map(CheckoutLine.fromCart)
                                    .toList(),
                              ),
                            ),
                          ),
                    child: Text('Beli (${selected.length})'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({
    required this.line,
    required this.variants,
    required this.onSelected,
    required this.onVariant,
    required this.onIncrement,
    required this.onDecrement,
  });

  final CartLine line;
  final List<Variant> variants;
  final ValueChanged<bool> onSelected;
  final ValueChanged<int> onVariant;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(2, 6, 4, 6),
      child: Row(
        children: [
          Checkbox(
            value: line.selected,
            onChanged: (v) => onSelected(v ?? false),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: ProductImage(line.image, size: 80),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6E6E6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: line.variantId,
                            isDense: true,
                            isExpanded: true,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                            items: [
                              for (final v in variants)
                                DropdownMenuItem(
                                  value: v.id,
                                  child: Text(v.label),
                                ),
                            ],
                            onChanged: (id) {
                              if (id != null) onVariant(id);
                            },
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    QtyStepper(
                      qty: line.qty,
                      min: 0,
                      onChanged: (q) =>
                          q > line.qty ? onIncrement() : onDecrement(),
                    ),
                  ],
                ),
                Text(
                  rupiah(line.price),
                  style: const TextStyle(color: AppColors.green, fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
