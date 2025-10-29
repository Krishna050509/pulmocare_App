import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

class Details extends StatefulWidget {
  final String doctorId;
  final String patientId;
  final String profileImage;

  const Details({
    Key? key,
    required this.doctorId,
    required this.patientId,
    required this.profileImage,
  }) : super(key: key);

  @override
  _DetailsState createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  late Future<Map<String, dynamic>> _patientDetailsFuture;
  String selectedWalkTest = 'walk1';
  bool walk1Saved = false;
  bool walk2Saved = false;
  bool walk3Saved = false;

  TextEditingController walk1Controller = TextEditingController();
  TextEditingController walk2Controller = TextEditingController();
  TextEditingController walk3Controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _patientDetailsFuture = fetchPatientDetails();
  }

  Future<Map<String, dynamic>> fetchPatientDetails() async {
    try {
      final response = await http.get(Uri.parse(
          'http://14.139.187.229:8081/pulmo_care/GetPatientDetails.php?patientId=${widget.patientId}'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'error') {
          Fluttertoast.showToast(msg: data['message']);
          return {};
        } else {
          setState(() {
            walk1Saved = data['walk1'] != null && data['walk1'].isNotEmpty;
            walk2Saved = data['walk2'] != null && data['walk2'].isNotEmpty;
            walk3Saved = data['walk3'] != null && data['walk3'].isNotEmpty;
            walk1Controller.text = data['walk1'] ?? '';
            walk2Controller.text = data['walk2'] ?? '';
            walk3Controller.text = data['walk3'] ?? '';
          });
          return data;
        }
      } else {
        throw Exception('Failed to load patient details');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'An error occurred while fetching details.');
      return {};
    }
  }

  Future<void> handleSave() async {
    final body = {
      'patientId': widget.patientId,
    };

    if (selectedWalkTest == 'walk1' && !walk1Saved) {
      body['walk1'] = walk1Controller.text;
    } else if (selectedWalkTest == 'walk2' && walk1Saved && !walk2Saved) {
      body['walk2'] = walk2Controller.text;
    } else if (selectedWalkTest == 'walk3' && walk1Saved && walk2Saved && !walk3Saved) {
      body['walk3'] = walk3Controller.text;
    } else {
      Fluttertoast.showToast(msg: 'Please save previous fields first.');
      return;
    }

    final response = await http.post(
      Uri.parse('http://14.139.187.229:8081/pulmo_care/SavePatientDetails.php'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    final data = json.decode(response.body);

    if (data['status'] == 'success') {
      setState(() {
        if (selectedWalkTest == 'walk1') walk1Saved = true;
        if (selectedWalkTest == 'walk2') walk2Saved = true;
        if (selectedWalkTest == 'walk3') walk3Saved = true;
      });
      Fluttertoast.showToast(msg: '${selectedWalkTest.toUpperCase()} updated successfully.');
    } else {
      Fluttertoast.showToast(msg: data['message']);
    }
  }

  Widget _buildWalkInputField(String label, TextEditingController controller, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey.shade500),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade500),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade500),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Details'),
        backgroundColor: Colors.grey.shade500,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _patientDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            final data = snapshot.data ?? {};
            return SingleChildScrollView(
              padding: EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Card(
                      elevation: 3,
                      margin: EdgeInsets.symmetric(vertical: 25.0),
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        padding: EdgeInsets.all(18.0),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 60,
                              backgroundImage: NetworkImage(widget.profileImage),
                              backgroundColor: Colors.grey.shade200,
                            ),
                            SizedBox(height: 16),
                            Text('Doctor ID: ${widget.doctorId}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Patient ID: ${widget.patientId}', style: TextStyle(color: Colors.grey.shade500)),
                            SizedBox(height: 18),
                            Text('Username: ${data['username'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Age: ${data['age'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Gender: ${data['gender'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Alcoholic: ${data['alcoholic'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Smoker: ${data['smoker'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                            Text('Tobacco: ${data['tobacco'] ?? 'N/A'}', style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 25.0),
                  DropdownButton<String>(
                    value: selectedWalkTest,
                    items: [
                      DropdownMenuItem(value: 'walk1', child: Text('Walk 1')),
                      DropdownMenuItem(value: 'walk2', child: Text('Walk 2')),
                      DropdownMenuItem(value: 'walk3', child: Text('Walk 3')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedWalkTest = value!;
                      });
                    },
                  ),
                  _buildWalkInputField('Walk 1', walk1Controller, !walk1Saved),
                  _buildWalkInputField('Walk 2', walk2Controller, walk1Saved && !walk2Saved),
                  _buildWalkInputField('Walk 3', walk3Controller, walk2Saved && !walk3Saved),
                  SizedBox(height: 25.0),
                  Center(
                    child: ElevatedButton(
                      onPressed: handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade500,
                      ),
                      child: Text('Save'),
                    ),
                  ),
                  SizedBox(height: 25.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/requirement', arguments: widget.patientId);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade500,
                          ),
                          child: Text('Patient Requirement'),
                        ),
                      ),
                      SizedBox(width: 10.0),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/pefr', arguments: widget.patientId);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade500,
                          ),
                          child: Text('PEFR'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
