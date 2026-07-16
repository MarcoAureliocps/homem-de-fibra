import { categories as demoCategories, editorialContent, products as demoProducts } from "@/data/demo";
import { createPublicSupabaseClient } from "@/lib/supabase/public";
import type { Category, EditorialContent, ProductCardData, ProductDetail } from "@/types/catalog";

function numberValue(value: unknown, fallback = 0) {
  if (typeof value === "number") return value;
  if (typeof value === "string") return Number(value) || fallback;
  return fallback;
}

export async function getProductCards(): Promise<ProductCardData[]> {
  const supabase = createPublicSupabaseClient();
  if (!supabase) return demoProducts;

  const { data, error } = await supabase
    .from("product_cards_view")
    .select("*")
    .order("fiber_score", { ascending: false, nullsFirst: false });

  if (error || !data?.length) {
    console.warn("Using demo catalog:", error?.message);
    return demoProducts;
  }

  return data.map((item) => ({
    productId: item.product_id,
    name: item.name,
    slug: item.slug,
    model: item.model ?? undefined,
    shortDescription: item.short_description ?? "Produto selecionado pelo Homem de Fibra.",
    categoryName: item.category_name ?? "Selecionados",
    categorySlug: item.category_slug ?? "selecionados",
    brandName: item.brand_name ?? "Marca selecionada",
    imageUrl: item.image_url ?? "/products/placeholder.svg",
    fiberScore: numberValue(item.fiber_score),
    offerId: item.offer_id ?? item.product_id,
    retailerName: item.retailer_name ?? "Loja parceira",
    currentPriceCents: numberValue(item.current_price_cents),
    previousPriceCents: item.previous_price_cents ? numberValue(item.previous_price_cents) : undefined,
    shippingPriceCents: item.shipping_price_cents ? numberValue(item.shipping_price_cents) : undefined,
    discountPercentage: item.discount_percentage ? numberValue(item.discount_percentage) : undefined,
    verifiedAt: item.verified_at ?? new Date().toISOString(),
  }));
}

export async function getCategories(): Promise<Category[]> {
  const supabase = createPublicSupabaseClient();
  if (!supabase) return demoCategories;

  const { data, error } = await supabase
    .from("categories")
    .select("id,name,slug,description,image_url,icon_name")
    .is("parent_id", null)
    .eq("active", true)
    .order("position");

  if (error || !data?.length) return demoCategories;
  return data.map((item) => ({
    id: item.id,
    name: item.name,
    slug: item.slug,
    description: item.description ?? "Produtos selecionados com critério.",
    icon: item.icon_name ?? "Package",
    image: item.image_url ?? `/categories/${item.slug}.svg`,
  }));
}

export async function getProductBySlug(slug: string): Promise<ProductDetail | null> {
  const demo = demoProducts.find((product) => product.slug === slug);
  const supabase = createPublicSupabaseClient();
  if (!supabase) return demo ?? null;

  const { data: card } = await supabase
    .from("product_cards_view")
    .select("*")
    .eq("slug", slug)
    .maybeSingle();

  if (!card) return demo ?? null;

  const { data: product } = await supabase
    .from("products")
    .select("id,full_description,verdict,recommended_for,not_recommended_for")
    .eq("id", card.product_id)
    .maybeSingle();

  const { data: offers } = await supabase
    .from("offers")
    .select("id,current_price_cents,shipping_price_cents,verified_at,retailers(name)")
    .eq("product_id", card.product_id)
    .eq("status", "active")
    .order("current_price_cents");

  return {
    ...(demo ?? {
      productId: card.product_id,
      name: card.name,
      slug: card.slug,
      model: card.model ?? undefined,
      shortDescription: card.short_description ?? "Produto selecionado pelo Homem de Fibra.",
      categoryName: card.category_name ?? "Selecionados",
      categorySlug: card.category_slug ?? "selecionados",
      brandName: card.brand_name ?? "Marca selecionada",
      imageUrl: card.image_url ?? "/products/placeholder.svg",
      fiberScore: numberValue(card.fiber_score),
      offerId: card.offer_id ?? card.product_id,
      retailerName: card.retailer_name ?? "Loja parceira",
      currentPriceCents: numberValue(card.current_price_cents),
      previousPriceCents: card.previous_price_cents ? numberValue(card.previous_price_cents) : undefined,
      shippingPriceCents: card.shipping_price_cents ? numberValue(card.shipping_price_cents) : undefined,
      discountPercentage: card.discount_percentage ? numberValue(card.discount_percentage) : undefined,
      verifiedAt: card.verified_at ?? new Date().toISOString(),
      fullDescription: product?.full_description ?? "",
      verdict: product?.verdict ?? "Avaliação editorial em preparação.",
      recommendedFor: product?.recommended_for ?? [],
      notRecommendedFor: product?.not_recommended_for ?? [],
      strengths: [], attentionPoints: [], specifications: [], scores: [], offers: [],
    }),
    fullDescription: product?.full_description ?? demo?.fullDescription ?? "",
    verdict: product?.verdict ?? demo?.verdict ?? "Avaliação editorial em preparação.",
    recommendedFor: product?.recommended_for ?? demo?.recommendedFor ?? [],
    notRecommendedFor: product?.not_recommended_for ?? demo?.notRecommendedFor ?? [],
    offers: offers?.map((offer) => ({
      id: offer.id,
      retailer: Array.isArray(offer.retailers) ? offer.retailers[0]?.name ?? "Loja parceira" : (offer.retailers as { name?: string } | null)?.name ?? "Loja parceira",
      priceCents: numberValue(offer.current_price_cents),
      shippingCents: offer.shipping_price_cents ? numberValue(offer.shipping_price_cents) : undefined,
      verifiedAt: offer.verified_at ?? new Date().toISOString(),
    })) ?? demo?.offers ?? [],
  };
}

export async function getProductsByCategory(slug: string) {
  const cards = await getProductCards();
  return cards.filter((item) => item.categorySlug === slug || slug === "todos");
}

export async function searchCatalog(query: string) {
  const normalized = query.trim().toLocaleLowerCase("pt-BR");
  if (!normalized) return [];

  const supabase = createPublicSupabaseClient();
  if (supabase) {
    const { data } = await supabase.rpc("search_products", {
      search_query: normalized,
      result_limit: 24,
    });
    if (data?.length) {
      const cards = await getProductCards();
      const ids = new Set(data.map((item: { product_id: string }) => item.product_id));
      return cards.filter((item) => ids.has(item.productId));
    }
  }

  return demoProducts.filter((product) =>
    [product.name, product.brandName, product.categoryName, product.shortDescription]
      .join(" ")
      .toLocaleLowerCase("pt-BR")
      .includes(normalized),
  );
}

export async function getEditorialContent(): Promise<EditorialContent[]> {
  return editorialContent;
}
