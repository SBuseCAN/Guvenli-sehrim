import "package:fl_chart/fl_chart.dart";
import "package:flutter/material.dart";
import "package:flutter_map/flutter_map.dart";
import "package:latlong2/latlong.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";

class AqiPage extends StatelessWidget {
  const AqiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentAqi = state.aqiList.isEmpty ? 0 : state.aqiList.first.deger;
    final color = state.aqiColor(currentAqi);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (state.aqiList.isNotEmpty)
          Card(
            key: const Key("aqi_deger"),
            child: ListTile(
              title: const Text("Guncel AQI"),
              subtitle: Text(state.aqiList.first.istasyon),
              trailing: Text(state.aqiList.first.deger.toString())
            )
          ),
        if (state.aqiList.isNotEmpty)
          Card(
            key: const Key("aqi_kategori"),
            child: ListTile(
              title: const Text("Kategori"),
              trailing: Text(state.aqiList.first.kategori)
            )
          ),
        Card(
          key: const Key("aqi_renk_gosterge"),
          child: ListTile(
            title: const Text("Renk gostergesi"),
            subtitle: Text("AQI: $currentAqi"),
            trailing: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))
            )
          )
        ),
        Card(
          key: const Key("aqi_oneri_kart"),
          child: ListTile(title: const Text("Saglik onerisi"), subtitle: Text(state.aqiSaglikOnerisi))
        ),
        Card(
          key: const Key("aqi_trend_grafik"),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              height: 170,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 300,
                  gridData: const FlGridData(show: true),
                  titlesData: const FlTitlesData(
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false))
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: Colors.teal,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      spots: [
                        for (var i = 0; i < state.aqiTrendSerisi.length; i++)
                          FlSpot(i.toDouble(), state.aqiTrendSerisi[i])
                      ]
                    )
                  ]
                )
              )
            )
          )
        ),
        Card(
          key: const Key("aqi_istasyon_harita"),
          child: SizedBox(
            height: 240,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: state.aqiList.isEmpty
                    ? const LatLng(41.01, 28.97)
                    : LatLng(state.aqiList.first.enlem, state.aqiList.first.boylam),
                initialZoom: 9
              ),
              children: [
                TileLayer(urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
                MarkerLayer(
                  markers: state.aqiList
                      .where((e) => e.enlem != 0 && e.boylam != 0)
                      .take(30)
                      .map(
                        (e) => Marker(
                          point: LatLng(e.enlem, e.boylam),
                          width: 24,
                          height: 24,
                          child: const Icon(Icons.location_pin, color: Colors.red)
                        )
                      )
                      .toList(growable: false)
                )
              ]
            )
          )
        )
      ]
    );
  }
}
