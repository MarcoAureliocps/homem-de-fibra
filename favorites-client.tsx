"use client";
import { ProductGrid } from "@/components/catalog/product-grid";
import { products } from "@/data/demo";
import { useFavoriteIds } from "@/lib/favorites-store";
export function FavoritesClient() { const ids = useFavoriteIds(); return <ProductGrid products={products.filter((product) => ids.includes(product.productId))} />; }
