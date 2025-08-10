import 'package:flutter/material.dart';
// import 'package:smart_choltes/views/home_view.dart';
import 'theme/app_theme.dart';
import 'views/bluetooth_off_view.dart';
import 'views/scan_view.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
// import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late BluetoothAdapterState _bluetoothAdapterState;

  @override
  void initState() {
    _bluetoothAdapterState = BluetoothAdapterState.unknown;

    FlutterBluePlus.adapterState.listen((state) {
      setState(() {
        _bluetoothAdapterState = state;
      });
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    Widget currentPage = _bluetoothAdapterState != BluetoothAdapterState.on
        ? const BleOffPage()
        : const ScanPage();

    // // data Dummy
    // final dhtCharacteristic = BluetoothCharacteristic(
    //   remoteId: DeviceIdentifier('00:00:00:00:00:00'),
    //   characteristicUuid: Guid('cdc7651d-88bd-4c0d-8c90-4572db5aa14b'),
    //   serviceUuid: Guid('87e3a34b-5a54-40bb-9d6a-355b9237d42b'),
    // );

    return MaterialApp(
      title: 'Flutter BLE App',
      home: currentPage,
      // home: HomePage(dhtCharacteristic: dhtCharacteristic),
      theme: appTheme,
      debugShowCheckedModeBanner: false,
    );
  }
}
