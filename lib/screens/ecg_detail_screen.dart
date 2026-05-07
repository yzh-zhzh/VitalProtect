import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/health_provider.dart'; // Required for EcgRecord class

class EcgDetailScreen extends StatelessWidget {
  final EcgRecord record;

  const EcgDetailScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    // Basic date formatting
    final dateStr = "${record.timestamp.year}/${record.timestamp.month}/${record.timestamp.day} ${record.timestamp.hour}:${record.timestamp.minute.toString().padLeft(2, '0')}";

    // Determine color based on diagnosis for visual feedback
    final isAbnormal = record.diagnosis == "Atrial Fibrillation";
    final warningColor = isAbnormal ? Colors.red : Colors.black87;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("ECG Detail"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.diagnosis, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Large Chart
            Container(
              height: 300,
              width: double.infinity,
              color: const Color(0xFFF9F9F9),
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: LineChart(
                  LineChartData(
                    minY: -0.5,
                    maxY: 2.0,
                    minX: 0,
                    maxX: 30, // Show more data in detail view
                    gridData: FlGridData(
                      show: true,
                      drawHorizontalLine: true,
                      drawVerticalLine: true,
                      getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey[300]!, strokeWidth: 1),
                      getDrawingVerticalLine: (_) => FlLine(color: Colors.grey[300]!, strokeWidth: 1),
                    ),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: record.dataPoints,
                        isCurved: true,
                        color: Colors.redAccent,
                        barWidth: 3,
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // 3. Stats Row
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Text("Avg ${record.avgHeartRate} BPM", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),

            const Divider(),

            // 4. Dynamic Analysis Text
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                record.description, 
                style: TextStyle(
                  fontSize: 16, 
                  height: 1.5, 
                  fontWeight: isAbnormal ? FontWeight.bold : FontWeight.normal,
                  color: warningColor,
                ),
              ),
            ),
            
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                "If you believe you are having a heart attack, call emergency services.",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}