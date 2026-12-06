import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'product_detail_screen.dart';
import 'product_list_screen.dart';

class BerandaTab extends StatefulWidget {
  const BerandaTab({super.key});

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<BerandaTab> with ReloadOnRevision {
  late Future<List<Product>> _products;

  @override
  void reload() => setState(() {
    _products = AppScope.read(context).repo.products();
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchHeader(
          hint: 'Cari Produk...',
          onSubmitted: (q) => openSearch(context, q),
        ),
        Expanded(
          child: AsyncView<List<Product>>(
            future: _products,
            onRetry: reload,
            builder: (context, products) => CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                    child: AspectRatio(
                      aspectRatio: 388 / 184,
                      child: ProductImage('assets/images/banner.png'),
                    ),
                  ),
                ),
                if (products.isEmpty)
                  const SliverFillRemaining(
                    child: EmptyState(
                      icon: Icons.storefront,
                      message: 'Belum ada produk.',
                    ),
                  )
                else
                  ProductGrid(
                    products: products,
                    onTap: (p) => openProduct(context, p.id),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

void openProduct(BuildContext context, int productId) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ProductDetailScreen(productId: productId),
    ),
  );
}

void openSearch(BuildContext context, String query) {
  if (query.trim().isEmpty) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          ProductListScreen(title: 'Hasil "${query.trim()}"', query: query),
    ),
  );
}
