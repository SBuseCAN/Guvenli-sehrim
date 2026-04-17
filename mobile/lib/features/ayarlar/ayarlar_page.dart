import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";

class AyarlarPage extends StatelessWidget {
  const AyarlarPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SwitchListTile(
          key: const Key("ayar_tema"),
          title: const Text("Koyu Tema"),
          value: state.darkTheme,
          onChanged: state.toggleTheme
        ),
        SwitchListTile(
          key: const Key("ayar_bildirim_deprem"),
          title: const Text("Deprem bildirimi"),
          value: state.depremBildirim,
          onChanged: state.setDepremBildirim
        ),
        SwitchListTile(
          key: const Key("ayar_bildirim_aqi"),
          title: const Text("AQI bildirimi"),
          value: state.aqiBildirim,
          onChanged: state.setAqiBildirim
        ),
        Slider(
          key: const Key("ayar_esik_deprem"),
          value: state.depremEsik,
          min: 2,
          max: 7,
          divisions: 10,
          label: "Deprem esik ${state.depremEsik.toStringAsFixed(1)}",
          onChanged: state.setDepremEsik
        ),
        Slider(
          key: const Key("ayar_esik_aqi"),
          value: state.aqiEsik,
          min: 20,
          max: 300,
          divisions: 28,
          label: "AQI esik ${state.aqiEsik.toStringAsFixed(0)}",
          onChanged: state.setAqiEsik
        ),
        DropdownButtonFormField<int>(
          key: const Key("ayar_yenileme_dropdown"),
          initialValue: state.yenilemeDakika,
          items: const [5, 10, 15, 30, 60]
              .map((m) => DropdownMenuItem(value: m, child: Text("$m dk")))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              state.setYenilemeDakika(value);
            }
          }
        ),
        SwitchListTile(
          key: const Key("ayar_offline_simulasyon"),
          title: const Text("Offline simulasyon"),
          value: state.offlineSimulation,
          onChanged: state.toggleOfflineSimulation
        ),
        FilledButton.tonal(
          key: const Key("ayar_onbellek_temizle"),
          onPressed: state.clearCache,
          child: const Text("Onbellek temizle")
        )
      ]
    );
  }
}
