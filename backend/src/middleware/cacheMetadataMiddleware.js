export const cacheMetadataMiddleware = (_req, res, next) => {
  const originalJson = res.json.bind(res);

  res.json = (body) => {
    if (body && typeof body === "object" && !Array.isArray(body)) {
      const enriched = {
        ...body,
        sunucuZamani: new Date().toISOString()
      };

      if (Object.prototype.hasOwnProperty.call(body, "cache")) {
        enriched.cacheDurumu = body.cache ? "cache" : "live";
      }

      return originalJson(enriched);
    }

    return originalJson(body);
  };

  next();
};
