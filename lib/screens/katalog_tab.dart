import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'beranda_tab.dart';
import 'product_list_screen.dart';

const _categoryIcons = <String, IconData>{
  'Beras': Icons.rice_bowl,
  'Minyak': Icons.water_drop,
  'Daging': Icons.set_meal,
  'Telur': Icons.egg,
  'Susu': Icons.local_drink,
  'Bawang': Icons.spa,
  'Gas': Icons.propane_tank,
  'Garam': Icons.grain,
  'Gula': Icons.cookie,
  'Sabun Mandi': Icons.soap,
  'Deterjen': Icons.local_laundry_service,
  'Sabun Cuci piring': Icons.wash,
  'Popok': Icons.child_care,
  'Sabun Pembersih': Icons.cleaning_services,
  'Sampo': Icons.shower,
  'Rokok': Icons.smoking_rooms,
};

class KatalogTab extends StatefulWidget {
  const KatalogTab({super.key});

  @override
  State<KatalogTab> createState() => _KatalogTabState();
}

class _KatalogTabState extends State<KatalogTab> with ReloadOnRevision {
  late Future<List<Category>> _categories;

  @override
  void reload() => setState(() {
    _categories = AppScope.read(context).repo.categories();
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
          child: AsyncView<List<Category>>(
            future: _categories,
            onRetry: reload,
            builder: (context, categories) {
              final groups = <String, List<Category>>{};
              for (final c in categories) {
                groups.putIfAbsent(c.groupName, () => []).add(c);
              }
              return ListView(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                children: [
                  for (final g in groups.entries)
                    SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.key, style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, box) => Wrap(
                              runSpacing: 12,
                              children: [
                                for (final c in g.value)
                                  SizedBox(
                                    width: box.maxWidth / 5,
                                    child: _CategoryTile(c),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.category);

  final Category category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ProductListScreen(title: category.name, categoryId: category.id),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: Color(0xFFE3F3E7),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _categoryIcons[category.name] ?? Icons.category,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            category.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
