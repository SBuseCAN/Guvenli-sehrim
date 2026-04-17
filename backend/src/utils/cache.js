import NodeCache from "node-cache";

import { config } from "../config.js";

export const cache = new NodeCache({ stdTTL: 60, checkperiod: 30, useClones: false });

export const cacheKeys = {
  deprem: "deprem:all",
  hava: (city) => `hava:${city.toLowerCase()}`,
  kalite: (station) => `kalite:${station.toLowerCase()}`,
  namaz: (city) => `namaz:${city.toLowerCase()}`,
  doviz: "doviz:all"
};

export const cacheTtl = config.ttl;
