import 'package:flutter/material.dart';
import 'services.dart';
import 'widgets/profile_popup.dart';
import 'app_drawer.dart';
import 'visitordetail.dart';
import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:excel/excel.dart';
import 'qr_scanner_page.dart';

class ClientDataPage extends StatefulWidget {
  const ClientDataPage({super.key});

  @override
  State<ClientDataPage> createState() => _ClientDataPageState();
}

class _ClientDataPageState extends State<ClientDataPage> {
  final Services _services = Services();

  bool isLoading = true;
  String? errorMessage;
  List<dynamic> visitors = [];
  String searchTerm = '';

  @override
  void initState() {
    super.initState();
    _loadVisitors();
  }

  Future<void> _loadVisitors() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final data = await _services.getCurrentVisitors();
      setState(() => visitors = data);
    } catch (e) {
      setState(() => errorMessage = 'Failed to load visitors: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  List<dynamic> get filteredVisitors {
    if (searchTerm.isEmpty) return visitors;
    final term = searchTerm.toLowerCase();
    return visitors.where((v) {
      return (v['name']?.toLowerCase().contains(term) ?? false) ||
          (v['phone']?.toLowerCase().contains(term) ?? false);
    }).toList();
  }

  Future<void> _scanQR() async {
    final qrResult = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QRScannerPlusPage(services: _services),
      ),
    );

    if (qrResult != null && qrResult.isNotEmpty) {
      try {
        final visitor = await _services.getVisitorByQR(qrResult);

        if (visitor != null && mounted) {
          await showDialog(
            context: context,
            builder: (_) => VisitorDetailModal(
              visitor: visitor,
              services: _services,
              qrToken: visitor['qrToken'] ?? '',
            ),
          );
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Visitor not found for this QR')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error fetching visitor: $e')),
          );
        }
      }
    }
  }

  // ---------------- EXPORT FUNCTIONS ----------------
  Future<void> _exportToPDF() async {
    try {
      final pdf = pw.Document();
      pdf.addPage(
        pw.MultiPage(
          build: (context) => [
            pw.Text('Visitor Report',
                style:
                pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: [
                'Name',
                'Phone',
                'Email',
                'Purpose',
                'Person to Meet',
                'In Time',
                'Out Time',
              ],
              data: filteredVisitors.map((v) {
                return [
                  v['name'] ?? '-',
                  v['phone'] ?? '-',
                  v['email'] ?? '-',
                  v['purpose'] ?? '-',
                  v['person_to_meet'] ?? '-',
                  formatTime(v['entry_time'] ?? v['inTime']),
                  formatTime(v['exit_time'] ?? v['outTime']),
                ];
              }).toList(),
            ),
          ],
        ),
      );

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/visitors_report.pdf');
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ PDF saved: ${file.path}')),
        );
      }
    } catch (e) {
      debugPrint("PDF Export failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF export failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _exportToExcel() async {
    try {
      var excel = Excel.createExcel();
      Sheet sheet = excel['Visitors'];

      sheet.appendRow([
        TextCellValue("Name"),
        TextCellValue("Phone"),
        TextCellValue("Email"),
        TextCellValue("Purpose"),
        TextCellValue("Person to Meet"),
        TextCellValue("In Time"),
        TextCellValue("Out Time"),
      ]);

      for (var v in filteredVisitors) {
        sheet.appendRow([
          TextCellValue(v['name'] ?? '-'),
          TextCellValue(v['phone'] ?? '-'),
          TextCellValue(v['email'] ?? '-'),
          TextCellValue(v['purpose'] ?? '-'),
          TextCellValue(v['person_to_meet'] ?? '-'),
          TextCellValue(formatTime(v['entry_time'] ?? v['inTime'])),
          TextCellValue(formatTime(v['exit_time'] ?? v['outTime'])),
        ]);
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/visitors_report.xlsx');
      await file.writeAsBytes(excel.encode()!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ Excel saved: ${file.path}')),
        );
      }
    } catch (e) {
      debugPrint("Excel Export failed: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Excel export failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ---------------- OTHER FUNCTIONS ----------------
  Future<void> _markExit(dynamic visitor) async {
    try {
      await _services.markVisitorExit(visitor['transactionId']);
      await _loadVisitors();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to mark exit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openVisitorDetail(dynamic visitor) async {
    await showDialog(
      context: context,
      builder: (_) => VisitorDetailModal(
        visitor: visitor,
        services: _services,
        qrToken: visitor['qrToken'],
        onExit: _loadVisitors,
      ),
    );
    _loadVisitors();
  }

  String formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(timeStr).toLocal();
      return "${dt.day.toString().padLeft(2, '0')}/"
          "${dt.month.toString().padLeft(2, '0')}/"
          "${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (_) {
      return timeStr;
    }
  }

  Widget _visitorCard(BuildContext context, dynamic visitor, double scale, bool stacked) {
    final statusIn = visitor['status'] == 'in';
    final inTime = formatTime(visitor['entry_time'] ?? visitor['inTime']);
    final outTime = formatTime(visitor['exit_time'] ?? visitor['outTime']);

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                visitor['name'] ?? '-',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16 * scale,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 3 * scale),
              decoration: BoxDecoration(
                color: statusIn ? Colors.green[400] : Colors.red[400],
                borderRadius: BorderRadius.circular(6 * scale),
              ),
              child: Text(
                statusIn ? 'IN' : 'OUT',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12 * scale,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 6 * scale),
        Text('Phone: ${visitor['phone'] ?? '-'}', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        Text('Email: ${visitor['email'] ?? '-'}', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        Text('Purpose: ${visitor['purpose'] ?? '-'}', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        Text('Person to Meet: ${visitor['person_to_meet'] ?? '-'}', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        SizedBox(height: 6 * scale),
        Text('In Time: $inTime', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        Text('Out Time: $outTime', style: TextStyle(color: Colors.white70, fontSize: 13 * scale)),
        SizedBox(height: 8 * scale),
        if (statusIn)
          ElevatedButton.icon(
            icon: Icon(Icons.exit_to_app, color: Colors.white, size: 18 * scale),
            label: Text('Mark Exit', style: TextStyle(fontSize: 14 * scale)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCA34D),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8 * scale)),
            ),
            onPressed: () => _markExit(visitor),
          ),
      ],
    );

    final photo = visitor['photo_path'] != null
        ? Padding(
      padding: EdgeInsets.all(10 * scale),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10 * scale),
        child: Image.network(
          visitor['photo_path'],
          width: stacked ? double.infinity : 120 * scale,
          height: stacked ? 140 * scale : 130 * scale,
          fit: BoxFit.cover,
        ),
      ),
    )
        : const SizedBox.shrink();

    return GestureDetector(
      onTap: () => _openVisitorDetail(visitor),
      child: Card(
        color: const Color(0xFF2A2A3F),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14 * scale)),
        elevation: 4,
        child: AnimatedCrossFade(
          firstChild: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Padding(padding: EdgeInsets.all(12 * scale), child: details)),
              if (!stacked) photo,
            ],
          ),
          secondChild: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: EdgeInsets.all(12 * scale), child: details),
              if (stacked) photo,
            ],
          ),
          crossFadeState: stacked ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 400),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final crossAxisCount = width >= 1100
          ? 3
          : width >= 700
          ? 2
          : 1;
      final scale = (width / 900).clamp(0.85, 1.25);
      final columnWidth = (width - 32) / crossAxisCount;
      final stackedCard = columnWidth < 360;

      return Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1C1C2A),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text('Visitor Data',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_sharp, color: Colors.white),
              onPressed: () => ProfilePopup.show(context, _services),
            ),
          ],
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: 16 * scale),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: 'Search by name or phone',
                          labelStyle: TextStyle(color: Colors.white70, fontSize: 14 * scale),
                          prefixIcon: Icon(Icons.search, color: Colors.white70, size: 22 * scale),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12 * scale),
                          ),
                          fillColor: Colors.white10,
                          filled: true,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12 * scale, horizontal: 12 * scale),
                        ),
                        style: TextStyle(color: Colors.white, fontSize: 14 * scale),
                        onChanged: (val) => setState(() => searchTerm = val),
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF5A8DEE),
                        borderRadius: BorderRadius.circular(12 * scale),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.qr_code_scanner, color: Colors.white, size: 26 * scale),
                        tooltip: 'Scan QR',
                        onPressed: _scanQR,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16 * scale),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _exportToPDF,
                      icon: Icon(Icons.picture_as_pdf, color: Colors.white, size: 18 * scale),
                      label: Text("Export PDF", style: TextStyle(fontSize: 14 * scale)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC54949),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 10 * scale),
                      ),
                    ),
                    SizedBox(width: 10 * scale),
                    ElevatedButton.icon(
                      onPressed: _exportToExcel,
                      icon: Icon(Icons.grid_on, color: Colors.white, size: 18 * scale),
                      label: Text("Export Excel", style: TextStyle(fontSize: 14 * scale)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3C7C3E),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 10 * scale),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16 * scale),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _loadVisitors,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16 * scale),
                    child: filteredVisitors.isEmpty
                        ? ListView(
                      children: [
                        SizedBox(height: 40 * scale),
                        Center(
                          child: Column(
                            children: [
                              Icon(Icons.group_off, color: Colors.white38, size: 50 * scale),
                              SizedBox(height: 8 * scale),
                              Text("No visitors found", style: TextStyle(color: Colors.white54, fontSize: 16 * scale)),
                            ],
                          ),
                        ),
                      ],
                    )
                        : GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12 * scale,
                        mainAxisSpacing: 12 * scale,
                        childAspectRatio: stackedCard ? 0.85 : 1.4,
                      ),
                      itemCount: filteredVisitors.length,
                      itemBuilder: (_, index) =>
                          _visitorCard(context, filteredVisitors[index], scale, stackedCard),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
