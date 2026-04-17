import { app } from "./app.js";
import { startCronJobs } from "./jobs/cronJobs.js";
import { config } from "./config.js";

app.listen(config.port, () => {
  // eslint-disable-next-line no-console
  console.log(`Backend ready on http://localhost:${config.port}`);
});

startCronJobs();
