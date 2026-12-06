import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// "Pesanan selesai" right after checkout, or the order's detail from history.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.justPlaced = false,
  });

  final int orderId;
  final bool justPlaced;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<Order> _order;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _order = AppScope.read(context).repo.order(widget.orderId);
  }

  void _goToTab(int tab) {
    AppScope.read(context).tab.value = tab;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.justPlaced ? 'Pesanan selesai' : 'Detail pesanan'),
      ),
      body: AsyncView<Order>(
        future: _order,
        builder: (context, o) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 10),
                children: [
                  if (widget.justPlaced)
                    const SectionCard(
                      padding: EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.green,
                            child: Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Pesanan selesai!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Terima kasih sudah berbelanja.\nPesananmu telah diterima dengan baik.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF555555)),
                          ),
                        ],
                      ),
                    ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Detail pesanan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F3E7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                o.status,
                                style: const TextStyle(
                                  color: AppColors.green,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SummaryRow('No. pesanan', o.code),
                        SummaryRow('Waktu', dateTime(o.createdAt)),
                        const Divider(),
                        for (final i in o.items)
                          OrderLineTile(
                            image: i.image,
                            name: i.name,
                            variantLabel: i.variantLabel,
                            qty: i.qty,
                            lineTotal: i.price * i.qty,
                          ),
                        const Divider(),
                        SummaryRow('Subtotal produk', rupiah(o.subtotal)),
                        SummaryRow('Ongkos kirim', rupiah(o.shippingFee)),
                        SummaryRow('Biaya layanan', rupiah(o.serviceFee)),
                        const Divider(),
                        SummaryRow(
                          'Total pembayaran',
                          rupiah(o.total),
                          valueColor: AppColors.green,
                        ),
                        SummaryRow(
                          o.paymentMethod,
                          'Lunas',
                          valueColor: AppColors.green,
                        ),
                      ],
                    ),
                  ),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Diterima oleh ${o.address.recipient}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${o.address.phone}\n${o.address.fullText}',
                          style: const TextStyle(color: Color(0xFF555555)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.justPlaced)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _goToTab(1),
                          child: const Text('Lihat transaksi'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _goToTab(0),
                          child: const Text('Belanja lagi'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
