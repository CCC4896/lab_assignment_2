import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
// ignore: unused_import
import 'package:geolocator/geolocator.dart';
import '../models/fair_model.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
// ignore: unused_import
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Fair _nearestFair;
  

  LatLng? _currentLatLng;
  String _address = 'Loading...';
  bool _atFair = false;
  int _totalPoints = 0;
  List<String> _history = [];

  @override
  void initState() {
    super.initState();
  
    _nearestFair = Fair(
      name: 'Education Fair',
      latitude: 3.1390,
      longitude: 101.6869,
      points: 10,
      radius: 50,
    );
    _init();
  }

  Future<void> _init() async {
    await _loadLocation();
    await _loadPointsAndHistory();
  }

  Future<void> _loadLocation() async {
   
    final posData = await LocationService.getCurrentPosition(); 
    
    // ignore: unnecessary_null_comparison, dead_code
    if (posData == null) {
      setState(() {
        _address = 'Unable to get location';
        _atFair = false;
      });
      return;
    }

    LatLng currentLatLng = LatLng(posData.latitude, posData.longitude);

    String addr = await LocationService.getAddressFromPosition(posData);
    
    bool atFair = LocationService.isAtFair(posData, _nearestFair);

    setState(() {
      _currentLatLng = currentLatLng;
      _address = addr;
      _atFair = atFair;
    });
  }

 Future<void> _loadPointsAndHistory() async {
 
    int points = await StorageService.getTotalPoints();
    List<String> hist = await StorageService.getHistory();
    
    setState(() {
      _totalPoints = points;
      _history = hist;
    });
  }

  Future<void> _joinFair() async {
    if (_atFair) {
   
      await StorageService.addParticipation(_nearestFair);

      await _loadPointsAndHistory();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Participation recorded!')),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You are not at the fair!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fair Participation')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: _currentLatLng == null
                ? const Center(child: CircularProgressIndicator())
                : FlutterMap(
                    options: MapOptions(center: _currentLatLng!, zoom: 15),
                    children: [
                      TileLayer(
  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
  userAgentPackageName: 'com.example.fair_participation_app',
),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _currentLatLng!,
                            width: 80,
                            height: 80,
                            builder: (ctx) =>
                                const Icon(Icons.person_pin_circle, color: Colors.blue, size: 40),
                          ),
                          Marker(
                            point: LatLng(_nearestFair.latitude, _nearestFair.longitude),width: 80,
                            height: 80,
                            builder: (ctx) =>
                                const Icon(Icons.location_on, color: Colors.red, size: 40),
                          ),
                        ],
                      ),
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: LatLng(_nearestFair.latitude, _nearestFair.longitude),
                            radius: _nearestFair.radius,
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Address: $_address'),
                    const SizedBox(height: 10),Card(
                      child: ListTile(
                        title: Text(_nearestFair.name),
                        subtitle: Text(
                            'Location: (${_nearestFair.latitude}, ${_nearestFair.longitude})\nPoints: ${_nearestFair.points}'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('Status: '),
                        Text(
                          _atFair ? 'At Fair' : 'Not At Fair',
                          style: TextStyle(
                              color: _atFair ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(onPressed: _joinFair, child: const Text('Join Fair')),
                    const SizedBox(height: 10),
                    Text('Total Points Earned: $_totalPoints'),
                    const SizedBox(height: 10),
                    const Text('Participation History:'),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _history.length,
                      itemBuilder: (context, index) => ListTile(title: Text(_history[index])),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}