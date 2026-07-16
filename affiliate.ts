import type { ProductDetail } from "@/types/catalog";

const AMAZON_TAG = process.env.AMAZON_ASSOCIATE_TAG || "homemdefibra-20";
const BLACK_BEAR_STORE_URL = process.env.BLACK_BEAR_STORE_URL || "https://example.com/black-bear";

function withTracking(url: URL, offerId: string, productSlug: string) {
  url.searchParams.set("utm_source", "homemdefibra");
  url.searchParams.set("utm_medium", "affiliate");
  url.searchParams.set("utm_campaign", productSlug);
  url.searchParams.set("utm_content", offerId);
  return url.toString();
}

export function buildDemoAffiliateUrl(product: ProductDetail, offerId: string) {
  const offer = product.offers.find((item) => item.id === offerId);
  const retailer = offer?.retailer ?? product.retailerName;
  const query = encodeURIComponent(`${product.brandName} ${product.model ?? product.name}`);

  if (/amazon/i.test(retailer)) {
    const url = new URL(`https://www.amazon.com.br/s?k=${query}`);
    url.searchParams.set("tag", AMAZON_TAG);
    return withTracking(url, offerId, product.slug);
  }

  if (/mercado livre/i.test(retailer)) {
    const url = new URL(`https://lista.mercadolivre.com.br/${encodeURIComponent(product.name)}`);
    return withTracking(url, offerId, product.slug);
  }

  if (/magalu/i.test(retailer)) {
    const url = new URL(`https://www.magazineluiza.com.br/busca/${encodeURIComponent(product.name)}/`);
    return withTracking(url, offerId, product.slug);
  }

  if (/shopee/i.test(retailer)) {
    const url = new URL(`https://shopee.com.br/search?keyword=${query}`);
    return withTracking(url, offerId, product.slug);
  }

  if (/black bear/i.test(retailer)) {
    const url = new URL(BLACK_BEAR_STORE_URL);
    url.searchParams.set("product", product.slug);
    return withTracking(url, offerId, product.slug);
  }

  return withTracking(new URL("https://example.com/oferta"), offerId, product.slug);
}

export function appendConfiguredTracking(destination: string, trackingParameter?: string | null) {
  if (!trackingParameter) return destination;
  const url = new URL(destination);
  const normalized = trackingParameter.replace(/^[?&]/, "");
  const [key, ...valueParts] = normalized.split("=");
  if (key && valueParts.length && !url.searchParams.has(key)) {
    url.searchParams.set(key, valueParts.join("="));
  }
  return url.toString();
}

export function appendAmazonTagIfNeeded(destination: string, retailerName?: string | null) {
  const url = new URL(destination);
  if (/amazon/i.test(retailerName ?? "") && !url.searchParams.has("tag")) {
    url.searchParams.set("tag", AMAZON_TAG);
  }
  return url.toString();
}

export function isAllowedOutboundUrl(value: string) {
  try {
    const url = new URL(value);
    if (!["http:", "https:"].includes(url.protocol)) return false;
    return !["localhost", "127.0.0.1", "0.0.0.0"].includes(url.hostname);
  } catch {
    return false;
  }
}
