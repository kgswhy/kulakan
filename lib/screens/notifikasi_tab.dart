import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'beranda_tab.dart';
import 'order_detail_screen.dart';

class NotifikasiTab extends StatefulWidget {
  const NotifikasiTab({super.key});

  @override
  State<NotifikasiTab> createState() => _NotifikasiTabState();
}

class _NotifikasiTabState extends State<NotifikasiTab> with ReloadOnRevision {
  late Future<List<AppNotification>> _items;

  @override
  void reload() {
    final state = AppScope.read(context);
    final user = state.user;
    if (user == null) return;
    setState(() {
      _items = state.repo.notifications(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchHeader(
          hint: 'Cari Produk...',
          onSubmitted: (q) => openSearch(context, q),
        ),
        Expanded(
          child: AsyncView<List<AppNotification>>(
            future: _items,
            onRetry: reload,
            builder: (context, items) => items.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none,
                    message: 'Belum ada notifikasi.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _NotificationTile(items[i]),
                  ),
          ),
        ),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.n);

  final AppNotification n;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: n.orderId == null
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderId: n.orderId!),
                  ),
                ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.green,
                      size: 30,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      dateShort(n.createdAt),
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF444444),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductImage(n.image, size: 80),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pesanan selesai',
                            style: TextStyle(
                              color: AppColors.green,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            n.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
