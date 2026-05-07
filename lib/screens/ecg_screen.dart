import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/health_provider.dart';

class EcgScreen extends StatelessWidget {
  const EcgScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    // Ensure we have data points, otherwise provide a flat line to prevent crash
    final points = health.ecgPoints.isNotEmpty 
        ? health.ecgPoints 
        : [const FlSpot(0, 0), const FlSpot(10, 0)];

    return Scaffold(
      appBar: AppBar(title: const Text("Live ECG Monitor")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Container looking like a medical monitor
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black, // Dark background for contrast
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[800]!),
                ),
                child: ClipRect(
                  child: LineChart(
                    LineChartData(
                      minY: -0.5,
                      maxY: 2.0,
                      // Dynamic X axis based on data
                      minX: points.first.x,
                      maxX: points.last.x, 
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: true,
                        // Green grid lines like old monitors
                        getDrawingHorizontalLine: (value) => FlLine(color: Colors.green.withOpacity(0.2), strokeWidth: 1),
                        getDrawingVerticalLine: (value) => FlLine(color: Colors.green.withOpacity(0.2), strokeWidth: 1),
                      ),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: points,
                          isCurved: true,
                          curveSmoothness: 0.1,
                          color: Colors.greenAccent, // Bright green line
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.circle, color: Colors.green, size: 12),
                const SizedBox(width: 8),
                Text(
                  "Live Heart Rate: ${health.heartRate} BPM", 
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              "Visualizer based on Real Heart Rate", 
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)
            ),
          ],
        ),
      ),
    );
  }
}