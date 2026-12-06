import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'order_detail_screen.dart';

class TransaksiTab extends StatefulWidget {
  const TransaksiTab({super.key});

  @override
  State<TransaksiTab> createState() => _TransaksiTabState();
}

class _TransaksiTabState extends State<TransaksiTab> with ReloadOnRevision {
  late Future<List<Order>> _orders;
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  void reload() {
    final state = AppScope.read(context);
    final user = state.user;
    if (user == null) return;
    setState(() {
      _orders = state.repo.orders(user.id, query: _query);
    });
  }

  void _onQuery(String q) {
    _query = q;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), reload);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SearchHeader(
          hint: 'Cari Transaksi',
          onChanged: _onQuery,
          onSubmitted: _onQuery,
        ),
        Expanded(
          child: AsyncView<List<Order>>(
            future: _orders,
            onRetry: reload,
            builder: (context, orders) {
              if (orders.isEmpty) {
                return EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: _query.isEmpty
                      ? 'Belum ada transaksi.'
                      : 'Tidak ada transaksi untuk "$_query".',
                );
              }
              final now = DateTime.now();
              final children = <Widget>[];
              String? lastLabel;
              for (final o in orders) {
                final label = dayLabel(o.createdAt, now);
                if (label != lastLabel) {
                  children.add(_DayHeader(label));
                  lastLabel = label;
                }
                children.add(_OrderTile(order: o));
              }
              return ListView(
                padding: const EdgeInsets.only(bottom: 12),
                children: children,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          const Expanded(child: Divider(color: Color(0xFF555555))),
        ],
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final first = order.items.first;
    final more = order.items.length - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderDetailScreen(orderId: order.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductImage(first.image, size: 80),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            first.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                first.variantLabel,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                'x${first.qty}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ),
                          if (more > 0)
                            Text(
                              '+$more produk lain',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            'Total ${rupiah(order.total)}',
                            style: const TextStyle(
                              color: AppColors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  dateTime(order.createdAt),
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
