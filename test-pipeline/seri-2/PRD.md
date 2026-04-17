# PRD - Seri 2: Guvenli Sehrim

## Hedef
Turkiye vatandasina, cevre guvenligi ve gunluk yasam icin kritik 5 resmi veri kaynagini tek mobil deneyimde sunmak.

## Ozellikler
1. Dashboard: deprem, hava, AQI, namaz, doviz ozet kartlari + konum metni + refresh
2. Deprem: AFAD son olaylar listesi
3. Hava: MGM anlik veri + sehir secimi
4. AQI: IBB anlik hava kalitesi listesi ve kategori
5. Namaz: secili sehir icin 7 gunluk vakit verisi
6. Doviz: TCMB USD/EUR/GBP/CHF
7. Ayarlar: tema, bildirim switchleri, esik slider, yenileme secimi, cache temizleme

## Teknik Kisitlar
- Backend: Node.js 20 + Express + axios + node-cache + node-cron + xml2js
- Mobil: Flutter + Provider + Hive
- Proxy endpointleri: /deprem /hava /kalite /namaz /doviz /sistem
- Offline davranis: API hatasinda son cache verisini kullan

## Basari Kriterleri
- Tum endpointler 200 donebilmeli (upstream hata durumunda anlamli JSON hata)
- Mobilde 7 sekme navigasyonu key ile testlenebilir olmali
- Dashboard kartlari ve nav key'leri sabit isimlendirme ile tanimli olmali
