import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'app_drawer.dart';
import 'widgets/profile_popup.dart';
import 'services.dart';

class VehiclePage extends StatefulWidget {
  const VehiclePage({super.key});

  @override
  State<VehiclePage> createState() => _VehiclePageState();
}

class _VehiclePageState extends State<VehiclePage> {
  final Services _services = Services();

  File? _vehiclePhoto;
  File? _insurancePhoto;
  File? _rcBookPhoto;
  File? _drivingLicencePhoto;

  final TextEditingController _vehicleNumberCtrl = TextEditingController();
  final TextEditingController _driverNameCtrl = TextEditingController();
  final TextEditingController _driverPhoneCtrl = TextEditingController();
  final TextEditingController _dlNumberCtrl = TextEditingController(); // Driving Licence Number

  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  // Theme colors
  final Color cardColor = const Color(0xFFE1E1E1);
  final Color textColor = Colors.black87;
  final Color buttonColor = const Color(0xFFF28C28);
  final Color appBarColor = const Color(0xFF1C1C2A);

  Future<File?> _pickImage() async {
    final pickedFile = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );
    if (pickedFile == null) return null;
    return File(pickedFile.path);
  }

  Future<void> _pickVehiclePhoto() async {
    final file = await _pickImage();
    if (file != null) setState(() => _vehiclePhoto = file);
  }

  Future<void> _pickInsurancePhoto() async {
    final file = await _pickImage();
    if (file != null) setState(() => _insurancePhoto = file);
  }

  Future<void> _pickRCBookPhoto() async {
    final file = await _pickImage();
    if (file != null) setState(() => _rcBookPhoto = file);
  }

  Future<void> _pickDrivingLicencePhoto() async {
    final file = await _pickImage();
    if (file != null) setState(() => _drivingLicencePhoto = file);
  }

  Future<void> _submitForm() async {
    if (_vehiclePhoto == null ||
        _vehicleNumberCtrl.text.isEmpty ||
        _driverNameCtrl.text.isEmpty ||
        _driverPhoneCtrl.text.isEmpty ||
        _dlNumberCtrl.text.isEmpty) {
      _showAlert('Please fill all required fields and upload necessary photos.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final formData = {
        'vehicle_number': _vehicleNumberCtrl.text,
        'driver_name': _driverNameCtrl.text,
        'driver_phone': _driverPhoneCtrl.text,
        'driving_licence_number': _dlNumberCtrl.text,
        'vehicle_photo': _vehiclePhoto,
        'insurance_photo': _insurancePhoto,
        'rc_book_photo': _rcBookPhoto,
        'driving_licence_photo': _drivingLicencePhoto,
      };

      final response = await _services.addVehicle(formData);

      if (response['success'] == true) {
        _showAlert('Vehicle added successfully!');
        setState(() {
          _vehiclePhoto = null;
          _insurancePhoto = null;
          _rcBookPhoto = null;
          _drivingLicencePhoto = null;
          _vehicleNumberCtrl.clear();
          _driverNameCtrl.clear();
          _driverPhoneCtrl.clear();
          _dlNumberCtrl.clear();
        });
      } else {
        _showAlert('Error: ${response['message']}');
      }
    } catch (e) {
      debugPrint('Error submitting form: $e');
      _showAlert('Server error. Please try again.');
    } finally {
      setState(() => _isLoading = false);
    }
  }



  void _showAlert(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Info'),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backgroundGradient = const LinearGradient(
      colors: [Color(0xFF1C1C2A), Color(0xFF4A4A6A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text(
          'Vehicle',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: appBarColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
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
        decoration: BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              // Replace only the part inside the Card widget in your build method:
              child: Card(
                color: cardColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Card heading
                      Text(
                        'Outward Form',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      _buildImagePicker('Vehicle Photo', _vehiclePhoto, _pickVehiclePhoto),
                      const SizedBox(height: 16),
                      _buildTextField('Vehicle Number', _vehicleNumberCtrl),
                      const SizedBox(height: 16),
                      _buildImagePicker('Insurance Photo', _insurancePhoto, _pickInsurancePhoto),
                      const SizedBox(height: 16),
                      _buildImagePicker('RC Book Photo', _rcBookPhoto, _pickRCBookPhoto),
                      const SizedBox(height: 16),
                      _buildImagePicker('Driving Licence Photo', _drivingLicencePhoto, _pickDrivingLicencePhoto),
                      const SizedBox(height: 16),
                      _buildTextField('Driver Name', _driverNameCtrl),
                      const SizedBox(height: 16),
                      _buildTextField('Driving Licence Number', _dlNumberCtrl),
                      const SizedBox(height: 16),
                      _buildTextField('Driver Phone Number', _driverPhoneCtrl, keyboard: TextInputType.phone),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _submitForm,
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: const Text('Submit', style: TextStyle(color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(String label, File? image, VoidCallback onPick) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (image != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              image,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.camera_alt, color: Colors.white),
          label: Text(image == null ? 'Upload $label' : 'Change $label',
              style: const TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            minimumSize: const Size(double.infinity, 40),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textColor.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: buttonColor),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
