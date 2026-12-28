// Tells the circle: someone's day turned purple, or someone sent a cheer.
//
// The app calls it with the person's own session right after sharing or cheering. What to send and to whom is
// read from circle_notes (written by the functions in circle.sql), never from the request, and each notice is
// taken once, so calling it again sends nothing twice.
//
// Secrets: the same as stoic-push (VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY, VAPID_SUBJECT), already in the project.
import { createClient } from "npm:@supabase/supabase-js@2";
import webpush from "npm:web-push@3.6.7";

const sb = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
webpush.setVapidDetails(Deno.env.get("VAPID_SUBJECT")!, Deno.env.get("VAPID_PUBLIC_KEY")!, Deno.env.get("VAPID_PRIVATE_KEY")!);

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  const jwt = (req.headers.get("authorization") || "").replace(/^Bearer\s+/i, "");
  const { data: u } = await sb.auth.getUser(jwt);
  if (!u?.user) return new Response("forbidden", { status: 403, headers: cors });

  const { data: notes, error } = await sb.rpc("circle_take_notes", { p_user: u.user.id });
  if (error) { console.error("circle notes", error.message); return Response.json({ ok: false }, { status: 500, headers: cors }); }
  if (!notes?.length) return Response.json({ ok: true, sent: 0 }, { headers: cors });

  const { data: subs } = await sb.from("push_subs").select("*").in("user_id", notes.map((n: any) => n.to_user));
  let sent = 0;
  for (const n of notes) {
    const es = n.lang !== "en";
    const msg = n.what === "purple"
      ? { title: es ? `💜 ¡${n.name} logró su día morado!` : `💜 ${n.name} got a purple day!`, body: es ? "Toca para echarle porras." : "Tap to cheer them on." }
      : { title: es ? `${n.emoji} ${n.name} te echó porras` : `${n.emoji} ${n.name} cheered you on`, body: "" };
    const payload = JSON.stringify({ ...msg, tag: `circle-${n.what}-${n.emoji}-${n.name}-${n.day}`, url: "./#circle" });
    for (const s of (subs ?? []).filter((x: any) => x.user_id === n.to_user)) {
      try {
        await webpush.sendNotification({ endpoint: s.endpoint, keys: { p256dh: s.p256dh, auth: s.auth } }, payload, { TTL: 43200 });
        sent++;
      } catch (e: any) {
        if (e?.statusCode === 404 || e?.statusCode === 410) await sb.from("push_subs").delete().eq("endpoint", s.endpoint);
      }
    }
  }
  return Response.json({ ok: true, sent }, { headers: cors });
});
