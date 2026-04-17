import { parseStringPromise } from "xml2js";

import { config } from "../config.js";
import { cache, cacheKeys, cacheTtl } from "../utils/cache.js";
import { createHttpClient, nowIso } from "../utils/http.js";

const TCMB_ENDPOINT = "https://www.tcmb.gov.tr/kurlar/today.xml";
const http = createHttpClient(config.timeout.tcmb);

const parseRate = (value) => {
  const n = Number.parseFloat(String(value ?? "").replace(",", "."));
  return Number.isFinite(n) ? n : null;
};

export const getRates = async () => {
  const cached = cache.get(cacheKeys.doviz);
  if (cached) return { ...cached, cache: true };

  const response = await http.get(TCMB_ENDPOINT);
  const parsed = await parseStringPromise(response.data);
  const currencies = parsed?.Tarih_Date?.Currency ?? [];

  const wanted = new Set(["USD", "EUR", "GBP", "CHF", "XAU"]);
  const list = currencies
    .filter((c) => wanted.has(c.$?.Kod))
    .map((c) => ({
      kod: c.$?.Kod,
      isim: c.Isim?.[0] ?? c.CurrencyName?.[0] ?? c.$?.Kod,
      alis: parseRate(c.ForexBuying?.[0]),
      satis: parseRate(c.ForexSelling?.[0])
    }));

  const payload = {
    kaynak: "TCMB",
    guncellendi: nowIso(),
    liste: list
  };

  cache.set(cacheKeys.doviz, payload, cacheTtl.doviz);
  return { ...payload, cache: false };
};
