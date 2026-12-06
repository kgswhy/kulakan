import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/models.dart';
import '../data/repository.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'order_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.lines});

  final List<CheckoutLine> lines;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late Future<Address?> _address;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadAddress();
  }

  void _loadAddress() {
    final state = AppScope.read(context);
    _address = state.repo.address(state.user!.id);
  }

  int get _subtotal => widget.lines.fold(0, (s, l) => s + l.lineTotal);
  int get _total =>
      _subtotal + Repository.shippingFeeReguler + Repository.serviceFee;

  Future<void> _editAddress(Address? current) async {
    final result = await showModalBottomSheet<Address>(
      context: context,
      isScrollControlled: true,
      builder: (_) => AddressForm(initial: current),
    );
    if (result == null || !mounted) return;
    final state = AppScope.read(context);
    try {
      await state.repo.saveAddress(state.user!.id, result);
      setState(_loadAddress);
    } catch (e) {
      if (mounted) showMessage(context, 'Gagal menyimpan alamat: $e');
    }
  }

  Future<void> _placeOrder(Address address) async {
    final state = AppScope.read(context);
    setState(() => _busy = true);
    try {
      final orderId = await state.repo.placeOrder(
        state.user!.id,
        widget.lines,
        address,
      );
      await state.refresh();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: orderId, justPlaced: true),
        ),
        (r) => r.isFirst,
      );
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, 'Pesanan gagal dibuat: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: AsyncView<Address?>(
        future: _address,
        onRetry: () => setState(_loadAddress),
        builder: (context, address) => ListView(
          padding: const EdgeInsets.only(top: 10),
          children: [
            _addressCard(address),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pesanan kamu (${widget.lines.length} produk)',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final l in widget.lines)
                    OrderLineTile(
                      image: l.image,
                      name: l.productName,
                      variantLabel: l.variantLabel,
                      qty: l.qty,
                      lineTotal: l.lineTotal,
                    ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(
                    'Opsi pengiriman',
                    onChange: () => showMessage(
                      context,
                      'Saat ini hanya tersedia pengiriman Reguler.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SummaryRow(
                    Repository.shippingReguler,
                    rupiah(Repository.shippingFeeReguler),
                    bold: true,
                  ),
                  const Text(
                    'Estimasi tiba 2–3 hari kerja',
                    style: TextStyle(fontSize: 12, color: Color(0xFF555555)),
                  ),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(
                    'Metode pembayaran',
                    onChange: () => showMessage(
                      context,
                      'Saat ini hanya tersedia bayar di tempat (COD).',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(Repository.paymentCod),
                ],
              ),
            ),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan pembayaran',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  SummaryRow('Subtotal produk', rupiah(_subtotal)),
                  SummaryRow(
                    'Ongkos kirim',
                    rupiah(Repository.shippingFeeReguler),
                  ),
                  SummaryRow('Biaya layanan', rupiah(Repository.serviceFee)),
                  const Divider(),
                  SummaryRow(
                    'Total pembayaran',
                    rupiah(_total),
                    valueColor: AppColors.green,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      // In the bottomNavigationBar slot so snackbars sit above it, not over it.
      bottomNavigationBar: FutureBuilder<Address?>(
        future: _address,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const SizedBox.shrink();
          }
          final address = snap.data;
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total pembayaran',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF555555),
                          ),
                        ),
                        Text(
                          rupiah(_total),
                          style: const TextStyle(
                            color: AppColors.green,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: address == null || _busy
                        ? null
                        : () => _placeOrder(address),
                    child: _busy
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            address == null
                                ? 'Isi alamat dulu'
                                : 'Buat pesanan',
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(
    String title, {
    required VoidCallback onChange,
    IconData? icon,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.green, size: 22),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        InkWell(
          onTap: onChange,
          child: const Padding(
            padding: EdgeInsets.all(4),
            child: Text('Ubah', style: TextStyle(color: AppColors.green)),
          ),
        ),
      ],
    );
  }

  Widget _addressCard(Address? address) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(
            'Alamat pengiriman',
            icon: Icons.location_on_outlined,
            onChange: () => _editAddress(address),
          ),
          const SizedBox(height: 8),
          if (address == null)
            OutlinedButton.icon(
              onPressed: () => _editAddress(null),
              icon: const Icon(Icons.add),
              label: const Text('Tambah alamat pengiriman'),
            )
          else ...[
            Text(
              '${address.recipient}  •  ${address.phone}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              address.fullText,
              style: const TextStyle(color: Color(0xFF555555)),
            ),
          ],
        ],
      ),
    );
  }
}

class AddressForm extends StatefulWidget {
  const AddressForm({super.key, this.initial});

  final Address? initial;

  @override
  State<AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<AddressForm> {
  final _form = GlobalKey<FormState>();
  late final _recipient = TextEditingController(
    text: widget.initial?.recipient,
  );
  late final _phone = TextEditingController(text: widget.initial?.phone);
  late final _street = TextEditingController(text: widget.initial?.street);
  late final _city = TextEditingController(text: widget.initial?.city);

  @override
  void dispose() {
    for (final c in [_recipient, _phone, _street, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Wajib diisi.' : null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Alamat pengiriman',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _recipient,
              decoration: const InputDecoration(labelText: 'Nama penerima'),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor HP'),
              validator: (v) {
                final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                return digits.length < 9 ? 'Nomor HP tidak valid.' : null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _street,
              decoration: const InputDecoration(
                labelText: 'Jalan, nomor rumah, RT/RW',
              ),
              validator: _required,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _city,
              decoration: const InputDecoration(
                labelText: 'Kelurahan, kota, provinsi, kode pos',
              ),
              validator: _required,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (!_form.currentState!.validate()) return;
                Navigator.pop(
                  context,
                  Address(
                    recipient: _recipient.text,
                    phone: _phone.text,
                    street: _street.text,
                    city: _city.text,
                  ),
                );
              },
              child: const Text('Simpan alamat'),
            ),
          ],
        ),
      ),
    );
  }
}
