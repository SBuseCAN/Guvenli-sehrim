import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";

class DovizPage extends StatelessWidget {
  const DovizPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final row in state.dovizList)
          ListTile(
            key: Key("doviz_${row.kod.toLowerCase()}"),
            title: Text(row.kod),
            subtitle: Text(
              row.alis != null && row.satis != null
                  ? "${row.isim}  (Fark: ${(row.satis! - row.alis!).toStringAsFixed(4)})"
                  : row.isim
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("${row.alis ?? '-'} / ${row.satis ?? '-'}"),
                IconButton(
                  key: row.kod.toUpperCase() == "USD" ? const Key("doviz_favori_buton") : null,
                  tooltip: "Favoriye ekle",
                  onPressed: () => state.toggleFavoriDoviz(row.kod),
                  icon: Icon(
                    state.favoriDovizler.contains(row.kod.toUpperCase()) ? Icons.star : Icons.star_border
                  )
                )
              ]
            )
          ),
        const ListTile(key: Key("doviz_liste"), title: Text("Kur listesi")),
        ListTile(
          key: const Key("doviz_altin"),
          title: const Text("Altin (XAU)"),
          subtitle: Text(
            state.altin == null ? "Veri su an yok" : "${state.altin!.alis ?? '-'} / ${state.altin!.satis ?? '-'}"
          )
        )
      ]
    );
  }
}
