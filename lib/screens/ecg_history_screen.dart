import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/health_provider.dart'; // EcgRecord is defined here
import 'ecg_detail_screen.dart';

class EcgHistoryScreen extends StatelessWidget {
  const EcgHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final health = context.watch<HealthProvider>();
    final history = health.ecgHistory;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        title: const Text("ECG Records", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
      ),
      body: history.isEmpty 
        ? const Center(child: Text("No ECG records found."))
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            itemBuilder: (context, index) {
              final record = history[index];
              return _buildHistoryCard(context, record);
            },
          ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, EcgRecord record) {
    final dateStr = "${record.timestamp.month}/${record.timestamp.day}  ${record.timestamp.hour}:${record.timestamp.minute.toString().padLeft(2, '0')}";
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EcgDetailScreen(record: record)),
        );
      },
      child: Container(
        height: 180,
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.diagnosis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(dateStr, style: TextStyle(color: Colors.grey[500], fontSize: 14)),
                  ],
                ),
                Text("${record.avgHeartRate} BPM", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black)),
              ],
            ),
            
            const Spacer(),
            
            SizedBox(
              height: 90,
              child: ClipRect(
                child: LineChart(
                  LineChartData(
                    minY: -0.5,
                    maxY: 2.0,
                    minX: 0,
                    maxX: 10, 
                    gridData: FlGridData(
                      show: true, 
                      drawHorizontalLine: false,
                      drawVerticalLine: true, 
                      verticalInterval: 2.5,
                      getDrawingVerticalLine: (_) => FlLine(color: Colors.grey[200]!, strokeWidth: 1),
                    ),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(
                      show: true, 
                      border: Border.all(color: Colors.grey[200]!)
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: record.dataPoints,
                        isCurved: true,
                        curveSmoothness: 0.1,
                        color: Colors.redAccent,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}