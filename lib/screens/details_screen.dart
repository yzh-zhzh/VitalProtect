import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DetailsScreen extends StatelessWidget {
  final String title;
  final String unit;
  final Color color;
  final String value;     // Current value (e.g. "72")
  final String dateText;
  final List<FlSpot> points; // Real data points

  const DetailsScreen({
    super.key,
    required this.title,
    required this.unit,
    required this.color,
    required this.value,
    required this.dateText,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 30),
            
            // The Graph Container
            SizedBox(
              height: 300,
              child: points.isEmpty 
                  ? Center(child: Text("No historical data available for today", style: TextStyle(color: Colors.grey[400])))
                  : _buildChart(),
            ),

            const SizedBox(height: 30),
            _buildInfoSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("LATEST READING", style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(value, style: const TextStyle(color: Colors.black, fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Text(unit, style: TextStyle(color: Colors.grey[600], fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        Text(dateText, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
      ],
    );
  }

  Widget _buildChart() {
    // Determine min/max for scaling
    double minY = points.map((e) => e.y).reduce((a, b) => a < b ? a : b) - 5;
    double maxY = points.map((e) => e.y).reduce((a, b) => a > b ? a : b) + 5;
    if (minY < 0) minY = 0;

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        minX: 0,
        maxX: 24, // 24 Hours
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200], strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true, 
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(value.toInt().toString(), style: const TextStyle(color: Colors.grey, fontSize: 10)),
            )
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 6, // Every 6 hours
              getTitlesWidget: (value, meta) {
                switch(value.toInt()) {
                  case 0: return const Text("12AM", style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 6: return const Text("6AM", style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 12: return const Text("12PM", style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 18: return const Text("6PM", style: TextStyle(color: Colors.grey, fontSize: 10));
                  case 24: return const Text("12AM", style: TextStyle(color: Colors.grey, fontSize: 10));
                }
                return const SizedBox();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: points,
            isCurved: true,
            color: color,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: color.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection() {
    String desc = title == "Heart Rate"
        ? "Your heart rate is the number of times your heart beats per minute. Normal resting heart rate for adults ranges from 60 to 100 bpm."
        : "Blood oxygen level (SpO2) indicates how much oxygen your blood is carrying. Healthy levels are typically 95% or higher.";
        
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("About $title", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(desc, style: TextStyle(color: Colors.grey[700], height: 1.5)),
        ],
      ),
    );
  }
}