import { createHash, randomUUID } from "node:crypto";
import { NextRequest, NextResponse } from "next/server";
import { products } from "@/data/demo";
import { appendAmazonTagIfNeeded, appendConfiguredTracking, buildDemoAffiliateUrl, isAllowedOutboundUrl } from "@/lib/affiliate";
import { createAdminSupabaseClient } from "@/lib/supabase/server";

function detectDevice(userAgent: string) {
  if (/tablet|ipad/i.test(userAgent)) return "tablet";
  if (/mobile|android|iphone/i.test(userAgent)) return "mobile";
  return "desktop";
}

export async function GET(request: NextRequest, { params }: { params: Promise<{ offerId: string }> }) {
  const { offerId } = await params;
  const fallbackSlug = request.nextUrl.searchParams.get("product");
  const sourcePage = request.nextUrl.searchParams.get("source") ?? "unknown";
  const campaign = request.nextUrl.searchParams.get("campaign") ?? "organic";
  const userAgent = request.headers.get("user-agent") ?? "unknown";
  const sessionId = request.cookies.get("hdf_session")?.value ?? randomUUID();
  const sessionHash = createHash("sha256").update(sessionId).digest("hex");
  const admin = createAdminSupabaseClient();

  if (admin) {
    const { data } = await admin
      .from("offers")
      .select("id,product_id,retailer_id,destination_url,affiliate_url,status,expires_at,retailers(name),affiliate_programs(tracking_parameter)")
      .eq("id", offerId)
      .maybeSingle();

    if (data && data.status === "active" && (!data.expires_at || new Date(data.expires_at) > new Date())) {
      const retailerName = Array.isArray(data.retailers)
        ? data.retailers[0]?.name
        : (data.retailers as { name?: string } | null)?.name;
      const trackingParameter = Array.isArray(data.affiliate_programs)
        ? data.affiliate_programs[0]?.tracking_parameter
        : (data.affiliate_programs as { tracking_parameter?: string } | null)?.tracking_parameter;
      const rawDestination = data.affiliate_url || data.destination_url;
      const configuredDestination = appendConfiguredTracking(rawDestination, trackingParameter);
      const destination = appendAmazonTagIfNeeded(configuredDestination, retailerName);

      if (isAllowedOutboundUrl(destination)) {
        await admin.from("click_events").insert({
          offer_id: data.id,
          product_id: data.product_id,
          retailer_id: data.retailer_id,
          session_hash: sessionHash,
          source_page: sourcePage,
          campaign,
          device_type: detectDevice(userAgent),
        });

        const response = NextResponse.redirect(destination, 307);
        if (!request.cookies.has("hdf_session")) {
          response.cookies.set("hdf_session", sessionId, {
            httpOnly: true,
            sameSite: "lax",
            secure: process.env.NODE_ENV === "production",
            maxAge: 60 * 60 * 24 * 365,
            path: "/",
          });
        }
        return response;
      }
    }
  }

  const demo = products.find((product) => product.offerId === offerId || product.offers.some((offer) => offer.id === offerId));
  if (demo) {
    const response = NextResponse.redirect(buildDemoAffiliateUrl(demo, offerId), 307);
    if (!request.cookies.has("hdf_session")) {
      response.cookies.set("hdf_session", sessionId, {
        httpOnly: true,
        sameSite: "lax",
        secure: process.env.NODE_ENV === "production",
        maxAge: 60 * 60 * 24 * 365,
        path: "/",
      });
    }
    return response;
  }

  return NextResponse.redirect(
    new URL(`/produto/${fallbackSlug ?? "parafusadeira-bosch-gsr-120-li"}?oferta=indisponivel`, request.url),
  );
}
