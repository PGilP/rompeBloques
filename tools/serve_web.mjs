// Servidor web mínimo para probar la exportación web en el móvil.
//
// Uso (desde la carpeta del proyecto):
//     node tools/serve_web.mjs
//
// Sirve la carpeta build/web por HTTPS en el puerto 8060 para toda la red
// local, así que el móvil puede abrirla si está en la misma WiFi que el PC.
// No necesita instalar nada: solo usa módulos que vienen con Node.js.
//
// ¿Por qué HTTPS? Godot web exige un "contexto seguro": la página tiene que
// llegar por HTTPS (o desde localhost). Con HTTP normal y la IP del PC, el
// navegador la considera insegura y Godot no arranca.
//
// El certificado es autofirmado (lo hemos creado nosotros), así que el móvil
// avisará de que la conexión "no es privada": hay que pulsar
// Avanzado > Acceder a la web. Es normal para pruebas en casa.
//
// Para (re)generar el certificado, por ejemplo si cambia la IP del PC, desde
// Git Bash (sustituye la IP por la tuya):
//     mkdir -p build/cert && MSYS_NO_PATHCONV=1 openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
//       -subj "/CN=RompeBloques dev" -addext "subjectAltName=IP:192.168.1.134,DNS:localhost" \
//       -keyout build/cert/key.pem -out build/cert/cert.pem
import { createServer } from "node:https";
import { readFile } from "node:fs/promises";
import { readFileSync } from "node:fs";
import { networkInterfaces } from "node:os";
import { extname, join, normalize, resolve } from "node:path";

const ROOT = resolve("build/web");
const PORT = 8060;

const TLS = {
  key: readFileSync("build/cert/key.pem"),
  cert: readFileSync("build/cert/cert.pem"),
};

// El navegador necesita saber el tipo de cada archivo. En especial, el .wasm
// (el motor de Godot compilado para web) debe servirse como application/wasm.
const TYPES = {
  ".html": "text/html; charset=utf-8",
  ".js": "text/javascript",
  ".wasm": "application/wasm",
  ".pck": "application/octet-stream",
  ".png": "image/png",
  ".svg": "image/svg+xml",
  ".json": "application/json",
};

createServer(TLS, async (req, res) => {
  const urlPath = decodeURIComponent(new URL(req.url, "https://x").pathname);
  const file = normalize(join(ROOT, urlPath === "/" ? "index.html" : urlPath));
  // Evita que se pidan archivos fuera de build/web (por ejemplo con "../").
  if (!file.startsWith(ROOT)) {
    res.writeHead(403).end();
    return;
  }
  try {
    const data = await readFile(file);
    res.writeHead(200, {
      "Content-Type": TYPES[extname(file)] ?? "application/octet-stream",
      // Sin caché: cada exportación nueva se ve al recargar la página.
      "Cache-Control": "no-store",
    });
    res.end(data);
  } catch {
    res.writeHead(404).end("No encontrado");
  }
}).listen(PORT, "0.0.0.0", () => {
  console.log("Sirviendo build/web. Abre en el móvil (misma WiFi):");
  for (const list of Object.values(networkInterfaces())) {
    for (const net of list ?? []) {
      if (net.family === "IPv4" && !net.internal) {
        console.log(`  https://${net.address}:${PORT}`);
      }
    }
  }
  console.log("Ctrl+C para parar.");
});
