import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'beranda_tab.dart';

/// Products for a search query or a category.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({
    super.key,
    required this.title,
    this.query,
    this.categoryId,
  });

  final String title;
  final String? query;
  final int? categoryId;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late Future<List<Product>> _products;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  void _load() {
    _products = AppScope.read(context).repo
        .products(query: widget.query, categoryId: widget.categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: AsyncView<List<Product>>(
        future: _products,
        onRetry: () => setState(_load),
        builder: (context, products) => products.isEmpty
            ? const EmptyState(
                icon: Icons.search_off,
                message: 'Produk tidak ditemukan.\nCoba kata lain.',
              )
            : CustomScrollView(
                slivers: [
                  ProductGrid(
                    products: products,
                    onTap: (p) => openProduct(context, p.id),
                  ),
                ],
              ),
      ),
    );
  }
}
