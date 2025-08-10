class ReceivedDataModel {
  final int ledStatus;
  final double Suhu;
  final double Detak_Jantung;
  final double SpO2;
  final double latitude;
  final double longitude;

  ReceivedDataModel({
    required this.ledStatus,
    required this.Suhu,
    required this.Detak_Jantung,
    required this.SpO2,
    required this.latitude,
    required this.longitude,
  });

  factory ReceivedDataModel.fromJson(Map<String, dynamic> json) {
    return ReceivedDataModel(
      ledStatus: json['ledStatus'],
      Suhu: json['Suhu'],
      Detak_Jantung: json['Detak Jantung'],
      SpO2: json['SpO2'],
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'ledStatus': ledStatus};
  }
}

class SendDataModel {
  final String ledStatus;

  SendDataModel({required this.ledStatus});

  Map<String, dynamic> toJson() {
    return {'ledStatus': ledStatus};
  }
}
