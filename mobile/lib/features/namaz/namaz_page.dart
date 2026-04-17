import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";

class NamazPage extends StatelessWidget {
  const NamazPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final summary = state.namazOzeti;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          key: const Key("namaz_kalan_sure"),
          child: ListTile(
            title: const Text("Kalan sure"),
            subtitle: Text(summary.kalan)
          )
        ),
        Card(
          key: const Key("namaz_yaklasan_vakit"),
          child: ListTile(
            title: const Text("Yaklasan vakit"),
            subtitle: Text("${summary.isim} - ${summary.saat}")
          )
        ),
        Card(
          key: const Key("namaz_5_vakit_text"),
          child: ListTile(
            title: const Text("5 vakit"),
            subtitle: Text(state.namazList.isEmpty ? "Veri yok" : state.namazList.first.toString())
          )
        ),
        Card(
          key: const Key("namaz_haftalik_liste"),
          child: Column(
            children: state.namazList.take(7).map((e) => ListTile(title: Text(e.toString()))).toList()
          )
        ),
        DropdownButtonFormField<String>(
          key: const Key("namaz_sehir_dropdown"),
          initialValue: state.sehir,
          items: const ["Istanbul", "Ankara", "Izmir", "Bursa", "Antalya"]
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              state.updateSehir(value);
            }
          }
        )
      ]
    );
  }
}
