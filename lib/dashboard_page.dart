import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

import 'history_page.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const DashboardPage({super.key, required this.onThemeToggle});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Path points to /Live for the gauge
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref(
    "AtmosScanner/Live",
  );
  final DatabaseReference _controlRef = FirebaseDatabase.instance.ref(
    "AtmosScanner/Controls",
  );

  double temp = 0.0, hum = 0.0, dist = 0.0;
  int gas = 0;
  bool _isLoading = true;
  bool _isAlertShown = false;

  @override
  void initState() {
    super.initState();
    _activateListeners();
  }

  void _activateListeners() {
    _dbRef.onValue.listen((event) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (event.snapshot.value == null) return;

      try {
        final data = Map<dynamic, dynamic>.from(event.snapshot.value as Map);
        setState(() {
          temp = _toDouble(data['temp']);
          hum = _toDouble(data['hum']);
          gas = _toInt(data['gas']);
          dist = _toDouble(data['dist']);
        });

        if (gas > 500 && !_isAlertShown) {
          _showGasPopup();
        } else if (gas <= 500) {
          _isAlertShown = false;
        }
      } catch (e) {
        debugPrint("Error parsing data: $e");
      }
    });
  }

  double _toDouble(dynamic value) => (value is num) ? value.toDouble() : 0.0;

  int _toInt(dynamic value) => (value is num) ? value.toInt() : 0;

  Future<void> _exportToPdf() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          children: [
            pw.Header(level: 0, child: pw.Text("ATMOSCORE LIVE REPORT")),
            pw.Text("Timestamp: ${DateTime.now()}"),
            pw.Divider(),
            pw.Text("Temp: $temp C | Hum: $hum % | Gas: $gas PPM"),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  void _showGasPopup() {
    _isAlertShown = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text("GAS LEAK", style: TextStyle(color: Colors.white)),
        content: Text(
          "Gas Level: $gas PPM",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () => FirebaseAuth.instance.signOut(),
        ),
        title: const Text("ATMOS DASHBOARD"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.amber),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const HistoryPage()),
            ),
            tooltip: "View History",
          ),
          IconButton(
            icon: const Icon(
              Icons.picture_as_pdf_rounded,
              color: Colors.lightBlueAccent,
            ),
            onPressed: _exportToPdf,
          ),
          IconButton(
            onPressed: widget.onThemeToggle,
            icon: const Icon(Icons.contrast),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildMultiColorGauge(), // The updated Gauge
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        _buildDataTile(
                          "Temp",
                          "${temp.toStringAsFixed(1)}°C",
                          Icons.thermostat,
                          Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _buildDataTile(
                          "Humidity",
                          "$hum%",
                          Icons.water_drop,
                          Colors.blue,
                        ),
                        const SizedBox(width: 8),
                        _buildDataTile(
                          "Distance",
                          dist > 0 ? "${dist.toInt()}cm" : "Clear",
                          Icons.sensors,
                          Colors.purple,
                        ),
                      ],
                    ),
                    const Divider(height: 50, color: Colors.white12),
                    _buildControlSwitch("LED Loop Mode", "ledLoop"),
                    _buildControlSwitch("Emergency Buzzer", "buzzerLoop"),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMultiColorGauge() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        height: 220,
        child: SfRadialGauge(
          axes: <RadialAxis>[
            RadialAxis(
              minimum: 0,
              maximum: 1500,
              axisLabelStyle: const GaugeTextStyle(color: Colors.white54),
              ranges: <GaugeRange>[
                GaugeRange(startValue: 0, endValue: 500, color: Colors.green),
                GaugeRange(
                  startValue: 500,
                  endValue: 1000,
                  color: Colors.yellow,
                ),
                GaugeRange(startValue: 1000, endValue: 1500, color: Colors.red),
              ],
              pointers: <GaugePointer>[
                NeedlePointer(value: gas.toDouble(), needleColor: Colors.white),
              ],
              annotations: <GaugeAnnotation>[
                GaugeAnnotation(
                  widget: Text(
                    '$gas PPM',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  angle: 90,
                  positionFactor: 0.8,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataTile(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(13),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlSwitch(String title, String key) {
    return StreamBuilder(
      stream: _controlRef.child(key).onValue,
      builder: (context, snapshot) {
        bool val = false;
        if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
          final rawValue = snapshot.data!.snapshot.value;
          if (rawValue is bool) {
            val = rawValue;
          } else if (rawValue is int) {
            val = rawValue == 1;
          }
        }
        return SwitchListTile(
          title: Text(title, style: const TextStyle(color: Colors.white)),
          value: val,
          activeThumbColor: Colors.lightBlueAccent,
          onChanged: (v) => _controlRef.child(key).set(v),
        );
      },
    );
  }
}
