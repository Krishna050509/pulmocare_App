import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class editpatient extends StatefulWidget {
  @override
  _editpatientState createState() => _editpatientState();
}

class _editpatientState extends State<editpatient> {
  late Map<String, dynamic> patientDetails;
  String? imageUrl;

  // Form field controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _genderController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _alcoholController = TextEditingController();
  final _smokerController = TextEditingController();
  final _tobaccoController = TextEditingController();

  File? _selectedImage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    patientDetails = arguments['patientDetails'];

    // Initialize controllers with patient data
    _nameController.text = patientDetails['username'];
    _ageController.text = patientDetails['age'].toString();
    _genderController.text = patientDetails['gender'];
    _phoneController.text = patientDetails['phonenumber'];
    _emailController.text = patientDetails['emailid'];
    _addressController.text = patientDetails['Address'];
    _alcoholController.text = patientDetails['alcoholic'];
    _smokerController.text = patientDetails['smoker'];
    _tobaccoController.text = patientDetails['tobacco'];
    imageUrl = patientDetails['image_url'];
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _updatePatientDetails() async {
    const apiUrl = 'http://14.139.187.229:8081/pulmo_care/updatepatientdetails.php';
    var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

    // Add form data
    request.fields['PatientId'] = patientDetails['PatientId'];
    request.fields['username'] = _nameController.text;
    request.fields['age'] = _ageController.text;
    request.fields['gender'] = _genderController.text;
    request.fields['phonenumber'] = _phoneController.text;
    request.fields['emailid'] = _emailController.text;
    request.fields['Address'] = _addressController.text;
    request.fields['alcoholic'] = _alcoholController.text;
    request.fields['smoker'] = _smokerController.text;
    request.fields['tobacco'] = _tobaccoController.text;
    request.fields['password'] = 'your_password';  // Set password, if applicable

    // Add image file if selected
    if (_selectedImage != null) {
      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));
    }

    // Send request to the server
    final response = await request.send();

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      final jsonResponse = jsonDecode(responseBody);
      if (jsonResponse['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Patient details updated successfully')),
        );
        // Optionally, update the imageUrl if it's part of the response
        imageUrl = jsonResponse['image_url'];
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${jsonResponse['message']}')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update patient details')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Patient Details'),
        backgroundColor: Colors.grey.shade500,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            if (imageUrl != null && _selectedImage == null)
              Image.network(imageUrl!),
            if (_selectedImage != null) Image.file(_selectedImage!),
            TextButton.icon(
              onPressed: _pickImage,
              icon: Icon(Icons.image),
              label: const Text('Change Image'),
            ),
            buildTextField(_nameController, 'Name'),
            buildTextField(_ageController, 'Age'),
            buildTextField(_genderController, 'Gender'),
            buildTextField(_phoneController, 'Phone'),
            buildTextField(_emailController, 'Email'),
            buildTextField(_addressController, 'Address'),
            buildTextField(_alcoholController, 'Alcoholic'),
            buildTextField(_smokerController, 'Smoker'),
            buildTextField(_tobaccoController, 'Tobacco'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updatePatientDetails,
              child: const Text('Save Changes'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
