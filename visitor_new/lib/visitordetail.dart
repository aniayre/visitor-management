// ignore_for_file: deprecated_member_use, curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qr_flutter/qr_flutter.dart';
import 'services.dart';
import 'package:http/http.dart' as http;

class VisitorDetailModal extends StatefulWidget {
  final dynamic visitor;
  final Services services;
  final String qrToken;
  final VoidCallback? onExit;

  const VisitorDetailModal({
    required this.visitor,
    required this.services,
    required this.qrToken,
    super.key,
    this.onExit,
  });

  @override
  State<VisitorDetailModal> createState() => _VisitorDetailModalState();
}

class _VisitorDetailModalState extends State<VisitorDetailModal> {
  List<dynamic> history = [];
  bool loadingHistory = true;
  bool isExiting = false;
  bool showRevisitForm = false;
  bool isRevisiting = false;
  String? selectedPurpose;
  String? selectedPerson;
  List<Map<String, dynamic>> purposes = [];
  List<Map<String, dynamic>> employees = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _loadDropdowns();
  }

  // ---------- Fetch Data ----------
  Future<void> _loadHistory() async {
    if (!mounted) return;

    setState(() => loadingHistory = true);

    try {
      // Get visitor ID from transactionId or id
      final dynamic rawVisitorId = widget.visitor['transactionId'] ?? widget.visitor['id'];
      if (rawVisitorId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor ID is missing')),
        );
        setState(() => history = []);
        return;
      }

      // Ensure integer ID
      final int visitorId = rawVisitorId is int
          ? rawVisitorId
          : int.tryParse(rawVisitorId.toString()) ?? 0;

      if (visitorId == 0) {
        setState(() => history = []);
        return;
      }

      // Fetch visitor history
      final res = await widget.services.getVisitHistory(visitorId);
      if (res['success'] == true && res['data'] != null) {
        setState(() => history = res['data']);
      } else {
        setState(() => history = []);
      }
    } catch (e) {
      debugPrint('Failed to load visitor history: $e');
      setState(() => history = []);
    } finally {
      if (mounted) setState(() => loadingHistory = false);
    }
  }


  String formatDate(String? dtStr) {
    if (dtStr == null || dtStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dtStr).toLocal();
      return "${dt.day.toString().padLeft(2,'0')}/"
          "${dt.month.toString().padLeft(2,'0')}/"
          "${dt.year}";
    } catch (_) { return dtStr; }
  }

  String formatTime(String? dtStr) {
    if (dtStr == null || dtStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dtStr).toLocal();
      return "${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}";
    } catch (_) { return dtStr; }
  }

  Future<void> _loadDropdowns() async {
    try {
      final p = await widget.services.getPurposes();
      final e = await widget.services.getEmployees();
      if (mounted) setState(() {
        purposes = p;
        employees = e;
      });
    } catch (e) {
      debugPrint("Dropdown load failed: $e");
    }
  }



  // ---------- Print PDF ----------
  Future<void> _printVisitorCard() async {
    final pdf = pw.Document();

    // 1️⃣ Generate QR image
    final qrData = await QrPainter(
      data: widget.qrToken,
      version: QrVersions.auto,
      gapless: true,
    ).toImageData(200);

    if (qrData == null) return;
    final qrImage = pw.MemoryImage(qrData.buffer.asUint8List());

    // 2️⃣ Load visitor photo
    pw.MemoryImage? visitorPhoto;
    final photoUrl = widget.visitor['photo_path'];
    if (photoUrl != null && photoUrl.isNotEmpty) {
      try {
        final response = await http.get(Uri.parse(photoUrl));
        if (response.statusCode == 200) {
          visitorPhoto = pw.MemoryImage(response.bodyBytes);
        }
      } catch (_) {}
    }

    // 3️⃣ Create PDF page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a6.landscape, // ID card size
        build: (context) => pw.Container(
          decoration: pw.BoxDecoration(
            border: pw.Border.all(width: 1.5),
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // 🔹 Header bar
              pw.Container(
                color: PdfColors.blue900,
                padding: const pw.EdgeInsets.all(6),
                child: pw.Center(
                  child: pw.Text(
                    "Visitor Pass",
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold),
                  ),
                ),
              ),

              pw.SizedBox(height: 8),

              // 🔹 Body: Photo | Details | QR
              pw.Expanded(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(8),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      // Visitor photo
                      if (visitorPhoto != null)
                        pw.Container(
                          width: 70,
                          height: 90,
                          child: pw.Image(visitorPhoto, fit: pw.BoxFit.cover),
                        )
                      else
                        pw.Container(
                          width: 70,
                          height: 90,
                          color: PdfColors.grey300,
                          child: pw.Center(
                            child: pw.Text("No Photo", style: pw.TextStyle(fontSize: 8)),
                          ),
                        ),

                      pw.SizedBox(width: 8),

                      // Visitor details
                      pw.Expanded(
                        flex: 2,
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          mainAxisAlignment: pw.MainAxisAlignment.center,
                          children: [
                            pw.Text('Name: ${widget.visitor['name'] ?? ''}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Phone: ${widget.visitor['phone'] ?? ''}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Email: ${widget.visitor['email'] ?? ''}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Purpose: ${widget.visitor['purpose'] ?? ''}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Meet: ${widget.visitor['person_to_meet'] ?? ''}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Guests: ${widget.visitor['no_of_guests'] ?? '0'}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('Guest Names: ${widget.visitor['guest_names'] ?? '-'}', style: pw.TextStyle(fontSize: 9)),
                            pw.Text('In: ${formatTime(widget.visitor['entry_time'])}', style: pw.TextStyle(fontSize: 9)),
                            if (widget.visitor['status'] == 'out')
                              pw.Text('Out: ${formatTime(widget.visitor['exit_time'])}', style: pw.TextStyle(fontSize: 9)),
                          ],
                        ),
                      ),

                      pw.SizedBox(width: 8),

                      // QR Code
                      pw.Container(width: 70, height: 70, child: pw.Image(qrImage)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // 4️⃣ Print PDF
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // ---------- Exit ----------
  Future<void> _markExit()  async {
    if (!mounted) return;

    final visitorId = widget.visitor['transactionId'];
    if (visitorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Visitor ID is missing')),
      );
      return;
    }

    try {
      // ensure ID is int
      await widget.services.markVisitorExit(visitorId is int ? visitorId : int.parse(visitorId.toString()));

      if (mounted) {
        setState(() {
          widget.visitor['status'] = 'out';
        });

        // call parent callback if any
        widget.onExit?.call();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Visitor marked as OUT')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exit failed: $e')),
        );
      }
    }
  }
  // ---------- Revisit ----------
  Future<void> _markRevisit() async {
    if (selectedPurpose == null || selectedPerson == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select purpose and person')),
      );
      return;
    }
    if (mounted) setState(() => isRevisiting = true);

    try {
      final payload = {
        'phone': widget.visitor['phone'],
        'inbyid': 1,
        'empid': selectedPerson,
        'purposeid': selectedPurpose,
        'visitorphoto': widget.visitor['photo_path'],
      };
      final res = await widget.services.markVisitorRevisit(payload);
      if (mounted) {
        setState(() {
          widget.visitor['status'] = 'in';
          showRevisitForm = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Revisit saved')),
        );
        Navigator.of(context).pop({'refresh': true});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Revisit failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isRevisiting = false);
    }
  }

  // ---------- UI Components ----------
  InputDecoration _dropdownDecoration(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white70),
    filled: true,
    fillColor: Colors.white10,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );

  Widget _buildRevisitForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: selectedPurpose,
            decoration: _dropdownDecoration("Purpose"),
            dropdownColor: const Color(0xFF2A2A3F),
            style: const TextStyle(color: Colors.white),
            items: purposes
                .map((p) => DropdownMenuItem(
              value: p['id'].toString(),
              child: Text(p['name']),
            ))
                .toList(),
            onChanged: (val) => setState(() => selectedPurpose = val),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: selectedPerson,
            decoration: _dropdownDecoration("Person to Meet"),
            dropdownColor: const Color(0xFF2A2A3F),
            style: const TextStyle(color: Colors.white),
            items: employees
                .map((e) => DropdownMenuItem(
              value: e['id'].toString(),
              child: Text(e['name']),
            ))
                .toList(),
            onChanged: (val) => setState(() => selectedPerson = val),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: isRevisiting ? null : _markRevisit,
            icon: const Icon(Icons.save, color: Colors.white),
            label: Text(
              isRevisiting ? 'Saving...' : 'Save',
              style: const TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCA34D),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Main Build ----------
  @override
  Widget build(BuildContext context) {
    final visitor = widget.visitor;
    final statusIn = visitor['status'] == 'in';

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              )
            ]),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Visitor Card
                    Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      color: const Color(0xFF2A2A3F),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left Section
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(visitor['name'] ?? '-',
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: statusIn
                                              ? Colors.green
                                              : Colors.red,
                                          borderRadius:
                                          BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          statusIn ? 'IN' : 'OUT',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Phone: ${visitor['phone'] ?? '-'}',
                                      style: const TextStyle(color: Colors.white70)),
                                  Text('Email: ${visitor['email'] ?? '-'}',
                                      style: const TextStyle(color: Colors.white70)),
                                  Text('Purpose: ${visitor['purpose'] ?? '-'}',
                                      style: const TextStyle(color: Colors.white70)),
                                  Text('Person to Meet: ${visitor['person_to_meet'] ?? '-'}',
                                      style: const TextStyle(color: Colors.white70)),
                                  Text('No. of Guests: ${visitor['guestCount'] ?? 0}',
                                      style: const TextStyle(color: Colors.white70)),
                                  if ((visitor['guestNames'] ?? '').toString().isNotEmpty)
                                    Text('Guest Names: ${visitor['guestNames']}',
                                        style: const TextStyle(color: Colors.white70)),
                                  if ((visitor['vehicleNumbers'] as List?)?.isNotEmpty ?? false)
                                    Text("Vehicles: ${(visitor['vehicleNumbers'] as List).join(', ')}",
                                        style: const TextStyle(color: Colors.white70)),
                                  Text('In Time: ${formatTime(visitor['entry_time'])}',
                                      style: const TextStyle(color: Colors.white70)),
                                  if (!statusIn)
                                    Text('Out Time: ${formatTime(visitor['exit_time'])}',
                                        style: const TextStyle(color: Colors.white70)),
                                  const SizedBox(height: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: _printVisitorCard,
                                        icon: const Icon(Icons.print, color: Colors.white),
                                        label: const Text("Print", style: TextStyle(color: Colors.white)),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // full width button
                                        ),
                                      ),
                                      const SizedBox(height: 8),

                                      if (statusIn)
                                        if (statusIn)
                                          ElevatedButton.icon(
                                            icon: const Icon(Icons.exit_to_app, color: Colors.white),
                                            label: const Text('Mark Exit'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFFFCA34D), // Muted orange
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                            ),
                                            onPressed: () => _markExit(),
                                          ),

                                      if (!statusIn) ...[
                                        ElevatedButton.icon(
                                          onPressed: () => setState(() => showRevisitForm = !showRevisitForm),
                                          icon: const Icon(Icons.refresh, color: Colors.white),
                                          label: const Text("Revisit", style: TextStyle(color: Colors.white)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                                          ),
                                        ),
                                        if (showRevisitForm) _buildRevisitForm(),
                                      ],
                                    ],
                                  ),

                                ],
                              ),
                            ),

                            const SizedBox(width: 12),

                            // Right Section
                            Expanded(
                              flex: 1,
                              child: Column(
                                children: [
                                  if (visitor['photo_path'] != null)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        visitor['photo_path'],
                                        width: 120,
                                        height: 140,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const Icon(
                                            Icons.person,
                                            size: 100,
                                            color: Colors.white30),
                                      ),
                                    ),
                                  const SizedBox(height: 12),
                                  Container(
                                    width: 150,
                                    height: 150,
                                    padding: const EdgeInsets.all(6),
                                    child: CustomPaint(
                                      painter: QrPainter(
                                        data: widget.qrToken,
                                        version: QrVersions.auto,
                                        gapless: true,
                                        color: Colors.black,
                                        emptyColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Visitor History Table
                    const Text('Visit History', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    const Divider(color: Colors.white30),
                    if (loadingHistory)
                      const Center(child: CircularProgressIndicator(color: Colors.white))
                    else if (history.isEmpty)
                      const Text('No history found.', style: TextStyle(color: Colors.white70))
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Date', style: TextStyle(color: Colors.white))),
                            DataColumn(label: Text('In Time', style: TextStyle(color: Colors.white))),
                            DataColumn(label: Text('Out Time', style: TextStyle(color: Colors.white))),
                            DataColumn(label: Text('Person', style: TextStyle(color: Colors.white))),
                            DataColumn(label: Text('Purpose', style: TextStyle(color: Colors.white))),
                          ],
                          rows: history.map((h) {
                            return DataRow(cells: [
                              DataCell(Text(formatDate(h['inTime'] ?? h['InTime']), style: const TextStyle(color: Colors.white70))),
                              DataCell(Text(formatTime(h['inTime'] ?? h['InTime']), style: const TextStyle(color: Colors.white70))),
                              DataCell(Text(formatTime(h['outTime'] ?? h['OutTime']), style: const TextStyle(color: Colors.white70))),
                              DataCell(Text(h['EmployeeName'] ?? '-', style: const TextStyle(color: Colors.white70))),
                              DataCell(Text(h['purpose'] ?? '-', style: const TextStyle(color: Colors.white70))),
                            ]);
                          }).toList(),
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



