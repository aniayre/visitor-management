import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'services.dart';
import 'widgets/profile_popup.dart';
import 'app_drawer.dart';
import 'visitordetail.dart';

class VisitorFormPage extends StatefulWidget {
  const VisitorFormPage({super.key});

  @override
  State<VisitorFormPage> createState() => _VisitorFormPageState();
}

class _VisitorFormPageState extends State<VisitorFormPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final Services _visitorService = Services();

  // Controllers
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _otherPurposeCtrl = TextEditingController();
  final TextEditingController _vehicleNumberCtrl = TextEditingController();
  final TextEditingController _driverNameCtrl = TextEditingController();

  // Guests
  int guestCount = 0;
  List<TextEditingController> guestControllers = [];

  // Form fields
  String? gender;
  int? selectedEmpId;
  dynamic selectedPurpose;
  String? vehicleOption;

  // Dropdown data
  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> purposes = [];

  // Photos
  File? visitorPhoto;
  File? idPhoto;
  File? vehiclePhoto;

  bool isLoading = false;
  bool showOtherPurpose = false;

  // Theme
  final Color cardColor = const Color(0xFFE1E1E1);
  final Color textColor = Colors.black87;
  final Color buttonColor = const Color(0xFFF28C28);

  late final AnimationController _animationController;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadDropdowns();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.0,
      upperBound: 8.0,
    );
    _animation =
        CurvedAnimation(parent: _animationController, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _otherPurposeCtrl.dispose();
    _vehicleNumberCtrl.dispose();
    _driverNameCtrl.dispose();
    // ignore: avoid_function_literals_in_foreach_calls
    guestControllers.forEach((c) => c.dispose());
    super.dispose();
  }

  Future<void> _loadDropdowns() async {
    try {
      final emp = await _visitorService.getEmployees();
      final purp = await _visitorService.getPurposes();
      setState(() {
        employees = emp;
        purposes = purp;
      });
    } catch (e) {
      debugPrint('Dropdown load error: $e');
    }
  }

  Future<void> _pickVisitorPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.camera, imageQuality: 80);
    if (picked != null) setState(() => visitorPhoto = File(picked.path));
  }

  Future<void> _pickPhoto(void Function(File file) onSelected) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) onSelected(File(picked.path));
  }

  Future<void> _captureIdPhoto() async {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => IdCaptureDialog(
        visitorService: _visitorService,
        buttonColor: buttonColor,
        cardColor: cardColor,
        textColor: textColor,
        onCaptured: (file, name, idType, idNumber) {
          setState(() {
            idPhoto = file;
            _nameCtrl.text = name ?? _nameCtrl.text;
            _otherPurposeCtrl.text = idNumber ?? _otherPurposeCtrl.text;
          });
        },
      ),
    );
  }

  void _incrementGuest() {
    if (guestCount < 5) {
      setState(() {
        guestCount++;
        guestControllers.add(TextEditingController());
        _animationController.forward().then((_) => _animationController.reverse());
      });
    }
  }

  void _decrementGuest() {
    if (guestCount > 0) {
      setState(() {
        guestCount--;
        guestControllers.removeLast();
        _animationController.forward().then((_) => _animationController.reverse());
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (visitorPhoto == null) {
      _showSnack("Visitor photo is required");
      return;
    }

    setState(() => isLoading = true);
    try {
      String qrToken = DateTime.now().millisecondsSinceEpoch.toString();

      final visitor = await _visitorService.submitVisitor(
        name: _nameCtrl.text,
        gender: gender ?? '',
        phone: _phoneCtrl.text,
        email: _emailCtrl.text,
        empId: selectedEmpId!,
        purposeId: selectedPurpose == 'Others'
            ? int.parse(_otherPurposeCtrl.text)
            : int.parse(selectedPurpose.toString()),
        visitorPhoto: visitorPhoto!,
        idPhoto: idPhoto,
        guests: guestControllers.map((c) => c.text).toList(),
        qrToken: qrToken,
        vehicleNumber: _vehicleNumberCtrl.text,
        driverName: _driverNameCtrl.text,
        vehiclePhoto: vehiclePhoto,
      );

      if (visitor != true) {
        _showSnack("Visitor saved successfully", color: Colors.green);
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VisitorDetailModal(
              visitor: null,
              services: _visitorService,
              qrToken: qrToken,
            ),
          ),
        );
        _resetForm();
      } else {
        _showSnack("Visitor saved successfully", color: Colors.green);
      }
    } catch (e) {
      debugPrint('Submit error: $e');
      _showSnack("Error submitting form");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      visitorPhoto = null;
      idPhoto = null;
      vehiclePhoto = null;
      guestCount = 0;
      guestControllers.clear();
      gender = null;
      selectedEmpId = null;
      selectedPurpose = null;
      vehicleOption = null;
      showOtherPurpose = false;
      _vehicleNumberCtrl.clear();
      _driverNameCtrl.clear();
    });
  }

  void _showSnack(String message, {Color color = Colors.red}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, duration: const Duration(seconds: 2)),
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
        title: const Text('Visitor Form', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF1C1C2A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_sharp, color: Colors.white),
            onPressed: () => ProfilePopup.show(context, Services()),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: backgroundGradient),
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildPhotoCard(visitorPhoto, "Capture Visitor Photo", _pickVisitorPhoto),
                    const SizedBox(height: 12),
                    _buildPhotoCard(idPhoto, "Capture Government ID", _captureIdPhoto),
                    const SizedBox(height: 12),
                    _buildTextField(_nameCtrl, "Visitor Name"),
                    const SizedBox(height: 12),
                    _buildDropdownField<String>(
                      value: gender,
                      label: "Gender",
                      items: ['Male', 'Female', 'Other'],
                      onChanged: (val) => setState(() => gender = val),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(_phoneCtrl, "Phone", keyboardType: TextInputType.phone, maxLength: 10),
                    const SizedBox(height: 12),
                    _buildTextField(_emailCtrl, "Email", keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 12),
                    _buildDropdownField<int>(
                      value: selectedEmpId,
                      label: "Person to Meet",
                      items: employees.map((e) => e['id'] as int).toList(),
                      itemLabel: (id) => employees.firstWhere((e) => e['id'] == id)['name'],
                      onChanged: (val) => setState(() => selectedEmpId = val),
                    ),
                    const SizedBox(height: 12),
                    _buildDropdownField<dynamic>(
                      value: selectedPurpose,
                      label: "Purpose of Visit",
                      items: [...purposes.map((p) => p['id']), 'Others'],
                      itemLabel: (val) {
                        if (val == 'Others') return 'Others';
                        return purposes.firstWhere((p) => p['id'] == val)['name'];
                      },
                      onChanged: (val) {
                        setState(() {
                          selectedPurpose = val;
                          showOtherPurpose = val == 'Others';
                        });
                      },
                    ),
                    if (showOtherPurpose)
                      _buildTextField(_otherPurposeCtrl, "Enter Other Purpose"),
                    const SizedBox(height: 16),
                    _buildGuestCounter(),
                    const SizedBox(height: 16),
                    _buildVehicleSelector(),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                      onPressed: _submitForm,
                      child: Text(isLoading ? "Saving..." : "Submit"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text, int? maxLength}) =>
      TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, filled: true, fillColor: cardColor),
        style: TextStyle(color: textColor),
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: (v) => (v == null || v.isEmpty) ? "$label required" : null,
      );

  Widget _buildDropdownField<T>({
    required T? value,
    required String label,
    required List<T> items,
    required void Function(T?) onChanged,
    String Function(T)? itemLabel,
  }) =>
      DropdownButtonFormField<T>(
        // ignore: deprecated_member_use
        value: value,
        decoration: InputDecoration(labelText: label, filled: true, fillColor: cardColor),
        style: TextStyle(color: textColor),
        items: items.map((i) => DropdownMenuItem(
          value: i,
          child: Text(itemLabel != null ? itemLabel(i) : i.toString()),
        )).toList(),
        onChanged: onChanged,
        validator: (v) => v == null ? "Select $label" : null,
      );

  Widget _buildPhotoCard(File? photo, String buttonText, void Function() onPressed) =>
      Card(
        color: cardColor,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              if (photo != null)
                Image.file(photo, height: 150, fit: BoxFit.cover),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.camera_alt, color: Colors.white),
                label: Text(buttonText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  minimumSize: const Size(double.infinity, 40),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildGuestCounter() => Column(
    children: [
      const Text("Number of Guests", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,)),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
              onPressed: _decrementGuest,
              icon: const Icon(Icons.remove_circle, color: Colors.white)),
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Container(
                padding: EdgeInsets.symmetric(horizontal: _animation.value),
                child: Text('$guestCount', style: const TextStyle(fontSize: 18, color: Colors.white)),
              );
            },
          ),
          IconButton(
              onPressed: _incrementGuest,
              icon: const Icon(Icons.add_circle, color: Colors.white)),
        ],
      ),
      ...List.generate(
        guestCount,
            (i) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: _buildTextField(guestControllers[i], "Guest ${i + 1} Name"),
        ),
      ),
    ],
  );

  Widget _buildVehicleSelector() => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      const Text("Vehicle Option:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,)),
      const SizedBox(height: 8),
      Wrap(
        spacing: 12,
        alignment: WrapAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('Without Vehicle'),
            selected: vehicleOption == 'Without Vehicle',
            onSelected: (_) => setState(() => vehicleOption = 'Without Vehicle'),
          ),
          ChoiceChip(
            label: const Text('With Vehicle'),
            selected: vehicleOption == 'With Vehicle',
            onSelected: (_) => setState(() => vehicleOption = 'With Vehicle'),
          ),
        ],
      ),
      if (vehicleOption == 'With Vehicle') ...[
        const SizedBox(height: 12),
        _buildPhotoCard(vehiclePhoto, "Capture Vehicle Photo (Optional)",
                () => _pickPhoto((f) => setState(() => vehiclePhoto = f))),
        const SizedBox(height: 12),
        _buildTextField(_vehicleNumberCtrl, "Vehicle Number"),
        const SizedBox(height: 12),
        _buildTextField(_driverNameCtrl, "Driver Name"),
      ],
    ],
  );
}

// ---------------- Modal Camera Dialog ----------------
class IdCaptureDialog extends StatefulWidget {
  final Services visitorService;
  final void Function(File file, String? name, String? idType, String? idNumber) onCaptured;
  final Color cardColor;
  final Color textColor;
  final Color buttonColor;

  const IdCaptureDialog({
    super.key,
    required this.visitorService,
    required this.onCaptured,
    required this.cardColor,
    required this.textColor,
    required this.buttonColor,
  });

  @override
  State<IdCaptureDialog> createState() => _IdCaptureDialogState();
}

class _IdCaptureDialogState extends State<IdCaptureDialog> {
  CameraController? _controller;
  bool _isInitialized = false;
  XFile? _capturedFile;
  File? _selectedFile;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _idTypeCtrl = TextEditingController();
  final TextEditingController _idNumberCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    _controller = CameraController(cameras.first, ResolutionPreset.medium);
    await _controller!.initialize();
    if (!mounted) return;
    setState(() => _isInitialized = true);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _nameCtrl.dispose();
    _idTypeCtrl.dispose();
    _idNumberCtrl.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    if (_controller == null) return;
    final file = await _controller!.takePicture();
    setState(() {
      _capturedFile = file;
      _selectedFile = File(file.path);
    });
    _extractIdDetails(_selectedFile!);
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _selectedFile = File(picked.path);
      _capturedFile = null;
    });
    _extractIdDetails(_selectedFile!);
  }

  Future<void> _extractIdDetails(File file) async {
    try {
      final result = await widget.visitorService.extractIdDetails(file);
      if ( result['success'] == true && result['data'] != null) {
        final data = result['data'];
        setState(() {
          _nameCtrl.text = data['name'] ?? '';
          _idTypeCtrl.text = data['idType'] ?? '';
          _idNumberCtrl.text = data['idNumber'] ?? '';
        });
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('OCR error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to extract ID details')),
      );
    }
  }

  void _usePhoto() {
    if (_selectedFile == null) return;
    widget.onCaptured(
      _selectedFile!,
      _nameCtrl.text,
      _idTypeCtrl.text,
      _idNumberCtrl.text,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Government ID', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: widget.textColor)),
            const SizedBox(height: 8),
            if (_selectedFile != null)
              Image.file(_selectedFile!, height: 150, fit: BoxFit.cover)
            else if (_capturedFile != null)
              Image.file(File(_capturedFile!.path), height: 150, fit: BoxFit.cover)
            else if (_controller != null && _isInitialized)
                AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: CameraPreview(_controller!),
                )
              else
                const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (_capturedFile == null && _selectedFile == null)
                  ElevatedButton.icon(
                    onPressed: _takePhoto,
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    label: const Text('Capture'),
                    style: ElevatedButton.styleFrom(backgroundColor: widget.buttonColor),
                  ),
                ElevatedButton.icon(
                  onPressed: _pickFromGallery,
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text('Upload'),
                  style: ElevatedButton.styleFrom(backgroundColor: widget.buttonColor),
                ),
                if (_capturedFile != null || _selectedFile != null)
                  ElevatedButton.icon(
                    onPressed: () => setState(() {
                      _capturedFile = null;
                      _selectedFile = null;
                      _nameCtrl.clear();
                      _idTypeCtrl.clear();
                      _idNumberCtrl.clear();
                    }),
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    label: const Text('Retake'),
                    style: ElevatedButton.styleFrom(backgroundColor: widget.buttonColor),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: 'Full Name', filled: true, fillColor: widget.cardColor),
              style: TextStyle(color: widget.textColor),
            ),
            TextFormField(
              controller: _idTypeCtrl,
              decoration: InputDecoration(labelText: 'Government ID Type', filled: true, fillColor: widget.cardColor),
              style: TextStyle(color: widget.textColor),
            ),
            TextFormField(
              controller: _idNumberCtrl,
              decoration: InputDecoration(labelText: 'Government ID Number', filled: true, fillColor: widget.cardColor),
              style: TextStyle(color: widget.textColor),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _usePhoto,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('Submit'),
              style: ElevatedButton.styleFrom(backgroundColor: widget.buttonColor),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }
}
