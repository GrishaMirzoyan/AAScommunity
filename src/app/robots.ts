import type { MetadataRoute } from "next";

// The entire app is private. Nothing is ever indexable by search engines.
export default function robots(): MetadataRoute.Robots {
  return {
    rules: {
      userAgent: "*",
      disallow: "/",
    },
  };
}
