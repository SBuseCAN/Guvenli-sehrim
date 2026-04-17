import axios from "axios";

export const createHttpClient = (timeout) =>
  axios.create({
    timeout,
    headers: {
      "User-Agent": "guvenli-sehrim-backend/1.0"
    }
  });

export const nowIso = () => new Date().toISOString();
