import cron from "node-cron";

import { getEarthquakes } from "../services/afadService.js";
import { getAqi } from "../services/ibbAqiService.js";
import { getWeather } from "../services/mgmService.js";
import { getPrayerTimes } from "../services/namazService.js";
import { getRates } from "../services/tcmbService.js";

const runSafe = async (name, fn) => {
  try {
    await fn();
    // eslint-disable-next-line no-console
    console.log(`[cron] ${name} refreshed`);
  } catch (error) {
    // eslint-disable-next-line no-console
    console.error(`[cron] ${name} failed:`, error.message);
  }
};

export const startCronJobs = () => {
  cron.schedule("*/2 * * * *", () => runSafe("deprem", () => getEarthquakes()));
  cron.schedule("*/15 * * * *", () => runSafe("hava", () => getWeather("Istanbul")));
  cron.schedule("*/15 * * * *", () => runSafe("kalite", () => getAqi("all")));
  cron.schedule("0 * * * *", () => runSafe("namaz", () => getPrayerTimes("Istanbul")));
  cron.schedule("0 * * * *", () => runSafe("doviz", () => getRates()));
};
