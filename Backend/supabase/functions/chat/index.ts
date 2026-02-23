import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const DAILY_LIMIT = 20;

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  // CORS preflight
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    // -------------------------------------------------------------------------
    // Auth
    // -------------------------------------------------------------------------
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing auth token" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
    const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY")!;

    // Client scoped to the user's JWT for auth verification
    const supabaseUser = createClient(supabaseUrl, Deno.env.get("SUPABASE_ANON_KEY")!, {
      global: { headers: { Authorization: authHeader } },
    });

    const {
      data: { user },
      error: userError,
    } = await supabaseUser.auth.getUser();

    if (userError || !user) {
      return new Response(JSON.stringify({ error: "Invalid auth token" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    // Service-role client for usage table writes (bypasses RLS)
    const supabaseAdmin = createClient(supabaseUrl, supabaseServiceKey);

    // -------------------------------------------------------------------------
    // Parse request
    // -------------------------------------------------------------------------
    const { thinkerId, message, conversationHistory, systemPrompt } =
      await req.json();

    if (!thinkerId || !message || !systemPrompt) {
      return new Response(
        JSON.stringify({ error: "Missing required fields: thinkerId, message, systemPrompt" }),
        {
          status: 400,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // -------------------------------------------------------------------------
    // Rate limit check
    // -------------------------------------------------------------------------
    const today = new Date().toISOString().split("T")[0];

    // Upsert: create row if it doesn't exist, otherwise fetch it
    const { data: usageRow, error: upsertError } = await supabaseAdmin
      .from("usage")
      .upsert(
        { user_id: user.id, date: today, message_count: 0 },
        { onConflict: "user_id,date", ignoreDuplicates: true }
      )
      .select()
      .single();

    // Fetch current count (upsert with ignoreDuplicates won't return existing row reliably)
    const { data: currentUsage } = await supabaseAdmin
      .from("usage")
      .select("message_count")
      .eq("user_id", user.id)
      .eq("date", today)
      .single();

    const currentCount = currentUsage?.message_count ?? 0;

    if (currentCount >= DAILY_LIMIT) {
      return new Response(
        JSON.stringify({
          error: "Daily message limit reached",
          remaining: 0,
        }),
        {
          status: 429,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // -------------------------------------------------------------------------
    // Build Claude messages
    // -------------------------------------------------------------------------
    const systemText = [
      systemPrompt.identity,
      systemPrompt.worldview,
      systemPrompt.voiceStyle,
      systemPrompt.knowledgeBoundary,
    ].join("\n\n");

    const messages = [
      ...(conversationHistory ?? []),
      { role: "user", content: message },
    ];

    // -------------------------------------------------------------------------
    // Call Anthropic Claude API (streaming)
    // -------------------------------------------------------------------------
    const anthropicResponse = await fetch(
      "https://api.anthropic.com/v1/messages",
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-api-key": anthropicKey,
          "anthropic-version": "2023-06-01",
        },
        body: JSON.stringify({
          model: "claude-sonnet-4-6-20250514",
          max_tokens: 1024,
          system: systemText,
          messages,
          stream: true,
        }),
      }
    );

    if (!anthropicResponse.ok) {
      const errorBody = await anthropicResponse.text();
      console.error("Anthropic API error:", errorBody);
      return new Response(
        JSON.stringify({ error: "AI service error" }),
        {
          status: 502,
          headers: { ...corsHeaders, "Content-Type": "application/json" },
        }
      );
    }

    // -------------------------------------------------------------------------
    // Increment usage (do this before streaming so it counts even if client disconnects)
    // -------------------------------------------------------------------------
    await supabaseAdmin
      .from("usage")
      .update({ message_count: currentCount + 1 })
      .eq("user_id", user.id)
      .eq("date", today);

    // -------------------------------------------------------------------------
    // Stream response back to client
    // -------------------------------------------------------------------------
    const stream = new ReadableStream({
      async start(controller) {
        const reader = anthropicResponse.body!.getReader();
        const decoder = new TextDecoder();

        try {
          while (true) {
            const { done, value } = await reader.read();
            if (done) break;
            controller.enqueue(value);
          }
        } catch (e) {
          console.error("Stream error:", e);
        } finally {
          controller.close();
        }
      },
    });

    return new Response(stream, {
      headers: {
        ...corsHeaders,
        "Content-Type": "text/event-stream",
        "Cache-Control": "no-cache",
      },
    });
  } catch (e) {
    console.error("Unexpected error:", e);
    return new Response(
      JSON.stringify({ error: "Internal server error" }),
      {
        status: 500,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      }
    );
  }
});
