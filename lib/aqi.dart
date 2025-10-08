import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AQIService {
  final String city;
  final String token = "36f84cef674bf0c3a273055fe213b6d39dc579a3";

  AQIService({required this.city});

  Future<Map<String, dynamic>> fetchAQI() async {
    final url = "https://api.waqi.info/feed/$city/?token=$token";
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {
        "aqi": data["data"]["aqi"],
        "temp": data["data"]["iaqi"]["t"]["v"],
      };
    } else {
      throw Exception("Failed to load AQI");
    }
  }
}

class AQIScreen extends StatefulWidget {
  const AQIScreen({super.key});

  @override
  State<AQIScreen> createState() => _AQIState();
}

class _AQIState extends State<AQIScreen> {
  int? aqi;
  double? temp;
  String city = "Bangkok";
  String message = "";

  Future<void> getData() async {
    final service = AQIService(city: city);
    final result = await service.fetchAQI();
    setState(() {
      aqi = result["aqi"];
      temp = result["temp"].toDouble();
      message = _getAQIMessage(aqi!);
    });
  }

  String _getAQIMessage(int aqi) {
    if (aqi <= 50)
      return "Good";
    else if (aqi <= 100)
      return "Moderate";
    else if (aqi <= 150)
      return "Unhealthy for Sensitive Groups";
    else if (aqi <= 200)
      return "Unhealthy";
    else if (aqi <= 300)
      return "Very Unhealthy";
    else
      return "Hazardous";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Air Quality Index (AQI)'),
        backgroundColor: const Color.fromRGBO(244, 244, 226, 1),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/PM2.5.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 30),
              Icon(
                Icons.location_on,
                color: Colors.white,
                shadows: [
                  Shadow(
                    blurRadius: 10.0,
                    color: Colors.black, // เงาสีดำ
                    offset: Offset(2, 2), // ขยับเงา
                  ),
                ],
                size: 40,
              ),
              Text(
                city,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black, // เงาสีดำ
                      offset: Offset(2, 2), // ขยับเงา
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                "$aqi",
                style: TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black.withOpacity(0.5), // เงาสีดำ
                      offset: Offset(2, 2), // ขยับเงา
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Temperature: ${temp?.toStringAsFixed(1)} °C",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  shadows: [Shadow(blurRadius: 10.0, color: Colors.white)],
                ),
              ),
              SizedBox(height: 20),
              Text(
                message,
                style: TextStyle(
                  fontSize: 50,
                  fontWeight: FontWeight.w500,
                  color: message == "Good"
                      ? Colors.green
                      : message == "Moderate"
                      ? Colors.yellow
                      : message == "Unhealthy for Sensitive Groups"
                      ? Colors.orange
                      : message == "Unhealthy"
                      ? Colors.red
                      : message == "Very Unhealthy"
                      ? const Color.fromARGB(255, 70, 3, 82)
                      : message == "Hazardous"
                      ? const Color.fromARGB(255, 77, 2, 18)
                      : Colors.black,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.white.withOpacity(0.5), // เงาสีดำ
                      offset: Offset(2, 2), // ขยับเงา
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: getData,
                icon: const Icon(Icons.refresh),
                label: const Text("Refresh"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
