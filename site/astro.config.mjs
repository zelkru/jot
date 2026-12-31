import sitemap from "@astrojs/sitemap";
import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://jot.euxora.net",
  integrations: [sitemap()],
});
