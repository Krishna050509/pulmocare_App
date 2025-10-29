import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

class DoctorSignUp extends StatefulWidget {
  @override
  _DoctorSignUpState createState() => _DoctorSignUpState();
}

class _DoctorSignUpState extends State<DoctorSignUp> {
  final TextEditingController doctorIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController doctorNameController = TextEditingController();
  final TextEditingController specializationController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController gmailController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

  File? _selectedImage;

  // IMPORTANT: Use 10.0.2.2 if you're using Android emulator
  final String apiUrl = 'http://14.139.187.229:8081/pulmo_care/doctorssign.php';

  Future<void> pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> handleSignUp() async {
    if (_selectedImage == null ||
        doctorIdController.text.isEmpty ||
        passwordController.text.isEmpty ||
        doctorNameController.text.isEmpty ||
        specializationController.text.isEmpty ||
        experienceController.text.isEmpty ||
        ageController.text.isEmpty ||
        mobileController.text.isEmpty ||
        gmailController.text.isEmpty ||
        genderController.text.isEmpty) {
      Fluttertoast.showToast(msg: "All fields are required including image.");
      return;
    }

    try {
      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      request.fields['doctorId'] = doctorIdController.text;
      request.fields['password'] = passwordController.text;
      request.fields['doctorname'] = doctorNameController.text;
      request.fields['specialization'] = specializationController.text;
      request.fields['experience'] = experienceController.text;
      request.fields['age'] = ageController.text;
      request.fields['mobile'] = mobileController.text;
      request.fields['gmail'] = gmailController.text;
      request.fields['gender'] = genderController.text;

      request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));

      var response = await request.send();
      final responseData = await response.stream.bytesToString();

      print("Raw response: $responseData");

      final data = json.decode(responseData);

      if (data['status'] == 'success') {
        Fluttertoast.showToast(msg: data['message'] ?? "Registered successfully!");
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(msg: data['message'] ?? "Sign-up failed.");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error during sign-up: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Sign Up'),
        backgroundColor: Colors.red,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            buildTextField("Doctor ID", doctorIdController),
            buildTextField("Password", passwordController, obscure: true),
            buildTextField("Name", doctorNameController),
            buildTextField("Specialization", specializationController),
            buildTextField("Experience (in years)", experienceController, inputType: TextInputType.number),
            buildTextField("Age", ageController, inputType: TextInputType.number),
            buildTextField("Mobile", mobileController, inputType: TextInputType.phone),
            buildTextField("Gmail", gmailController, inputType: TextInputType.emailAddress),
            buildTextField("Gender", genderController),
            SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: pickImage,
              icon: Icon(Icons.image),
              label: Text('Pick Profile Image'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
            if (_selectedImage != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.file(_selectedImage!, height: 150),
              ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: handleSignUp,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text("Sign Up", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {bool obscure = false, TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }
}
