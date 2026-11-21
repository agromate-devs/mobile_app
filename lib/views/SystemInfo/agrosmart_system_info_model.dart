class AgrosmartSystemInfoModel {
  final String firmwareHash;
  final String idfVersion;
  final String compileDate;
  final String compileTime;
  final int cpuFreqMhz;
  final int freeHeapBytes;
  final int freeInternalHeapBytes;
  final String wifiSsid;
  final String wifiIp;
  final int wifiRssi;
  final bool flashEncryption;
  final bool secureBoot;

  const AgrosmartSystemInfoModel({
    required this.firmwareHash,
    required this.idfVersion,
    required this.compileDate,
    required this.compileTime,
    required this.cpuFreqMhz,
    required this.freeHeapBytes,
    required this.freeInternalHeapBytes,
    required this.wifiSsid,
    required this.wifiIp,
    required this.wifiRssi,
    required this.flashEncryption,
    required this.secureBoot,
  });

  factory AgrosmartSystemInfoModel.fromJson(Map<String, dynamic> json) {
    return AgrosmartSystemInfoModel(
      firmwareHash: _stringValue(json['firmware_hash']),
      idfVersion: _stringValue(json['idf_version']),
      compileDate: _stringValue(json['compile_date']),
      compileTime: _stringValue(json['compile_time']),
      cpuFreqMhz: json['cpu_freq_mhz'] ?? 0,
      freeHeapBytes: json['free_heap_bytes'] ?? 0,
      freeInternalHeapBytes: json['free_internal_heap_bytes'] ?? 0,
      wifiSsid: _stringValue(json['wifi_ssid']),
      wifiIp: _stringValue(json['wifi_ip']),
      wifiRssi: json['wifi_rssi'] ?? 0,
      flashEncryption: json['flash_encryption'] == true,
      secureBoot: json['secure_boot'] == true,
    );
  }

  static String _stringValue(dynamic value) {
    if (value == null || value.toString().isEmpty) return 'N/A';
    return value.toString();
  }
}
