import { config } from "../config.js";
import { cache, cacheKeys, cacheTtl } from "../utils/cache.js";
import { createHttpClient, nowIso } from "../utils/http.js";

const AFAD_ENDPOINT = "https://deprem.afad.gov.tr/apiv2/event/filter";
const http = createHttpClient(config.timeout.afad);

export const getEarthquakes = async () => {
  const cached = cache.get(cacheKeys.deprem);
  if (cached) return { ...cached, cache: true };

  const end = new Date();
  const start = new Date(end.getTime() - 1000 * 60 * 60 * 24);
  const response = await http.get(AFAD_ENDPOINT, {
    params: {
      start: start.toISOString().slice(0, 19),
      end: end.toISOString().slice(0, 19),
      minmag: 0,
      maxmag: 10,
      limit: 100,
      sort: "date",
      orderby: "desc"
    }
  });

  const list = Array.isArray(response.data) ? response.data : [];
  const mapped = list.map((item) => ({
    id: `${item.eventID ?? item.id ?? item.date}_${item.latitude}_${item.longitude}`,
    buyukluk: Number(item.magnitude ?? item.ml ?? 0),
    il: item.city ?? item.province ?? item.location ?? "Bilinmiyor",
    yer: item.location ?? item.other ?? "Bilinmiyor",
    enlem: Number(item.latitude ?? 0),
    boylam: Number(item.longitude ?? 0),
    zaman: item.date ?? item.originDate ?? nowIso()
  }));

  const payload = {
    kaynak: "AFAD",
    guncellendi: nowIso(),
    toplam: mapped.length,
    liste: mapped
  };

  cache.set(cacheKeys.deprem, payload, cacheTtl.deprem);
  return { ...payload, cache: false };
};
