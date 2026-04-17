import dotenv from "dotenv";

dotenv.config();

const toInt = (value, fallback) => {
  const parsed = Number.parseInt(value ?? "", 10);
  return Number.isFinite(parsed) ? parsed : fallback;
};

export const config = {
  port: toInt(process.env.PORT, 4000),
  timeout: {
    afad: toInt(process.env.AFAD_TIMEOUT_MS, 15000),
    mgm: toInt(process.env.MGM_TIMEOUT_MS, 15000),
    ibb: toInt(process.env.IBB_TIMEOUT_MS, 15000),
    namaz: toInt(process.env.NAMAZ_TIMEOUT_MS, 15000),
    tcmb: toInt(process.env.TCMB_TIMEOUT_MS, 20000)
  },
  ttl: {
    deprem: toInt(process.env.AFAD_CACHE_TTL_SEC, 300),
    hava: toInt(process.env.MGM_CACHE_TTL_SEC, 1800),
    kalite: toInt(process.env.IBB_CACHE_TTL_SEC, 900),
    namaz: toInt(process.env.NAMAZ_CACHE_TTL_SEC, 3600),
    doviz: toInt(process.env.TCMB_CACHE_TTL_SEC, 3600)
  }
};
