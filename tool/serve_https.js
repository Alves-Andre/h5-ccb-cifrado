const https = require('https');
const fs = require('fs');
const path = require('path');
const os = require('os');

const PORT = Number(process.env.PORT || 8443);
const WEB_DIR = path.resolve(__dirname, '..', 'build', 'web');
const PFX_PATH = path.resolve(__dirname, '..', 'build', 'https_dev', 'dev_cert.pfx');
const PFX_PASS = 'h5ccb';

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.ico': 'image/x-icon',
  '.otf': 'font/otf',
  '.ttf': 'font/ttf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.frag': 'application/octet-stream',
};

if (!fs.existsSync(WEB_DIR)) {
  console.error('Erro: build/web não encontrado. Rode "flutter build web --no-pub --no-wasm-dry-run" primeiro.');
  process.exit(1);
}

if (!fs.existsSync(PFX_PATH)) {
  console.error('Erro: certificado build/https_dev/dev_cert.pfx não encontrado.');
  process.exit(1);
}

const server = https.createServer(
  {
    pfx: fs.readFileSync(PFX_PATH),
    passphrase: PFX_PASS,
  },
  (req, res) => {
    const rawUrl = (req.url || '/').split('?')[0];
    let decodedPath;
    try {
      decodedPath = decodeURIComponent(rawUrl);
    } catch (_) {
      res.writeHead(400);
      res.end('Bad Request');
      return;
    }

    let filePath = path.join(WEB_DIR, decodedPath === '/' ? 'index.html' : decodedPath);
    if (!filePath.startsWith(WEB_DIR)) {
      res.writeHead(403);
      res.end('Forbidden');
      return;
    }

    if (fs.existsSync(filePath) && fs.statSync(filePath).isDirectory()) {
      filePath = path.join(filePath, 'index.html');
    }

    if (!fs.existsSync(filePath)) {
      filePath = path.join(WEB_DIR, 'index.html');
    }

    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';

    res.writeHead(200, {
      'Content-Type': contentType,
      'Cache-Control': 'no-cache, no-store, must-revalidate',
    });

    fs.createReadStream(filePath).pipe(res);
  }
);

server.listen(PORT, '0.0.0.0', () => {
  console.log(`H5 CCB Cifra HTTPS ativo na porta ${PORT}:`);
  console.log(`  PC (local): https://localhost:${PORT}`);
  const nets = os.networkInterfaces();
  for (const name of Object.keys(nets)) {
    for (const net of nets[name] || []) {
      if (net.family === 'IPv4' && !net.internal) {
        console.log(`  Rede (${name}): https://${net.address}:${PORT}`);
      }
    }
  }
});
