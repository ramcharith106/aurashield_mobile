import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/native_bridge_service.dart';
import 'package:intl/intl.dart';

class ThreatLedger extends StatelessWidget {
  const ThreatLedger({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bridge = Provider.of<NativeBridgeService>(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "THREAT LEDGER",
          style: GoogleFonts.spaceGrotesk(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Chart
          Container(
            height: 200,
            padding: const EdgeInsets.all(20),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 10,
                barTouchData: BarTouchData(enabled: false),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ["M", "T", "W", "T", "F", "S", "S"];
                        return Text(days[value.toInt() % 7], style: const TextStyle(color: Colors.white54, fontSize: 10));
                      },
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(7, (i) => BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: (i + 1).toDouble(), // Mock data
                      color: const Color(0xFF00E5FF),
                      width: 15,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                )),
              ),
            ),
          ),
          
          Expanded(
            child: bridge.intercepts.isEmpty
                ? Center(
                    child: Text(
                      "NO THREATS DETECTED",
                      style: GoogleFonts.inter(color: Colors.white24, letterSpacing: 1),
                    ),
                  )
                : ListView.builder(
                    itemCount: bridge.intercepts.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final intercept = bridge.intercepts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121212),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red.withOpacity(0.2)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    intercept.packageName,
                                    style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    intercept.triggerType,
                                    style: GoogleFonts.inter(color: Colors.white54, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "${(intercept.confidence * 100).toInt()}% CONF",
                                  style: GoogleFonts.spaceGrotesk(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                                Text(
                                  DateFormat('HH:mm').format(intercept.timestamp),
                                  style: GoogleFonts.inter(color: Colors.white24, fontSize: 10),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
