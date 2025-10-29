import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'edit_doctor_screen.dart'; // Import the EditDoctorScreen

class DoctorProfile extends StatefulWidget {
  final String doctorId;

  const DoctorProfile({required this.doctorId});

  @override
  _DoctorProfileState createState() => _DoctorProfileState();
}

class _DoctorProfileState extends State<DoctorProfile> {
  Map<String, dynamic>? doctorDetails;
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchDoctorDetails();
  }

  Future<void> fetchDoctorDetails() async {
    final apiUrl = 'http://14.139.187.229:8081/pulmo_care/displaydoctorprofile.php?doctorId=${widget.doctorId}';

    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['error'] != null) {
          setState(() {
            error = data['error'];
            isLoading = false;
          });
        } else {
          setState(() {
            doctorDetails = data;
            isLoading = false;
          });
        }
      } else {
        setState(() {
          error = 'Failed to fetch data. Status code: ${response.statusCode}';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'An error occurred: $e';
        isLoading = false;
      });
    }
  }

  Widget buildInfoCard(String label, String value) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "$label: ",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey.shade500),
            ),
            Expanded(
              child: Text(
                value,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Doctor Profile'),
          backgroundColor: Colors.grey.shade500,
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Doctor Profile'),
          backgroundColor: Colors.grey.shade500,
        ),
        body: Center(
          child: Text(
            error!,
            style: TextStyle(color: Colors.red, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Profile'),
        backgroundColor: Colors.grey.shade500,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundImage: doctorDetails!['image'] != null
                    ? NetworkImage(doctorDetails!['image'])
                    : null,
                backgroundColor: Colors.grey.shade300,
                child: doctorDetails!['image'] == null
                    ? Icon(Icons.person, size: 60, color: Colors.grey.shade700)
                    : null,
              ),
            ),
            const SizedBox(height: 20),
            buildInfoCard("Doctor ID", doctorDetails!['doctorId'].toString()),
            buildInfoCard("Name", doctorDetails!['doctorname'] ?? 'N/A'),
            buildInfoCard("Specialization", doctorDetails!['specialization'] ?? 'N/A'),
            buildInfoCard("Experience", doctorDetails!['experience'].toString()),
            buildInfoCard("Age", doctorDetails!['age'].toString()),
            buildInfoCard("Mobile", doctorDetails!['mobile'].toString()),
            buildInfoCard("Email", doctorDetails!['gmail'] ?? 'N/A'),
            buildInfoCard("Gender", doctorDetails!['gender'] ?? 'N/A'),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditDoctorDetails(
                          doctorDetails: doctorDetails!,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade500,
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  ),
                  icon: Icon(Icons.edit, color: Colors.white),
                  label: Text('Edit', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
                const SizedBox(width: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade500,
                    padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                  ),
                  icon: Icon(Icons.arrow_back, color: Colors.white),
                  label: Text('Back', style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
