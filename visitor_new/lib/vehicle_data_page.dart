import 'package:flutter/material.dart';
import 'app_drawer.dart';
import 'widgets/profile_popup.dart';
import 'services.dart';

class VehicleDataPage extends StatefulWidget {
  const VehicleDataPage({super.key});

  @override
  State<VehicleDataPage> createState() => _VehicleDataPageState();
}

class _VehicleDataPageState extends State<VehicleDataPage> {
  final Services services = Services();
  List vehicles = [];
  String searchQuery = "";

  // Theme colors
  final Color backgroundStart = const Color(0xFF1C1C2A);
  final Color backgroundEnd = const Color(0xFF4A4A6A);
  final Color appBarColor = const Color(0xFF1C1C2A);
  final Color cardColor = Colors.white;
  final Color highlightColor = const Color(0xFF0077b5);
  final Color buttonColor = const Color(0xFFF28C28);

  @override
  void initState() {
    super.initState();
    fetchVehicles();
  }

  Future<void> fetchVehicles() async {
    final vehicleList = await services.getVehicles();
    setState(() => vehicles = vehicleList);
  }

  Future<void> markExit(dynamic vehicle) async {
    final success = await services.markVehicleExit(vehicle['id']);
    if (success) {
      setState(() {
        vehicle["outTime"] = DateTime.now().toIso8601String();
        vehicle["status"] = "out";
      });
    }
  }

  List get filteredVehicles {
    return vehicles.where((v) {
      final query = searchQuery.toLowerCase();
      final vehicleNo = v["vehicleNumber"].toString().toLowerCase();
      final driverName = v["driverName"].toString().toLowerCase();
      return vehicleNo.contains(query) || driverName.contains(query);
    }).toList();
  }

  String formatTime(String? datetime) {
    if (datetime == null) return "-";
    final dt = DateTime.parse(datetime);
    return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  String formatDate(String? datetime) {
    if (datetime == null) return "-";
    final dt = DateTime.parse(datetime);
    return "${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}";
  }

  Widget _vehicleCard(dynamic vehicle, double screenWidth) {
    final isIn = vehicle["status"] == "in";
    double paddingV = screenWidth < 600 ? 8 : 12;
    double paddingH = 12;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: cardColor,
      elevation: 4,
      margin: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: paddingV, horizontal: paddingH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle number highlighted
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
              decoration: BoxDecoration(
                  color: highlightColor, borderRadius: BorderRadius.circular(8)),
              child: Text(
                vehicle["vehicleNumber"],
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 8),

            // Driver info
            Text("Driver: ${vehicle["driverName"]}",
                style: const TextStyle(fontWeight: FontWeight.w500)),
            Text("DL No.: ${vehicle["dlNumber"]}",
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 6),

            // In & Out date/time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "In: ${formatTime(vehicle["inTime"])} ${formatDate(vehicle["inTime"])}",
                  style: const TextStyle(color: Colors.black87),
                ),
                Text(
                  "Out: ${vehicle["outTime"] != null ? formatTime(vehicle["outTime"]) + " " + formatDate(vehicle["outTime"]) : '-'}",
                  style: const TextStyle(color: Colors.black87),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Status
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: isIn ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(6)),
              child: Text(
                vehicle["status"].toUpperCase(),
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 6),

            // Exit button
            if (isIn)
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => markExit(vehicle),
                  style: ElevatedButton.styleFrom(backgroundColor: buttonColor),
                  child: const Text("Exit"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: const Text("Vehicle Data",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => ProfilePopup.show(context, services),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [backgroundStart, backgroundEnd],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Column(
          children: [
            // Live Search
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search by Vehicle No. or Driver Name",
                  hintStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.white24,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (val) => setState(() => searchQuery = val),
              ),
            ),

            // Vehicle List
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: filteredVehicles.length,
                  itemBuilder: (context, index) =>
                      _vehicleCard(filteredVehicles[index], width),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
