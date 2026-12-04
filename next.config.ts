import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // CV uploads are sent through a Server Action; the default 1MB is too small.
  experimental: {
    serverActions: {
      bodySizeLimit: "8mb",
    },
  },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
