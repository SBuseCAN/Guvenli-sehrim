import "package:flutter/material.dart";
import "package:flutter_map/flutter_map.dart";
import "package:latlong2/latlong.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";
import "../../core/models.dart";

class DepremPage extends StatefulWidget {
  const DepremPage({super.key});

  @override
  State<DepremPage> createState() => _DepremPageState();
}

class _DepremPageState extends State<DepremPage> {
  double _minMagnitude = 0;
  String _ilFiltre = "Tum Iller";

  Color _colorForMagnitude(double value) {
    if (value < 3) return Colors.green;
    if (value < 4.5) return Colors.orange;
    return Colors.red;
  }

  double _pinSize(double value) {
    if (value < 2) return 12;
    if (value < 4) return 18;
    return 24;
  }

  List<DepremItem> _filter(List<DepremItem> input) {
    return input.where((item) {
      final byMagnitude = item.buyukluk >= _minMagnitude;
      final byCity = _ilFiltre == "Tum Iller" || item.il == _ilFiltre;
      return byMagnitude && byCity;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final citySet = <String>{"Tum Iller", ...state.depremList.map((e) => e.il)};
    final filtered = _filter(state.depremList);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Deprem Filtreleri"),
                Slider(
                  key: const Key("deprem_filtre_min_magnitude"),
                  value: _minMagnitude,
                  min: 0,
                  max: 7,
                  divisions: 14,
                  label: "M ${_minMagnitude.toStringAsFixed(1)}",
                  onChanged: (value) {
                    setState(() => _minMagnitude = value);
                  }
                ),
                DropdownButtonFormField<String>(
                  key: const Key("deprem_filtre_sehir"),
                  initialValue: _ilFiltre,
                  items: citySet
                      .map((city) => DropdownMenuItem(value: city, child: Text(city)))
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _ilFiltre = value);
                    }
                  }
                )
              ]
            )
          )
        ),
        Card(
          key: const Key("deprem_harita"),
          child: SizedBox(
            height: 250,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: filtered.isEmpty
                    ? const LatLng(39.0, 35.0)
                    : LatLng(filtered.first.enlem, filtered.first.boylam),
                initialZoom: 5.5
              ),
              children: [
                TileLayer(urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png"),
                MarkerLayer(
                  markers: filtered
                      .where((e) => e.enlem != 0 && e.boylam != 0)
                      .take(100)
                      .map((e) => Marker(
                            point: LatLng(e.enlem, e.boylam),
                            width: _pinSize(e.buyukluk),
                            height: _pinSize(e.buyukluk),
                            child: Icon(Icons.circle, color: _colorForMagnitude(e.buyukluk), size: _pinSize(e.buyukluk))
                          ))
                      .toList(growable: false)
                )
              ]
            )
          )
        ),
        for (var index = 0; index < filtered.length; index++)
          ListTile(
            key: Key("deprem_item_$index"),
            title: Text("M ${filtered[index].buyukluk.toStringAsFixed(1)} - ${filtered[index].il}"),
            subtitle: Text(filtered[index].yer),
            trailing: Text(filtered[index].zaman.split("T").first)
          )
      ]
    );
  }
}
