import { config } from "../config.js";
import { cache, cacheKeys, cacheTtl } from "../utils/cache.js";
import { createHttpClient, nowIso } from "../utils/http.js";

const IBB_ENDPOINT = "https://api.ibb.gov.tr/havakalitesi/OpenDataPortalHandler?ServiceType=AirQuality&SubType=CurrentAQI";
const http = createHttpClient(config.timeout.ibb);

const aqiCategory = (aqi) => {
  if (aqi <= 50) return "Iyi";
  if (aqi <= 100) return "Orta";
  if (aqi <= 150) return "Hassas";
  if (aqi <= 200) return "Sagliksiz";
  if (aqi <= 300) return "Cok Sagliksiz";
  return "Tehlikeli";
};

export const getAqi = async (station = "all") => {
  const safeStation = station.trim() || "all";
  const key = cacheKeys.kalite(safeStation);
  const cached = cache.get(key);
  if (cached) return { ...cached, cache: true };

  const response = await http.get(IBB_ENDPOINT);
  const rows = Array.isArray(response.data) ? response.data : [];

  const list = rows.map((item) => {
    const value = Number(item.AQI ?? item.aqi ?? 0);
    return {
      istasyon: item.Istasyon ?? item.Station ?? item.istasyon ?? "Bilinmiyor",
      deger: value,
      kategori: aqiCategory(value),
      tarih: item.Tarih ?? item.Date ?? nowIso(),
      enlem: Number(item.Enlem ?? item.Latitude ?? 0),
      boylam: Number(item.Boylam ?? item.Longitude ?? 0)
    };
  });

  const filtered =
    safeStation.toLowerCase() === "all"
      ? list
      : list.filter((row) => row.istasyon.toLowerCase().includes(safeStation.toLowerCase()));

  const payload = {
    kaynak: "IBB",
    guncellendi: nowIso(),
    toplam: filtered.length,
    liste: filtered
  };

  cache.set(key, payload, cacheTtl.kalite);
  return { ...payload, cache: false };
};
