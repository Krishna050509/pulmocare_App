import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PefrScreen extends StatefulWidget {
  @override
  _PefrScreenState createState() => _PefrScreenState();
}

class _PefrScreenState extends State<PefrScreen> {
  bool isLoading = true;
  List<dynamic> peakFlowData = [];
  String patientId = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    patientId = ModalRoute.of(context)?.settings.arguments as String;
    fetchPeakFlowData();
  }

  // Function to fetch PEFR data
  Future<void> fetchPeakFlowData() async {
    setState(() {
      isLoading = true;
    });

    try {
      print('Fetching data for Patient ID: $patientId');
      final response = await http.get(Uri.parse('http://14.139.187.229:8081/pulmo_care/pefr1.php?patientId=$patientId'));

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          peakFlowData = json.decode(response.body);
        });
      } else {
        print('Failed to load data. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error fetching peak flow data: $error');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Breathlessness - Patient ID: $patientId'),
        backgroundColor: Colors.grey.shade500,
      ),
      body: isLoading
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              color: Colors.grey.shade500,
            ),
            SizedBox(height: 10),
            Text('Loading...', style: TextStyle(fontSize: 18, color: Colors.grey.shade700)),
          ],
        ),
      )
          : Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: peakFlowData.length,
          itemBuilder: (ctx, index) {
            var item = peakFlowData[index];
            return Card(
              margin: EdgeInsets.only(bottom: 16.0),
              color: Colors.grey.shade100, // Light grey for card background
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 3,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    Text(item['Date'], style: TextStyle(color: Colors.grey.shade800)),
                    SizedBox(height: 8),
                    Text('Time:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    Text(item['Time'], style: TextStyle(color: Colors.grey.shade800)),
                    SizedBox(height: 8),
                    Text('PEFR:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                    Text(item['PEFR'], style: TextStyle(color: Colors.grey.shade800)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
