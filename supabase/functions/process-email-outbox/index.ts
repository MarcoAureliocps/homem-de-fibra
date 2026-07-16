// Scaffold only. Configure RESEND_API_KEY and implement locking through an RPC
// before deploying this function to production.
Deno.serve(async () => {
  return new Response(
    JSON.stringify({ ok: true, message: "Homem de Fibra email worker scaffold" }),
    { headers: { "content-type": "application/json" } },
  );
});
