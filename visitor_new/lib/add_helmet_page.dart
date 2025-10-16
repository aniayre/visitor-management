import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'app_drawer.dart';
import 'widgets/profile_popup.dart';
import 'services.dart';

class AddHelmetPage extends StatefulWidget {
  const AddHelmetPage({super.key});

  @override
  State<AddHelmetPage> createState() => _AddHelmetPageState();
}

class _AddHelmetPageState extends State<AddHelmetPage> {
  final _formKey = GlobalKey<FormState>();
  final _helmetIdController = TextEditingController();
  final _helmetColorController = TextEditingController();
  final Services _services = Services();

  List<Map<String, dynamic>> _helmets = [];

  @override
  void initState() {
    super.initState();
    _loadHelmetsFromServer();
  }

  // ✅ Load helmets from backend
  Future<void> _loadHelmetsFromServer() async {
    final helmets = await _services.fetchHelmets();
    setState(() {
      _helmets = helmets;
    });
  }

  // ✅ Generate unique helmet ID locally
  String _generateHelmetId() {
    final rand = Random();
    return 'HTCS${100000 + rand.nextInt(900000)}';
  }

  // ✅ Print QR code
  Future<void> _printQr(String helmetId) async {
    final pdf = pw.Document();
    final qrPainter = QrPainter(
      data: helmetId,
      version: QrVersions.auto,
      gapless: true,
    );
    final image = await qrPainter.toImageData(200);
    final bytes = image!.buffer.asUint8List();

    pdf.addPage(
      pw.Page(
        build: (context) => pw.Center(
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text(
                'Helmet ID: $helmetId',
                style: pw.TextStyle(fontSize: 20),
              ),
              pw.SizedBox(height: 16),
              pw.Image(pw.MemoryImage(bytes), width: 200, height: 200),
            ],
          ),
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // ✅ Confirm before saving
  void _confirmAddHelmet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C3A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            const Text(
              "Do you really want to add the helmet?",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("No"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFCA34D),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _addHelmet();
                  },
                  child: const Text("Yes"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ✅ Add helmet via service → backend → DB
  Future<void> _addHelmet() async {
    final id = _helmetIdController.text;
    final color = _helmetColorController.text;

    final success = await _services.saveHelmetToServer(id, color);

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Failed to save helmet, try again")),
      );
      return;
    }

    // Refresh helmets from server after adding
    await _loadHelmetsFromServer();

    // Show success dialog with QR
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: const Color(0xFF2C2C3A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 60),
        child: Container(
          padding: const EdgeInsets.all(24),
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Helmet Added Successfully!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Text(
                "Helmet ID: $id",
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 16),
              QrImageView(
                data: id,
                version: QrVersions.auto,
                size: 200,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _printQr(id),
                icon: const Icon(Icons.print, color: Colors.white),
                label: const Text(
                  "Print QR",
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFCA34D),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Close",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 600;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C2A),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Add Helmet',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            onPressed: () => ProfilePopup.show(context, _services),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      top: 24,
                      left: 16,
                      right: 16,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWide ? 500 : double.infinity,
                      ),
                      child: _buildFormContent(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🧩 Form UI + Helmet List
  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _helmetIdController,
                  decoration: _inputDecoration('Helmet ID'),
                  readOnly: true,
                  validator: (v) => v!.isEmpty ? 'Generate helmet ID' : null,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFCA34D),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _helmetIdController.text = _generateHelmetId();
                  });
                },
                child: const Text(
                  'Generate ID',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _helmetColorController,
            decoration: _inputDecoration('Helmet Color'),
            validator: (value) => value!.isEmpty ? 'Enter helmet color' : null,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCA34D),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                _confirmAddHelmet();
              }
            },
            child: const Text(
              'Add Helmet',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white38),
          const SizedBox(height: 8),
          const Text(
            "All Helmets",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._helmets.map(
            (h) => Card(
              color: const Color(0xFF2C2C3A),
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                leading: QrImageView(
                  data: h['helmet_id'] ?? '',
                  size: 50,
                  backgroundColor: Colors.white,
                ),
                title: Text(
                  "ID: ${h['helmet_id']}",
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  "Color: ${h['color']}",
                  style: const TextStyle(color: Colors.white70),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: const Color(0xFF2C2C3A),
                        title: const Text(
                          "Confirm Delete",
                          style: TextStyle(color: Colors.white),
                        ),
                        content: Text(
                          "Delete helmet ${h['helmet_id']}?",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text(
                              "Cancel",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text(
                              "Delete",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      final success = await _services.deleteHelmet(
                        h['helmet_id'],
                      );
                      if (success) {
                        setState(() {
                          _helmets.removeWhere(
                            (item) => item['helmet_id'] == h['helmet_id'],
                          );
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("✅ Deleted helmet ${h['helmet_id']}"),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("❌ Failed to delete helmet"),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white54),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white),
      ),
    );
  }
}
