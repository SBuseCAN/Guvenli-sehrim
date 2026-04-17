import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";

class HavaPage extends StatelessWidget {
  const HavaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        DropdownButtonFormField<String>(
          key: const Key("hava_sehir_dropdown"),
          initialValue: state.sehir,
          items: const ["Istanbul", "Ankara", "Izmir", "Bursa", "Antalya"]
              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              state.updateSehir(value);
            }
          }
        ),
        const SizedBox(height: 12),
        ListTile(key: const Key("hava_sicaklik"), title: const Text("Sicaklik"), trailing: Text("${state.hava?.sicaklik ?? '-'}")),
        ListTile(key: const Key("hava_nem"), title: const Text("Nem"), trailing: Text("${state.hava?.nem ?? '-'}")),
        ListTile(key: const Key("hava_ruzgar"), title: const Text("Ruzgar"), trailing: Text("${state.hava?.ruzgar ?? '-'}")),
        ListTile(key: const Key("hava_hissedilen"), title: const Text("Hissedilen"), trailing: Text("${state.hava?.hissedilen ?? '-'}")),
        ListTile(key: const Key("hava_hadise"), title: const Text("Hadise"), trailing: Text(state.hava?.hadise ?? "-")),
        ListTile(key: const Key("hava_favori"), title: const Text("Favori sehir"), trailing: Text(state.sehir)),
        ListTile(key: const Key("hava_gps"), title: const Text("GPS"), trailing: Text(state.gpsText)),
        Card(
          key: const Key("hava_saatlik_liste"),
          child: Column(
            children: state.saatlikHavaListesi
                .map((e) => ListTile(dense: true, title: Text(e)))
                .toList(growable: false)
          )
        ),
        Card(
          key: const Key("hava_5gun_liste"),
          child: SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: state.besGunlukHavaListesi
                  .map(
                    (e) => Container(
                      width: 150,
                      margin: const EdgeInsets.all(8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(10)
                      ),
                      child: Center(child: Text(e, textAlign: TextAlign.center))
                    )
                  )
                  .toList(growable: false)
            )
          )
        )
      ]
    );
  }
}
