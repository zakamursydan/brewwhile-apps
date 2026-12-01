import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY")!;
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const geminiKey = Deno.env.get("GEMINI_API_KEY");

    if (!geminiKey) {
      return new Response(JSON.stringify({ error: "GEMINI_API_KEY belum diset" }), {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Verifikasi user dari JWT
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user }, error: userErr } = await userClient.auth.getUser();
    if (userErr || !user) {
      return new Response(JSON.stringify({ error: "Invalid session" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const adminClient = createClient(supabaseUrl, serviceKey, { db: { schema: "development" } });
    const { imageBase64, mimeType = "image/jpeg", grinder = "Timemore C2", dripper = "V60", isPartnerBatch = false } = await req.json();

    if (!imageBase64) {
      return new Response(JSON.stringify({ error: "imageBase64 wajib diisi" }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // 1. Cek status paket & kuota user (5/5 gratis per bulan)
    const { data: profile, error: profErr } = await adminClient
      .from("profiles")
      .select("subscription_tier, ai_monthly_quota_used, token_quota_remaining, is_lifetime_founder")
      .eq("id", user.id)
      .single();

    if (profErr || !profile) {
      return new Response(JSON.stringify({ error: "Profil tidak ditemukan" }), {
        status: 404,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const isUnlimited =
      isPartnerBatch ||
      profile.is_lifetime_founder ||
      ["weekly_pass", "monthly_pro", "annual_pro", "lifetime"].includes(profile.subscription_tier);

    const freeRemaining = Math.max(0, 5 - (profile.ai_monthly_quota_used ?? 0));
    const hasToken = (profile.token_quota_remaining ?? 0) > 0;

    if (!isUnlimited && freeRemaining <= 0 && !hasToken) {
      return new Response(
        JSON.stringify({
          status: "quota_exceeded",
          message: "Kuota AI gratis 5/5 bulan ini sudah habis. Upgrade ke Pro atau lanjut Input Manual gratis.",
        }),
        { status: 402, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 2. Panggil Gemini 1.5 Flash Vision
    const prompt = `Kamu adalah AI Coffee Barista ahli untuk aplikasi BrewWhile.
Baca foto kemasan kopi ini dan keluarkan JSON valid saja (tanpa markdown) dengan struktur:
{
  "confidence": 0.0-1.0,
  "bean_name": "string",
  "roastery": "string",
  "origin": "string",
  "country": "string",
  "process": "string",
  "roast_level": "Light | Medium-Light | Medium | Dark",
  "elevation_masl": number_or_null,
  "tasting_notes": ["string"],
  "recommended_clicks": number,
  "ratio": "1:15",
  "water_temp_c": number,
  "brew_method": "${dripper}",
  "grinder": "${grinder}"
}
Jika label tidak terbaca / bukan kemasan kopi, set confidence di bawah 0.5.`;

    const geminiRes = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${geminiKey}`,
      {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [
            {
              parts: [
                { text: prompt },
                { inline_data: { mime_type: mimeType, data: imageBase64 } },
              ],
            },
          ],
          generationConfig: { responseMimeType: "application/json", temperature: 0.2 },
        }),
      },
    );

    const geminiJson = await geminiRes.json();
    const rawText = geminiJson?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    const parsed = JSON.parse(rawText);

    // 3. Fallback Manual TANPA potong kuota jika confidence < 0.5
    if (!parsed || typeof parsed.confidence !== "number" || parsed.confidence < 0.5) {
      return new Response(
        JSON.stringify({
          status: "fallback_manual",
          quota_deducted: false,
          message: "Label kurang jelas, silakan lengkapi manual",
          partial: parsed ?? null,
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
      );
    }

    // 4. Potong kuota hanya saat AI sukses (dan bukan unlimited/partner)
    let quotaDeducted = false;
    if (!isUnlimited) {
      if (freeRemaining > 0) {
        await adminClient
          .from("profiles")
          .update({ ai_monthly_quota_used: (profile.ai_monthly_quota_used ?? 0) + 1 })
          .eq("id", user.id);
        quotaDeducted = true;
      } else if (hasToken) {
        await adminClient
          .from("profiles")
          .update({ token_quota_remaining: (profile.token_quota_remaining ?? 1) - 1 })
          .eq("id", user.id);
        quotaDeducted = true;
      }
    }

    return new Response(
      JSON.stringify({
        status: "ok",
        quota_deducted: quotaDeducted,
        data: parsed,
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        status: "fallback_manual",
        quota_deducted: false,
        message: "Gagal memproses foto, silakan lengkapi manual",
        detail: String(err),
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } },
    );
  }
});
