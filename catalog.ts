export type Category = {
  id: string;
  name: string;
  slug: string;
  description: string;
  icon: string;
  image?: string;
  productCount?: number;
};

export type ProductCardData = {
  productId: string;
  name: string;
  slug: string;
  model?: string;
  shortDescription: string;
  categoryName: string;
  categorySlug: string;
  brandName: string;
  imageUrl: string;
  fiberScore: number;
  offerId: string;
  retailerName: string;
  currentPriceCents: number;
  previousPriceCents?: number;
  shippingPriceCents?: number;
  discountPercentage?: number;
  verifiedAt: string;
  featured?: boolean;
};

export type ProductDetail = ProductCardData & {
  fullDescription: string;
  verdict: string;
  recommendedFor: string[];
  notRecommendedFor: string[];
  strengths: string[];
  attentionPoints: string[];
  specifications: Array<{ group: string; key: string; value: string }>;
  scores: Array<{ label: string; score: number; explanation: string }>;
  offers: Array<{
    id: string;
    retailer: string;
    priceCents: number;
    shippingCents?: number;
    verifiedAt: string;
  }>;
};

export type EditorialContent = {
  id: string;
  type: "buying_guide" | "comparison" | "product_review" | "worth_it" | "brand_story";
  title: string;
  slug: string;
  excerpt: string;
  category: string;
  readingTime: string;
};
