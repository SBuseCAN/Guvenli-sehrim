import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "core/api_client.dart";
import "core/app_state.dart";
import "core/local_store.dart";
import "features/aqi/aqi_page.dart";
import "features/ayarlar/ayarlar_page.dart";
import "features/dashboard/dashboard_page.dart";
import "features/deprem/deprem_page.dart";
import "features/doviz/doviz_page.dart";
import "features/hava/hava_page.dart";
import "features/namaz/namaz_page.dart";
import "repositories/index.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = LocalStore();
  await store.init();

  final api = ApiClient();
  final appState = AppState(
    depremRepository: DepremRepository(api, store),
    havaRepository: HavaRepository(api, store),
    aqiRepository: AqiRepository(api, store),
    namazRepository: NamazRepository(api, store),
    dovizRepository: DovizRepository(api, store),
    localStore: store
  );

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const GuvenliSehirimApp()
    )
  );
}

class GuvenliSehirimApp extends StatelessWidget {
  const GuvenliSehirimApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<AppState>().darkTheme;
    return MaterialApp(
      title: "Guvenli Sehrim",
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData.dark(useMaterial3: true),
      home: const MainScaffold()
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().refreshAll();
    });
  }

  final _pages = const [
    DashboardPage(),
    DepremPage(),
    HavaPage(),
    AqiPage(),
    NamazPage(),
    DovizPage(),
    AyarlarPage()
  ];

  final _titles = const ["Dashboard", "Deprem", "Hava", "AQI", "Namaz", "Doviz", "Ayarlar"];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text("Guvenli Sehrim - ${_titles[_index]}"),
        actions: [
          IconButton(
            key: const Key("dashboard_refresh"),
            onPressed: state.refreshAll,
            icon: state.isLoading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2)
                  )
                : const Icon(Icons.refresh)
          )
        ]
      ),
      body: Column(
        children: [
          if (state.hasOfflineData || state.lastError != null)
            MaterialBanner(
              key: const Key("dashboard_offline_banner"),
              content: Text("${state.lastError ?? "Offline/cache veri gosteriliyor."} Son guncelleme: ${state.sonGuncellemeText}"),
              leading: const Icon(Icons.cloud_off),
              actions: [
                TextButton(onPressed: state.refreshAll, child: const Text("Yenile"))
              ]
            ),
          Expanded(
            child: RefreshIndicator(onRefresh: state.refreshAll, child: _pages[_index])
          )
        ]
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(key: Key("nav_dashboard"), icon: Icon(Icons.dashboard), label: "Dashboard"),
          NavigationDestination(key: Key("nav_deprem"), icon: Icon(Icons.warning_amber), label: "Deprem"),
          NavigationDestination(key: Key("nav_hava"), icon: Icon(Icons.cloud), label: "Hava"),
          NavigationDestination(key: Key("nav_aqi"), icon: Icon(Icons.air), label: "AQI"),
          NavigationDestination(key: Key("nav_namaz"), icon: Icon(Icons.mosque), label: "Namaz"),
          NavigationDestination(key: Key("nav_doviz"), icon: Icon(Icons.currency_exchange), label: "Doviz"),
          NavigationDestination(key: Key("nav_ayarlar"), icon: Icon(Icons.settings), label: "Ayarlar")
        ]
      )
    );
  }
}
