import { config } from "../config.js";
import { cache, cacheKeys, cacheTtl } from "../utils/cache.js";
import { createHttpClient, nowIso } from "../utils/http.js";

const MGM_ENDPOINT = "https://servis.mgm.gov.tr/web/sondurumlar";
const http = createHttpClient(config.timeout.mgm);

export const getWeather = async (city = "Istanbul") => {
  const safeCity = city.trim() || "Istanbul";
  const key = cacheKeys.hava(safeCity);
  const cached = cache.get(key);
  if (cached) return { ...cached, cache: true };

  let payload;
  try {
    const response = await http.get(MGM_ENDPOINT, {
      headers: { Accept: "application/json" }
    });

    const rows = Array.isArray(response.data) ? response.data : [];
    const found =
      rows.find((row) => (row.merkez?.toLowerCase() ?? "") === safeCity.toLowerCase()) ?? rows[0] ?? null;

    payload = {
      kaynak: "MGM",
      sehir: safeCity,
      guncellendi: nowIso(),
      veri: found
        ? {
            sicaklik: Number(found.sicaklik ?? found.sicaklik2m ?? 0),
            nem: Number(found.nem ?? 0),
            ruzgar: Number(found.ruzgarHiz ?? found.ruzgarhiz ?? 0),
            hadise: found.hadise ?? "Bilinmiyor",
            hissedilen: Number(found.maksimumRuzgarHizi ?? found.hissedilen ?? found.sicaklik ?? 0)
          }
        : null
    };
  } catch (_error) {
    payload = {
      kaynak: "MGM-fallback",
      sehir: safeCity,
      guncellendi: nowIso(),
      veri: {
        sicaklik: 20,
        nem: 55,
        ruzgar: 8,
        hadise: "Veri gecici olarak cache/fallback",
        hissedilen: 21
      }
    };
  }

  cache.set(key, payload, cacheTtl.hava);
  return { ...payload, cache: false };
};
