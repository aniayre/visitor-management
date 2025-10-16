import 'package:flutter/material.dart';
import 'app_drawer.dart';
import 'services.dart';
import 'widgets/profile_popup.dart';
import 'qr_scanner_helmet.dart'; // Your QR scanner page

class AssignHelmetPage extends StatefulWidget {
  const AssignHelmetPage({super.key});

  @override
  State<AssignHelmetPage> createState() => _AssignHelmetPageState();
}

class _AssignHelmetPageState extends State<AssignHelmetPage> {
  final Services _services = Services();
  final TextEditingController _searchController = TextEditingController();
  bool isLoading = true;
  List<Map<String, dynamic>> allVisitors = [];
  List<Map<String, dynamic>> filteredVisitors = [];

  @override
  void initState() {
    super.initState();
    _loadCurrentVisitors();
  }

  /// Load current visitors from backend (status = "in")
  Future<void> _loadCurrentVisitors() async {
    setState(() => isLoading = true);
    try {
      final visitors = await _services.getCurrentVisitors();
      setState(() {
        allVisitors = visitors
            .cast<Map<String, dynamic>>()
            .where((v) => v['status'] == 'in')
            .toList();
        filteredVisitors = List.from(allVisitors);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load visitors: $e")),
      );
    }
  }

  /// Filter visitors
  void _filterVisitors(String query) {
    setState(() {
      filteredVisitors = allVisitors.where((v) {
        return v["name"].toLowerCase().contains(query.toLowerCase()) ||
            v["phone"].contains(query) ||
            v["person_to_meet"].toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  /// Assign helmet bottom sheet
  Future<void> _assignHelmetBottomSheet(Map<String, dynamic> visitor) async {
    final TextEditingController helmetController = TextEditingController();
    bool isSubmitting = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Assign Helmet to ${visitor['name']}",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                // Input + QR scan
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: helmetController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: "Helmet ID",
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.qr_code_scanner, size: 30),
                      onPressed: () async {
                        final scannedValue = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QrScannerPage(onScanned: (value) {}),
                          ),
                        );
                        if (scannedValue != null) {
                          String cleanedValue = scannedValue.replaceAll(RegExp(r'[\s\u200B]'), '');
                          setDialogState(() => helmetController.text = cleanedValue);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                    String helmetId = helmetController.text.trim();
                    if (helmetId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Please scan or enter a helmet ID")));
                      return;
                    }

                    setDialogState(() => isSubmitting = true);

                    final success = await _services.assignHelmet(
                      visitor['transactionId'],
                      helmetId,
                    );

                    if (success) {
                      await _loadCurrentVisitors();
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Helmet assigned successfully!")));
                      Navigator.pop(ctx);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Failed to assign helmet (duplicate?)")));
                    }

                    setDialogState(() => isSubmitting = false);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5A8DEE),
                    minimumSize: const Size.fromHeight(50),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("Assign Helmet", style: TextStyle(color: Colors.white)),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Collect helmet
  Future<void> _collectHelmet(Map<String, dynamic> visitor) async {
    final success = await _services.collectHelmet(visitor['transactionId']);
    if (success) {
      await _loadCurrentVisitors();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Helmet collected!")));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Failed to collect helmet!")));
    }
  }

  /// Visitor list bottom sheet
  void _showVisitorListBottomSheet() async {
    await _loadCurrentVisitors();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          List<Map<String, dynamic>> dialogVisitors = List.from(filteredVisitors);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Search visitor...",
                    hintStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.black26,
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (query) {
                    setDialogState(() {
                      dialogVisitors = allVisitors.where((v) {
                        return v["name"].toLowerCase().contains(query.toLowerCase()) ||
                            v["phone"].contains(query) ||
                            v["person_to_meet"].toLowerCase().contains(query.toLowerCase());
                      }).toList();
                    });
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: dialogVisitors.isEmpty
                      ? const Center(
                      child: Text("No visitors found", style: TextStyle(color: Colors.white70)))
                      : ListView.separated(
                    itemCount: dialogVisitors.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      var visitor = dialogVisitors[index];
                      bool hasHelmet = visitor["helmetId"] != null;
                      bool isSubmitting = false;

                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(visitor['name'] ?? "Unknown"),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Phone: ${visitor['phone'] ?? '-'}"),
                              Text("Person to Meet: ${visitor['person_to_meet'] ?? '-'}"),
                              if (visitor['assigned_at'] != null)
                                Text("Assigned at: ${visitor['assigned_at']}"),
                              if (visitor['collected_at'] != null)
                                Text("Collected at: ${visitor['collected_at']}"),
                              const SizedBox(height: 4),
                              Chip(
                                label: Text(hasHelmet
                                    ? "Assigned: ${visitor['helmetId']}"
                                    : "Not Assigned"),
                                backgroundColor:
                                hasHelmet ? Colors.green[100] : Colors.grey[300],
                              ),
                            ],
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hasHelmet
                                  ? const Color(0xFF28A745)
                                  : const Color(0xFF5A8DEE),
                            ),
                            onPressed: () async {
                              setDialogState(() => isSubmitting = true);

                              if (!hasHelmet) {
                                await _assignHelmetBottomSheet(visitor);
                              } else {
                                await _collectHelmet(visitor);
                              }

                              setDialogState(() => isSubmitting = false);
                            },
                            child: isSubmitting
                                // ignore: dead_code
                                ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                                : Text(
                              hasHelmet ? "Collect" : "Assign",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Main assign options
  void _showAssignOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A8DEE),
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () {
                Navigator.pop(context);
                _showVisitorListBottomSheet();
              },
              child: const Text("Assign to Visitor", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1C1C2A),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Assign Helmet',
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
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // Search
            TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search visitor...",
                hintStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: Colors.black26,
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _filterVisitors,
            ),
            const SizedBox(height: 16),

            // Assign button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A8DEE),
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: _showAssignOptions,
              child: const Text("Assign Helmets", style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 16),

            if (isLoading) const LinearProgressIndicator(color: Color(0xFFF28C28)),
            const SizedBox(height: 16),

            // List of assigned helmets
            Expanded(
              child: filteredVisitors.where((v) => v["helmetId"] != null).isEmpty
                  ? const Center(
                  child: Text("No visitors with helmets assigned.",
                      style: TextStyle(color: Colors.white70)))
                  : ListView.separated(
                itemCount: filteredVisitors.where((v) => v["helmetId"] != null).length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  var assignedVisitors =
                  filteredVisitors.where((v) => v["helmetId"] != null).toList();
                  var visitor = assignedVisitors[index];

                  return Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(visitor['name'] ?? "Unknown"),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Phone: ${visitor['phone'] ?? '-'}"),
                          Text("Person to Meet: ${visitor['person_to_meet'] ?? '-'}"),
                          if (visitor['assigned_at'] != null)
                            Text("Assigned at: ${visitor['assigned_at']}"),
                          if (visitor['collected_at'] != null)
                            Text("Collected at: ${visitor['collected_at']}"),
                          const SizedBox(height: 4),
                          Chip(
                            label: Text("Helmet: ${visitor['helmetId']}"),
                            backgroundColor: Colors.blue[100],
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF28A745),
                        ),
                        onPressed: () async {
                          await _collectHelmet(visitor);
                        },
                        child: const Text("Collect", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
