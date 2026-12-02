import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
const publishableKeys = JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS")!);
const secretKeys = JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS")!);
const publishableKey = publishableKeys.default;
const serviceRoleKey = secretKeys.default;
const redirectTo = "https://mrwohnrath.github.io/Sistema-de-Rotas/";
const allowedOrigin = "https://mrwohnrath.github.io";

const admin = createClient(supabaseUrl, serviceRoleKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});
const authClient = createClient(supabaseUrl, publishableKey, {
  auth: { persistSession: false, autoRefreshToken: false },
});

function json(body: unknown, status = 200, origin = allowedOrigin) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Access-Control-Allow-Origin": origin,
      "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
      "Access-Control-Allow-Methods": "POST, OPTIONS",
      "Vary": "Origin",
    },
  });
}

Deno.serve(async (request: Request) => {
  const origin = request.headers.get("origin") || "";
  if (origin !== allowedOrigin) return json({ error: "Origem não autorizada." }, 403);
  if (request.method === "OPTIONS") return new Response("ok", { headers: {
    "Access-Control-Allow-Origin": allowedOrigin,
    "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  }});
  if (request.method !== "POST") return json({ error: "Método não permitido." }, 405);

  try {
    const body = await request.json();
    const action = String(body.action || "");
    const username = String(body.username || "").trim().toLowerCase();
    if (!/^[a-z0-9._-]{3,32}$/.test(username)) {
      return json({ error: "Usuário ou senha inválidos." }, 401);
    }

    const { data: member, error: lookupError } = await admin
      .from("rota_clara_members")
      .select("email")
      .eq("username", username)
      .maybeSingle();
    if (lookupError) return json({ error: "Serviço de autenticação indisponível." }, 503);

    if (action === "sign_in") {
      if (!member || typeof body.password !== "string") {
        return json({ error: "Usuário ou senha inválidos." }, 401);
      }
      const { data, error } = await authClient.auth.signInWithPassword({
        email: member.email,
        password: body.password,
      });
      if (error || !data.session) return json({ error: "Usuário ou senha inválidos." }, 401);
      return json({
        access_token: data.session.access_token,
        refresh_token: data.session.refresh_token,
      });
    }

    if (action === "reset_password") {
      // Resposta idêntica para usuários existentes e inexistentes evita enumeração de contas.
      if (member) {
        await authClient.auth.resetPasswordForEmail(member.email, { redirectTo });
      }
      return json({ message: "Se a conta existir, enviaremos um link de redefinição ao e-mail cadastrado." });
    }

    return json({ error: "Ação não reconhecida." }, 400);
  } catch {
    return json({ error: "Não foi possível concluir a solicitação." }, 400);
  }
});

