import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';


class ClimateAlertScreen extends StatefulWidget {
  @override
  _ClimateAlertScreenState createState() => _ClimateAlertScreenState();
}

class _ClimateAlertScreenState extends State<ClimateAlertScreen>
    with SingleTickerProviderStateMixin {
  double temperature = 28.0; // °C (mocked)
  String weatherEmoji = '☀️';
  Color gradientStart = Colors.blueGrey.shade900;
  Color gradientEnd = Colors.blue.shade300;

  List<AlertItem> alerts = [];
  String tickerMessage = 'All systems nominal.';

  Timer? _mockTimer;
  AnimationController? _tickerController;

  String selectedCrop = 'Wheat';

  @override
  void initState() {
    super.initState();

    // Mock updates - replace with your real API calls
    _mockTimer = Timer.periodic(Duration(seconds: 4), (_) => _mockUpdate());

    _tickerController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _mockTimer?.cancel();
    _tickerController?.dispose();
    super.dispose();
  }

  void _mockUpdate() {
    // random walk for temperature
    final rnd = Random();
    final change = (rnd.nextDouble() * 2 - 1); // -1..1
    double newTemp = (temperature + change).clamp(-5.0, 50.0);

    // small logic to generate alerts
    List<AlertItem> newAlerts = [];
    if (newTemp >= 40) {
      newAlerts.add(AlertItem(
          level: AlertLevel.danger,
          title: 'Heatwave expected',
          detail: 'Temperatures may exceed 40°C — avoid spraying pesticides.'));
    } else if (newTemp >= 35) {
      newAlerts.add(AlertItem(
          level: AlertLevel.warning,
          title: 'High temperature notice',
          detail: 'Use shade nets & schedule irrigation early morning.'));
    }

    // Occasionally simulate rain/storm
    if (rnd.nextDouble() < 0.12) {
      newAlerts.add(AlertItem(
          level: AlertLevel.caution,
          title: 'Rain likely',
          detail: 'Light to moderate showers expected in the next 6 hours.'));
    }

    // If no alerts, add a green safe message
    if (newAlerts.isEmpty) {
      newAlerts.add(AlertItem(
          level: AlertLevel.safe,
          title: 'Conditions normal',
          detail: 'No immediate actions required.'));
    }

    setState(() {
      temperature = double.parse(newTemp.toStringAsFixed(1));
      alerts = newAlerts;
      tickerMessage = alerts.map((a) => a.shortString).join('  •  ');

      // quick gradient change
      if (temperature >= 38) {
        gradientStart = Colors.deepOrange.shade700;
        gradientEnd = Colors.orange.shade200;
        weatherEmoji = '🔥';
      } else if (temperature <= 5) {
        gradientStart = Colors.blueGrey.shade900;
        gradientEnd = Colors.blue.shade200;
        weatherEmoji = '❄️';
      } else if (alerts.any((a) => a.title.contains('Rain'))) {
        gradientStart = Colors.indigo.shade900;
        gradientEnd = Colors.blueGrey.shade400;
        weatherEmoji = '🌧️';
      } else {
        gradientStart = Colors.lightBlue.shade400;
        gradientEnd = Colors.blue.shade200;
        weatherEmoji = '☀️';
      }
    });
  }

  Map<String, String> cropAdvice(String crop, double temp, List<AlertItem> alerts) {
    // Minimal crop-specific rules, extend as needed
    final a = alerts.map((e) => e.level).contains(AlertLevel.danger);
    if (crop.toLowerCase().contains('wheat')) {
      if (temp >= 35 || a) {
        return {
          'action': 'Delay irrigation & pesticide spray',
          'reason': 'High temperature stress — reduce spraying during hottest part.'
        };
      }
      return {
        'action': 'Normal schedule',
        'reason': 'Temperature OK for wheat growth.'
      };
    }

    if (crop.toLowerCase().contains('rice')) {
      if (temp <= 10) {
        return {
          'action': 'Protect seedlings from frost',
          'reason': 'Low temperature may damage young plants.'
        };
      }
      return {
        'action': 'Maintain standing water as usual',
        'reason': 'Rice prefers warmer wet conditions.'
      };
    }

    return {
      'action': 'Follow general advisory',
      'reason': 'No crop-specific alert.'
    };
  }

  @override
  Widget build(BuildContext context) {
    final advice = cropAdvice(selectedCrop, temperature, alerts);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Animated gradient background
            AnimatedContainer(
              duration: Duration(milliseconds: 900),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [gradientStart, gradientEnd],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: title + crop selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Climate & Alerts',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 6),
                          Text('Location: Your Village',
                              style:
                              TextStyle(color: Colors.white70, fontSize: 13)),
                        ],
                      ),

                      // Crop selector
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(12)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                              dropdownColor: Colors.white,
                              value: selectedCrop,
                              items: ['Wheat', 'Rice', 'Maize', 'Sugarcane']
                                  .map((c) => DropdownMenuItem(
                                child: Text(c),
                                value: c,
                              ))
                                  .toList(),
                              onChanged: (v) {
                                setState(() => selectedCrop = v ?? selectedCrop);
                              }),
                        ),
                      )
                    ],
                  ),

                  SizedBox(height: 18),

                  // Circular gauge + emoji
                  Row(
                    children: [
                      // Gauge
                      Expanded(
                        child: Container(
                          height: 170,
                          child: CustomPaint(
                            painter: _GaugePainter(temperature),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('${temperature.toStringAsFixed(1)}°C',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 26,
                                          fontWeight: FontWeight.bold)),
                                  SizedBox(height: 6),
                                  Text(weatherEmoji, style: TextStyle(fontSize: 28)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: 12),

                      // Mini summary column
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _smallInfo('Feels like', '${(temperature + 1).toStringAsFixed(1)}°C'),
                          SizedBox(height: 10),
                          _smallInfo('Humidity', '55%'),
                          SizedBox(height: 10),
                          _smallInfo('Wind', '5 km/h'),
                        ],
                      )
                    ],
                  ),

                  SizedBox(height: 14),

                  // Ticker / Marquee
                  SizedBox(
                    height: 36,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        color: Colors.black26,
                        child: AnimatedBuilder(
                          animation: _tickerController!,
                          builder: (context, child) {
                            // translate ticker horizontally
                            final w = MediaQuery.of(context).size.width;
                            final dx = (_tickerController!.value) * (w + tickerMessage.length * 6);
                            return Transform.translate(
                              offset: Offset(-dx % (w + 20), 0),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                child: Row(
                                  children: [
                                    Icon(Icons.notifications, color: Colors.white70),
                                    SizedBox(width: 8),
                                    Text(tickerMessage,
                                        style: TextStyle(color: Colors.white70, fontSize: 14)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 14),

                  // Alerts horizontal list
                  SizedBox(
                    height: 110,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: alerts.length,
                      itemBuilder: (context, i) {
                        final a = alerts[i];
                        return _alertCard(a);
                      },
                    ),
                  ),

                  SizedBox(height: 12),

                  // Action suggestions + CTA
                  Card(
                    color: Colors.white.withOpacity(0.12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Suggested action for $selectedCrop',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                SizedBox(height: 6),
                                Text(advice['action']!, style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 8),
                                Text(advice['reason']!, style: TextStyle(color: Colors.white54, fontSize: 12)),
                              ],
                            ),
                          ),

                          ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orangeAccent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                              onPressed: () {
                                // Quick actions: save advisory, notify workers, schedule irrigation
                                _showQuickActions();
                              },
                              child: Text('Take Action'))
                        ],
                      ),
                    ),
                  ),

                  Spacer(),

                  // Footer small tips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Last synced: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                          style: TextStyle(color: Colors.white54, fontSize: 12)),
                      Text('Tap alerts for details', style: TextStyle(color: Colors.white54, fontSize: 12))
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _smallInfo(String title, String value) => Container(
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(color: Colors.white70, fontSize: 12)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    ),
  );

  Widget _alertCard(AlertItem a) {
    IconData icon = Icons.info;
    Color bg = Colors.green.shade600;
    if (a.level == AlertLevel.danger) {
      icon = Icons.warning_amber_rounded;
      bg = Colors.red.shade600;
    } else if (a.level == AlertLevel.warning) {
      icon = Icons.warning;
      bg = Colors.orange.shade600;
    } else if (a.level == AlertLevel.caution) {
      icon = Icons.grain;
      bg = Colors.yellow.shade700;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: GestureDetector(
        onTap: () => _showAlertDetail(a),
        child: Container(
          width: 240,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [Icon(icon, color: Colors.white), SizedBox(width: 8), Text(a.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))]),
                  Text(a.level.label, style: TextStyle(color: Colors.white70))
                ],
              ),
              SizedBox(height: 8),
              Text(a.detail, style: TextStyle(color: Colors.white.withOpacity(0.95), fontSize: 13)),
              Spacer(),
              Align(alignment: Alignment.bottomRight, child: Text('Tap for details', style: TextStyle(color: Colors.white70, fontSize: 11)))
            ],
          ),
        ),
      ),
    );
  }

  void _showAlertDetail(AlertItem a) {
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
        builder: (ctx) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text(a.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(a.level.label)],
                ),
                SizedBox(height: 12),
                Text(a.detail, style: TextStyle(fontSize: 15)),
                SizedBox(height: 12),
                Text('Suggested steps:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('- Follow local extension officer guidance\n- Reschedule spray / irrigation as required\n- Notify laborers if work is risky', style: TextStyle(fontSize: 14)),
                SizedBox(height: 16),
                Row(children: [
                  ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text('Close')),
                  SizedBox(width: 12),
                  OutlinedButton(onPressed: () => Navigator.pop(ctx), child: Text('Share'))
                ])
              ],
            ),
          );
        });
  }

  void _showQuickActions() {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Quick Actions'),
          content: Text('Notify workers or save advisory to device?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx), child: Text('Notify'))
          ],
        ));
  }
}

// Simple custom painter for gauge
class _GaugePainter extends CustomPainter {
  final double temp; // -10..50 expected
  _GaugePainter(this.temp);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;

    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..color = Colors.white24;

    canvas.drawCircle(center, radius, basePaint);

    // Map temp to sweep angle -10 -> -135deg, 50 -> +135deg
    final startAngle = -pi * 3 / 4;
    final endAngle = pi * 3 / 4;
    final t = ((temp + 10) / 60).clamp(0.0, 1.0);
    final sweep = startAngle + (endAngle - startAngle) * t;

    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: sweep,
      colors: [Colors.greenAccent, Colors.yellowAccent, Colors.deepOrangeAccent, Colors.redAccent],
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweep - startAngle, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) => oldDelegate.temp != temp;
}

enum AlertLevel { danger, warning, caution, safe }

extension AlertLevelExt on AlertLevel {
  String get label {
    switch (this) {
      case AlertLevel.danger:
        return 'DANGER';
      case AlertLevel.warning:
        return 'WARNING';
      case AlertLevel.caution:
        return 'CAUTION';
      default:
        return 'SAFE';
    }
  }
}

class AlertItem {
  final AlertLevel level;
  final String title;
  final String detail;

  AlertItem({required this.level, required this.title, required this.detail});

  String get shortString => '$title - $detail';
}
