import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Generator Tiket',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomePage(),
    );
  }
}

// model tiket
class TicketModel {
  final String nama;
  final String noHp;
  final String tglLahir;
  final String tipe;
  final int jumlah;
  final String bookingCode;   //uuid.v4() — id acak buat kode booking
  final String transactionId; //uuid.v1() — id berbasis waktu buat no. transaksi
  final String eventId;       //uuid.v5() — id buat event
  final String queueNumber;   //uuid.v6() — id sortable buat no. antrian
  final String logId;         //uuid.v7() — id unix ms buat server log
  final String promoCode;     //uuid.v8() — id custom buat kode promo
  final String rawV4;         //uuid v4 asli, buat scan
  bool isUsed;

  TicketModel({
    required this.nama,
    required this.noHp,
    required this.tglLahir,
    required this.tipe,
    required this.jumlah,
    required this.bookingCode,
    required this.transactionId,
    required this.eventId,
    required this.queueNumber,
    required this.logId,
    required this.promoCode,
    required this.rawV4,
    this.isUsed = false,
  });
}

//halaman 1: form + riwayat tiket
class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _nameCtrl = TextEditingController(text: 'Amadea');
  final _hpCtrl = TextEditingController(text: '081234567890');
  final _tglCtrl = TextEditingController(text: '2004-05-10');
  String _tipe = 'VVIP';
  int _jumlah = 1;
  final _uuid = const Uuid();
  final List<TicketModel> _tickets = [];

  void _generate() {
    if (_nameCtrl.text.isEmpty || _hpCtrl.text.isEmpty || _tglCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('semua field wajib diisi!')),
      );
      return;
    }

    //api 1 — v4: id acak murni, buat kode booking
    final v4 = _uuid.v4();

    //api 2 — v1: id berbasis waktu, buat no. transaksi
    final v1 = _uuid.v1();

    //api 3 — v5: deterministik (input sama = output sama), buat event id
    final v5 = _uuid.v5(Uuid.NAMESPACE_URL, 'ticketin.app/$_tipe');

    //api 4 — v6: kayak v1 tapi lebih sortable, buat no. antrian
    final v6 = _uuid.v6();

    //api 5 — v7: berbasis unix timestamp ms, buat server log id
    final v7 = _uuid.v7();

    //api 6 — v8: custom/experimental, aku pakai buat kode promo
    final v8 = _uuid.v8();

    final tiket = TicketModel(
      nama: _nameCtrl.text,
      noHp: _hpCtrl.text,
      tglLahir: _tglCtrl.text,
      tipe: _tipe,
      jumlah: _jumlah,
      rawV4: v4, // simpan uuid v4 asli buat keperluan scan validasi
      bookingCode: v4.split('-').first.toUpperCase(),
      transactionId: 'TRX-${v1.split('-').last.toUpperCase()}',
      eventId: v5.substring(0, 8).toUpperCase(),
      queueNumber: '#${v6.split('-').first}',
      logId: 'LOG-${v7.split('-').first}',
      promoCode: v8.replaceAll('-', '').substring(0, 6).toUpperCase(),
    );

    setState(() => _tickets.insert(0, tiket));

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(ticket: tiket)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Generator'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            //form buat beli tiket
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _hpCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _tglCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Lahir (YYYY-MM-DD)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.datetime,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _tipe,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Tiket',
                        border: OutlineInputBorder(),
                      ),
                      items: ['VVIP', 'Festival', 'Tribun']
                          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) => setState(() => _tipe = val!),
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Jumlah Tiket',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: _jumlah > 1 ? () => setState(() => _jumlah--) : null,
                            icon: const Icon(Icons.remove_circle_outline),
                            color: Colors.indigo,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '$_jumlah',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            onPressed: _jumlah < 10 ? () => setState(() => _jumlah++) : null,
                            icon: const Icon(Icons.add_circle_outline),
                            color: Colors.indigo,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 8),
                          const Text('tiket', style: TextStyle(fontSize: 14, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _generate,
                      icon: const Icon(Icons.confirmation_number),
                      label: const Text('Beli Tiket'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            //riwayat tiket
            if (_tickets.isNotEmpty) ...[
              Text('Tiket Saya (${_tickets.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ..._tickets.map((t) => Card(
                    child: ListTile(
                      leading: const Icon(Icons.qr_code, color: Colors.indigo),
                      title: Text(t.nama),
                      subtitle: Text('${t.tipe} • ${t.jumlah} tiket • ${t.bookingCode}'),
                      trailing: Text(
                        t.isUsed ? 'Terpakai' : 'Aktif',
                        style: TextStyle(
                            color: t.isUsed ? Colors.grey : Colors.green,
                            fontWeight: FontWeight.bold),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => DetailPage(ticket: t)),
                      ),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

//halaman 2: detail tiket + scan validasi
class DetailPage extends StatefulWidget {
  final TicketModel ticket;
  const DetailPage({super.key, required this.ticket});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late bool _isUsed;

  @override
  void initState() {
    super.initState();
    //ambil status awal dari tiket
    _isUsed = widget.ticket.isUsed;
  }

  void _scan() {
    //api 7 — isValidUUID: ngecek apakah uuid v4 aslinya valid atau enggak
    //rawV4 dipakai di sini karena dia format uuid lengkap yang bener
    final isValid = Uuid.isValidUUID(fromString: widget.ticket.rawV4);

    //api 8 — parse: ubah uuid string jadi list of bytes (data mentah)
    final bytes = Uuid.parse(widget.ticket.rawV4);

    //api 9 — unparse: balik lagi bytes tadi jadi uuid string
    final unparsed = Uuid.unparse(bytes);

    //api 10 — isValidUUID lagi: ngecek apakah hasil unparse masih valid
    final integrityOk = Uuid.isValidUUID(fromString: unparsed);

    //update status tiket jadi sudah dipakai
    setState(() {
      _isUsed = true;
      widget.ticket.isUsed = true;
    });

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hasil Scan Tiket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isValid && integrityOk ? '✅ TIKET VALID — silakan masuk!' : '❌ TIKET TIDAK VALID',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Text('nama: ${widget.ticket.nama}'),
            Text('no. hp: ${widget.ticket.noHp}'),
            Text('kategori: ${widget.ticket.tipe}'),
            Text('jumlah: ${widget.ticket.jumlah} tiket'),
            Text('kode booking: ${widget.ticket.bookingCode}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.ticket;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tiket'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(' ${t.tipe}',
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo)),
                ),
                const Divider(height: 30),
                //info pemesan
                _row('Nama', t.nama),
                _row('No. HP', t.noHp),
                _row('Tgl. Lahir', t.tglLahir),
                _row('Jumlah Tiket', '${t.jumlah} tiket'),
                const Divider(height: 24),
                //info uuid
                _row('Kode Booking (v4)', t.bookingCode),
                _row('No. Transaksi (v1)', t.transactionId),
                _row('Event ID (v5)', t.eventId),
                _row('No. Antrian (v6)', t.queueNumber),
                _row('Server Log (v7)', t.logId),
                _row('Kode Promo (v8)', t.promoCode),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _isUsed ? null : _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(_isUsed ? 'Sudah Dipakai' : 'Scan Validasi Tiket'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ],
        ),
      );
}