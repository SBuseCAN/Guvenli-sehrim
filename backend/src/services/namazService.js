import { config } from "../config.js";
import { cache, cacheKeys, cacheTtl } from "../utils/cache.js";
import { createHttpClient, nowIso } from "../utils/http.js";

const http = createHttpClient(config.timeout.namaz);

export const getPrayerTimes = async (city = "Istanbul") => {
  const safeCity = city.trim() || "Istanbul";
  const key = cacheKeys.namaz(safeCity);
  const cached = cache.get(key);
  if (cached) return { ...cached, cache: true };

  const now = new Date();
  const response = await http.get("https://api.aladhan.com/v1/calendarByCity", {
    params: {
      city: safeCity,
      country: "Turkey",
      method: 13,
      month: now.getMonth() + 1,
      year: now.getFullYear()
    }
  });

  const rows = Array.isArray(response.data?.data)
    ? response.data.data.slice(0, 7).map((day) => ({
        tarih: day?.date?.gregorian?.date,
        imsak: String(day?.timings?.Fajr ?? "").split(" ")[0],
        gunes: String(day?.timings?.Sunrise ?? "").split(" ")[0],
        ogle: String(day?.timings?.Dhuhr ?? "").split(" ")[0],
        ikindi: String(day?.timings?.Asr ?? "").split(" ")[0],
        aksam: String(day?.timings?.Maghrib ?? "").split(" ")[0],
        yatsi: String(day?.timings?.Isha ?? "").split(" ")[0]
      }))
    : [];
  const payload = {
    kaynak: "AlAdhan",
    sehir: safeCity,
    guncellendi: nowIso(),
    toplam: rows.length,
    liste: rows
  };

  cache.set(key, payload, cacheTtl.namaz);
  return { ...payload, cache: false };
};
