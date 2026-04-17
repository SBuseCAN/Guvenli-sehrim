import { Router } from "express";

import { getEarthquakes } from "../services/afadService.js";
import { getAqi } from "../services/ibbAqiService.js";
import { getWeather } from "../services/mgmService.js";
import { getPrayerTimes } from "../services/namazService.js";
import { getRates } from "../services/tcmbService.js";

export const apiRouter = Router();

apiRouter.get("/sistem", (_req, res) => {
  res.json({
    ad: "guvenli-sehrim-backend",
    durum: "ok",
    zaman: new Date().toISOString()
  });
});

apiRouter.get("/deprem", async (_req, res, next) => {
  try {
    const data = await getEarthquakes();
    res.json(data);
  } catch (error) {
    next(error);
  }
});

apiRouter.get("/hava", async (req, res, next) => {
  try {
    const data = await getWeather(String(req.query.sehir ?? "Istanbul"));
    res.json(data);
  } catch (error) {
    next(error);
  }
});

apiRouter.get("/kalite", async (req, res, next) => {
  try {
    const data = await getAqi(String(req.query.istasyon ?? "all"));
    res.json(data);
  } catch (error) {
    next(error);
  }
});

apiRouter.get("/namaz", async (req, res, next) => {
  try {
    const data = await getPrayerTimes(String(req.query.sehir ?? "Istanbul"));
    res.json(data);
  } catch (error) {
    next(error);
  }
});

apiRouter.get("/doviz", async (_req, res, next) => {
  try {
    const data = await getRates();
    res.json(data);
  } catch (error) {
    next(error);
  }
});
