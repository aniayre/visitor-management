import 'package:flutter/material.dart';
import 'services.dart';
import 'app_drawer.dart';
import 'widgets/profile_popup.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final Services _services = Services();
  final TextEditingController _searchController = TextEditingController();

  bool isLoading = true;
  int totalClients = 0;
  int todaysVisitors = 0;
  int clientsIn = 0;
  List<dynamic> currentVisitors = [];
  List<dynamic> filteredVisitors = [];

  @override
  void initState() {
    super.initState();
    _loadFromApis();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredVisitors = currentVisitors.where((v) {
        final name = (v['name'] ?? '').toLowerCase();
        final phone = (v['phone'] ?? '').toLowerCase();
        return name.contains(query) || phone.contains(query);
      }).toList();
    });
  }

  Future<void> _loadFromApis() async {
    setState(() => isLoading = true);
    try {
      final stats = await _services.getStats();
      final visitors = await _services.getCurrentVisitors();
      final inVisitors = visitors.where((v) => v['status'] == 'in').toList();

      setState(() {
        totalClients = stats['totalClients'] ?? 0;
        todaysVisitors = stats['todaysVisitors'] ?? 0;
        clientsIn = inVisitors.length;
        currentVisitors = inVisitors;
        filteredVisitors = inVisitors;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      _showSnack('Failed to load dashboard data', color: Colors.red);
    }
  }

  void _showSnack(String message, {Color color = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    );
  }

  Widget _statCard(String title, int value) {
    return SizedBox(
      width: 200,
      height: 120,
      child: Card(
        color: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: const TextStyle(fontSize: 16, color: Colors.black54)),
              const SizedBox(height: 8),
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _visitorCard(dynamic v, double screenWidth) {
    final status = v['status'] ?? 'in';

    double verticalPadding = screenWidth < 600
        ? 8
        : screenWidth < 1000
        ? 10
        : 12;
    double spacingBetweenTexts = screenWidth < 600
        ? 3
        : screenWidth < 1000
        ? 5
        : 6;
    double buttonVerticalPadding = screenWidth < 600
        ? 6
        : screenWidth < 1000
        ? 8
        : 10;

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: verticalPadding),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v['name'] ?? 'Unknown',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.black87)),
                  SizedBox(height: spacingBetweenTexts),
                  Text("Phone: ${v['phone'] ?? '-'}",
                      style: const TextStyle(color: Colors.black54)),
                  Text("Person to Meet: ${v['person_to_meet'] ?? '-'}",
                      style: const TextStyle(color: Colors.black54)),
                  Text("Purpose: ${v['purpose'] ?? '-'}",
                      style: const TextStyle(color: Colors.black54)),
                ],
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                status == 'in' ? const Color(0xFFF28C28) : Colors.grey,
                padding:
                EdgeInsets.symmetric(horizontal: 20, vertical: buttonVerticalPadding),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: status == 'in'
                  ? () async {
                await _services.markVisitorExit(v['transactionId']);
                _showSnack('Marked exit for ${v['name']}');
                await _loadFromApis();
              }
                  : null,
              child: const Text("Exit", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    double horizontalPadding = width > 1200 ? 48 : width > 800 ? 32 : 16;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Home',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C2A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_sharp, color: Colors.white),
            onPressed: () {
              ProfilePopup.show(context, Services());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: RefreshIndicator(
            onRefresh: _loadFromApis,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isLoading)
                    const LinearProgressIndicator(color: Color(0xFFF28C28)),
                  const SizedBox(height: 10),

                  // Stats cards
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _statCard('Total Visitors', totalClients),
                        _statCard("Today's Visitors", todaysVisitors),
                        _statCard('Visitors In', clientsIn),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Buttons row
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: width > 600 ? 200 : double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF28C28),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.pushNamed(context, '/form'),
                          child: const Text('Add Visitor',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                      SizedBox(
                        width: width > 600 ? 200 : double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0077b5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => Navigator.pushNamed(context, '/client-data'),
                          child: const Text('Visitor List',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Search bar
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search by name or phone...',
                      hintStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Current Visitors',
                    style: TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 12),

                  if (filteredVisitors.isEmpty)
                    const Text('No visitors currently inside.',
                        style: TextStyle(color: Colors.white70)),

                  // Current Visitors ListView
                  ListView.builder(
                    itemCount: filteredVisitors.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, i) =>
                        _visitorCard(filteredVisitors[i], width),
                  ),

                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
