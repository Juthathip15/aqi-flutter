import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

void main() {
  runApp(const AQIApp());
}

class AQIApp extends StatelessWidget {
  const AQIApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Air Quality Index (AQI)',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      home: const AQIHome(city: 'Bangkok'),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AQIHome extends StatefulWidget {
  const AQIHome({super.key, required this.city});
  final String city;

  @override
  State<AQIHome> createState() => _AQIHomeState();
}

class _AQIHomeState extends State<AQIHome> {
  late Future<AirData> _future;

  static const _token =
      String.fromEnvironment('AQICN_TOKEN', defaultValue: '');

  final bool _useGeo = false;
  final double _lat = 13.7563;
  final double _lon = 100.5018;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<AirData> _fetch() {
    if (_useGeo) {
      return AirService.fetchByGeo(_lat, _lon, _token);
    }
    return AirService.fetchByCity(widget.city, _token);
  }

  void _refresh() {
    setState(() {
      _future = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AirData>(
      future: _future,
      builder: (context, snap) {
        final isLoading = snap.connectionState == ConnectionState.waiting;
        final error = snap.error;
        final data = snap.data;

        final style = styleForAqi(data?.aqi ?? 50);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: style.gradient,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: const Text('Air Quality Index (AQI)'),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(
                              data?.city ?? widget.city,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // States: loading / error / data
                        if (isLoading) ...[
                          const CircularProgressIndicator(color: Colors.white),
                          const SizedBox(height: 16),
                          const Text('Loading…',
                              style: TextStyle(color: Colors.white)),
                        ] else if (error != null) ...[
                          const Icon(Icons.error_outline,
                              color: Colors.white, size: 48),
                          const SizedBox(height: 10),
                          Text(
                            'โหลดข้อมูลไม่สำเร็จ\n${error.toString()}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ] else if (data != null) ...[
                          Text(
                            '${data.aqi}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 120,
                              height: 0.9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -3,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text('AQI',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 16)),
                          const SizedBox(height: 16),
                          Text(
                            'Temperature : ${data.temp?.toStringAsFixed(1) ?? '-'} °C',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text('Air Quality',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Text(
                            style.label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            style.advisory,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14),
                          ),
                          const SizedBox(height: 22),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            alignment: WrapAlignment.center,
                            children: [
                              _InfoChip(
                                  icon: Icons.co2,
                                  label: 'PM2.5 AQI',
                                  value: data.pm25Aqi?.toStringAsFixed(0)),
                              _InfoChip(
                                  icon: Icons.water_drop,
                                  label: 'Humidity',
                                  value: data.humidity?.toStringAsFixed(1),
                                  suffix: ' %'),
                              _InfoChip(
                                  icon: Icons.air,
                                  label: 'Wind',
                                  value: data.wind?.toStringAsFixed(1),
                                  suffix: ' m/s'),
                              _InfoChip(
                                  icon: Icons.speed,
                                  label: 'Pressure',
                                  value: data.pressure?.toStringAsFixed(1),
                                  suffix: ' hPa'),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Updated: ${DateFormat('EEE, HH:mm').format(data.updated ?? DateTime.now())}',
                            style:
                                const TextStyle(color: Colors.white70),
                          ),
                        ],

                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 14),
                          ),
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Refresh',
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Data source: aqicn.org',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}


class AirService {
  static Future<AirData> fetchByCity(String city, String token) async {
    final encoded = Uri.encodeComponent(city);
    final url =
        Uri.parse('https://api.waqi.info/feed/$encoded/?token=$token');

    debugPrint('GET $url');
    final res = await http.get(url).timeout(const Duration(seconds: 15));
    debugPrint('STATUS ${res.statusCode}');
    debugPrint('BODY ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }

    final jsonMap = json.decode(res.body) as Map<String, dynamic>;
    if (jsonMap['status'] != 'ok') {
      final msg = (jsonMap['data'] ?? 'unknown').toString();
      throw Exception('API error: $msg');
    }
    return AirData.fromJson(jsonMap['data']);
  }

  static Future<AirData> fetchByGeo(
      double lat, double lon, String token) async {
    final url = Uri.parse(
        'https://api.waqi.info/feed/geo:$lat;$lon/?token=$token');

    debugPrint('GET $url');
    final res = await http.get(url).timeout(const Duration(seconds: 15));
    debugPrint('STATUS ${res.statusCode}');
    debugPrint('BODY ${res.body}');

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}');
    }
    final jsonMap = json.decode(res.body) as Map<String, dynamic>;
    if (jsonMap['status'] != 'ok') {
      final msg = (jsonMap['data'] ?? 'unknown').toString();
      throw Exception('API error: $msg');
    }
    return AirData.fromJson(jsonMap['data']);
  }
}

class AirData {
  final String city;
  final int aqi;           
  final double? pm25Aqi;   
  final double? temp;     
  final double? humidity;
  final double? wind;    
  final double? pressure; 
  final DateTime? updated;

  AirData({
    required this.city,
    required this.aqi,
    this.pm25Aqi,
    this.temp,
    this.humidity,
    this.wind,
    this.pressure,
    this.updated,
  });

  factory AirData.fromJson(Map<String, dynamic> m) {
    final city = (m['city']?['name'] ?? '') as String;

    DateTime? updated;
    final t = m['time'];
    if (t is Map && t['s'] is String) {
      updated = DateTime.tryParse(t['s']);
    } else if (t is Map && t['iso'] is String) {
      updated = DateTime.tryParse(t['iso']);
    }

    double? _pickIa(String key) {
      final iaqi = m['iaqi'];
      if (iaqi is Map && iaqi[key] is Map && iaqi[key]['v'] != null) {
        return (iaqi[key]['v'] as num).toDouble();
      }
      return null;
    }

    return AirData(
      city: city,
      aqi: (m['aqi'] as num).toInt(),
      pm25Aqi: _pickIa('pm25'),
      temp: _pickIa('t'),
      humidity: _pickIa('h'),
      wind: _pickIa('w'),
      pressure: _pickIa('p'),
      updated: updated,
    );
  }
}

class AqiStyle {
  final String label;
  final String advisory;
  final List<Color> gradient;
  AqiStyle(this.label, this.advisory, this.gradient);
}

AqiStyle styleForAqi(int aqi) {
  if (aqi <= 50) {
    return AqiStyle(
      "Good",
      "อากาศดี ออกกำลังกายกลางแจ้งได้ตามปกติ",
      const [Color(0xFF9BE15D), Color(0xFF00E3AE)],
    );
  } else if (aqi <= 100) {
    return AqiStyle(
      "Moderate",
      "ผู้แพ้ง่ายควรเฝ้าระวัง อาจระคายเคืองเล็กน้อย",
      const [Color(0xFFFFF176), Color(0xFFFFD54F)],
    );
  } else if (aqi <= 150) {
    return AqiStyle(
      "Unhealthy for Sensitive Groups",
      "เด็ก ผู้สูงอายุ และผู้ป่วยโรคทางเดินหายใจควรลดกิจกรรมกลางแจ้ง",
      const [Color(0xFFFFB74D), Color(0xFFFF8A65)],
    );
  } else if (aqi <= 200) {
    return AqiStyle(
      "Unhealthy",
      "สวมหน้ากากและหลีกเลี่ยงกิจกรรมหนักกลางแจ้ง",
      const [Color(0xFFE57373), Color(0xFFD32F2F)],
    );
  } else if (aqi <= 300) {
    return AqiStyle(
      "Very Unhealthy",
      "งดกิจกรรมกลางแจ้งให้นานที่สุด",
      const [Color(0xFFBA68C8), Color(0xFF8E24AA)],
    );
  } else {
    return AqiStyle(
      "Hazardous",
      "อยู่ในอาคาร/ใช้หน้ากากคุณภาพสูง (N95/FFP2)",
      const [Color(0xFF6D4C41), Color(0xFF4E342E)],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, this.value, this.suffix});
  final IconData icon;
  final String label;
  final String? value;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.35)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(
            value != null ? '${value!}${suffix ?? ''}' : '-',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ]),
      ]),
    );
  }
}
class _RefreshButton extends StatelessWidget {
  const _RefreshButton({required this.isLoading, required this.onTap});
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(isLoading ? 0.85 : 1),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: isLoading
              ? const Padding(
                  key: ValueKey('loading'),
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              : const Icon(Icons.refresh,
                  key: ValueKey('icon'), size: 30, color: Colors.black87),
        ),
      ),
    );
  }
}

