import 'dart:convert';
import 'package:flutter/material.dart';
import '../model/data_model.dart';
import 'scan_view.dart';
import '../widgets/connection_info_widget.dart';
import '../widgets/title_widget.dart';
import '../widgets/sensor_data_widget.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.dhtCharacteristic});
  final BluetoothCharacteristic dhtCharacteristic;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ReceivedDataModel _dataModel;
  late BluetoothCharacteristic _dhtCharacteristic;

  final TextEditingController _chatController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  List<String> _chatMessages = [];

  Future<void> _sendChatMessage(String message) async {
    if (_dhtCharacteristic.device.isConnected) {
      final jsonMsg = jsonEncode({'chat': message});
      await _dhtCharacteristic.write(utf8.encode(jsonMsg));
      setState(() {
        _chatMessages.add("Me: $message");
      });
      _chatController.clear();
      // Scroll ke bawah otomatis
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_chatScrollController.hasClients) {
          _chatScrollController.jumpTo(
            _chatScrollController.position.minScrollExtent,
          );
        }
      });
    }
  }

  @override
  void initState() {
    _dhtCharacteristic = widget.dhtCharacteristic;
    _dataModel = ReceivedDataModel(
      ledStatus: 0,
      Suhu: 0.0,
      Detak_Jantung: 0,
      SpO2: 0,
      latitude: 0.0,
      longitude: 0.0,
    );
    _listenBleData();
    super.initState();
  }

  @override
  void dispose() {
    if (_dhtCharacteristic.device.isConnected) {
      _dhtCharacteristic.device.disconnect();
    }
    _chatController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  void _listenBleData() async {
    await _dhtCharacteristic.setNotifyValue(true);
    _dhtCharacteristic.lastValueStream.listen((value) {
      if (mounted) {
        try {
          var decode = utf8.decode(value);
          print('BLE Data: $decode');
          final data = jsonDecode(decode);

          if (data['chat'] != null) {
            setState(() {
              _chatMessages.add("ESP32: ${data['chat']}");
            });
            // Scroll ke bawah otomatis
            Future.delayed(const Duration(milliseconds: 100), () {
              if (_chatScrollController.hasClients) {
                _chatScrollController.jumpTo(
                  _chatScrollController.position.minScrollExtent,
                );
              }
            });
          }

          _dataModel = ReceivedDataModel.fromJson(data);
          setState(() {});
        } catch (e) {
          print('Error parsing BLE data: $e');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          children: [
            const Gap(18),
            const TitleWidget(title: 'Smart Choltes', isTitle: true),
            const Gap(10),
            const TitleWidget(title: 'Connection Status', isTitle: false),
            ConnectionInfoWidget(
              isConnected: _dhtCharacteristic.device.isConnected,
              infoText: _dhtCharacteristic.device.isConnected
                  ? 'Connected to ${_dhtCharacteristic.device.platformName}'
                  : 'Disconnected',
              changeStatus: (p0) async {
                await _dhtCharacteristic.device.disconnect();
                setState(() {});
                Fluttertoast.showToast(
                  msg: '${_dhtCharacteristic.device.platformName} disconnected',
                );
                Future.delayed(const Duration(milliseconds: 1500)).then(
                  (value) => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const ScanPage()),
                  ),
                );
              },
            ),
            const Gap(18),
            const TitleWidget(title: 'Sensor Data', isTitle: false),
            const Gap(8),
            // Sensor Data Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SensorDataWidget(
                    title: 'Temp',
                    info: '${_dataModel.Suhu.toStringAsFixed(1)}',
                    iconData: Icons.thermostat_outlined,
                    color: Colors.redAccent,
                    note: '°C',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SensorDataWidget(
                    title: 'Heart',
                    info: '${_dataModel.Detak_Jantung}',
                    iconData: Icons.favorite_outline,
                    color: Colors.pinkAccent,
                    note: 'bpm',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SensorDataWidget(
                    title: 'Pressure',
                    info: '${_dataModel.Detak_Jantung}',
                    iconData: Icons.monitor_heart,
                    color: Colors.deepPurple,
                    note: "mmHg",
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SensorDataWidget(
                    title: 'SpO2',
                    info: '${_dataModel.SpO2}',
                    iconData: Icons.water_drop,
                    color: Colors.blueAccent,
                    note: '%',
                  ),
                ),
              ],
            ),
            const Gap(18),
            // GPS Card
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'GPS',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 220,
                    child: FlutterMap(
                      options: MapOptions(
                        center: LatLng(
                          _dataModel.latitude,
                          _dataModel.longitude,
                        ),
                        zoom: 15,
                        interactiveFlags: InteractiveFlag.none,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: ['a', 'b', 'c'],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              width: 40,
                              height: 40,
                              point: LatLng(
                                _dataModel.latitude,
                                _dataModel.longitude,
                              ),
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lat: ${_dataModel.latitude}, Lon: ${_dataModel.longitude}',
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                ],
              ),
            ),
            const Gap(18),
            // Chat Box
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 2.0,
                vertical: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Live Chat',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListView(
                      controller: _chatScrollController,
                      reverse: true,
                      children: _chatMessages.reversed.map((msg) {
                        final isMe = msg.startsWith("Me:");
                        return Align(
                          alignment: isMe
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isMe
                                  ? Colors.blueAccent
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(isMe ? 16 : 0),
                                bottomRight: Radius.circular(isMe ? 0 : 16),
                              ),
                            ),
                            child: Text(
                              msg
                                  .replaceFirst("Me: ", "")
                                  .replaceFirst("ESP32: ", ""),
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black87,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _chatController,
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(12),
                        ),
                        onPressed: () {
                          if (_chatController.text.trim().isNotEmpty) {
                            _sendChatMessage(_chatController.text.trim());
                          }
                        },
                        child: const Icon(Icons.send, color: Colors.white),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
