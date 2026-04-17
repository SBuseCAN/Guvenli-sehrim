import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/app_state.dart";
import "../../widgets/info_card.dart";

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final namaz = state.namazOzeti;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        InfoCard(
          cardKey: const Key("dashboard_deprem_card"),
          title: "Deprem",
          value: state.depremList.isEmpty ? "-" : state.depremList.first.buyukluk.toStringAsFixed(1),
          subtitle: state.depremList.isEmpty ? "Veri yok" : state.depremList.first.yer
        ),
        InfoCard(
          cardKey: const Key("dashboard_hava_card"),
          title: "Hava",
          value: state.hava == null ? "-" : "${state.hava!.sicaklik.toStringAsFixed(1)} C",
          subtitle: state.hava?.hadise ?? "Veri yok"
        ),
        InfoCard(
          cardKey: const Key("dashboard_aqi_card"),
          title: "AQI",
          value: state.aqiList.isEmpty ? "-" : state.aqiList.first.deger.toString(),
          subtitle: state.aqiList.isEmpty ? "Veri yok" : state.aqiList.first.kategori
        ),
        InfoCard(
          cardKey: const Key("dashboard_namaz_card"),
          title: "Namaz",
          value: namaz.saat,
          subtitle: "${namaz.isim} - kalan ${namaz.kalan}"
        ),
        InfoCard(
          cardKey: const Key("dashboard_doviz_card"),
          title: "Doviz",
          value: state.dovizList.isEmpty ? "-" : state.dovizList.first.kod,
          subtitle: state.dovizList.isEmpty ? "Veri yok" : "Satis: ${state.dovizList.first.satis ?? '-'}"
        ),
        Card(
          key: const Key("dashboard_konum_text"),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text("Konum/GPS: ${state.gpsText}")
          )
        )
      ]
    );
  }
}
