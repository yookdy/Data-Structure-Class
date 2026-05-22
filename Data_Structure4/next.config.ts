import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  allowedDevOrigins: [
    "localhost",
    "127.0.0.1",
    "172.16.7.47",
    "*.local",
    "yugdoyeon-ui-MacBookPro.local",
  ],
};

export default nextConfig;
