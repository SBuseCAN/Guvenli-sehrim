import cors from "cors";
import express from "express";
import helmet from "helmet";
import morgan from "morgan";

import { cacheMetadataMiddleware } from "./middleware/cacheMetadataMiddleware.js";
import { apiRouter } from "./routes/apiRoutes.js";

export const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json());
app.use(morgan("dev"));
app.use(cacheMetadataMiddleware);

app.get("/", (_req, res) => {
  res.json({ message: "Guvenli Sehrim API" });
});

app.use("/api", apiRouter);

app.use((err, _req, res, _next) => {
  const status = err.response?.status ?? 500;
  const detail = err.response?.data ?? err.message;
  res.status(status).json({
    hata: "Beklenmeyen hata",
    detay: detail
  });
});
