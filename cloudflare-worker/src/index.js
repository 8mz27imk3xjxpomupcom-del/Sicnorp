const GOOGLE_JWK_URL =
  'https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com';

let cachedJwks = { keys: [], expiresAt: 0 };
let cachedOAuth = { token: '', expiresAt: 0 };

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'Authorization, Content-Type',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
};

function jsonResponse(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json', ...CORS_HEADERS },
  });
}

function base64UrlToUint8Array(str) {
  const padded = str.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(str.length / 4) * 4, '=');
  const raw = atob(padded);
  const out = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) out[i] = raw.charCodeAt(i);
  return out;
}

function uint8ToBase64Url(bytes) {
  let binary = '';
  for (let i = 0; i < bytes.length; i++) binary += String.fromCharCode(bytes[i]);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
}

function strToBase64Url(str) {
  return uint8ToBase64Url(new TextEncoder().encode(str));
}

function pemToArrayBuffer(pem) {
  const clean = pem
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\s+/g, '');
  const binary = atob(clean);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return bytes.buffer;
}

async function getGoogleJwks() {
  if (Date.now() < cachedJwks.expiresAt && cachedJwks.keys.length > 0) {
    return cachedJwks.keys;
  }
  const res = await fetch(GOOGLE_JWK_URL);
  if (!res.ok) throw new Error('Failed to fetch Google JWKs');
  const data = await res.json();
  cachedJwks = { keys: data.keys || [], expiresAt: Date.now() + 3600_000 };
  return cachedJwks.keys;
}

async function verifyFirebaseIdToken(token, projectId) {
  const parts = token.split('.');
  if (parts.length !== 3) throw new Error('Malformed token');

  const header = JSON.parse(new TextDecoder().decode(base64UrlToUint8Array(parts[0])));
  const payload = JSON.parse(new TextDecoder().decode(base64UrlToUint8Array(parts[1])));
  if (header.alg !== 'RS256' || !header.kid) throw new Error('Invalid token header');

  const nowSec = Math.floor(Date.now() / 1000);
  if (payload.aud !== projectId) throw new Error('Invalid audience');
  if (payload.iss !== `https://securetoken.google.com/${projectId}`) throw new Error('Invalid issuer');
  if (!payload.sub || typeof payload.sub !== 'string') throw new Error('Missing sub');
  if (typeof payload.exp !== 'number' || payload.exp <= nowSec) throw new Error('Token expired');
  if (typeof payload.iat !== 'number' || payload.iat > nowSec + 60) throw new Error('Invalid iat');

  const jwks = await getGoogleJwks();
  const jwk = jwks.find((k) => k.kid === header.kid);
  if (!jwk) throw new Error('Signing key not found');

  const cryptoKey = await crypto.subtle.importKey(
    'jwk',
    jwk,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['verify']
  );

  const signingInput = new TextEncoder().encode(`${parts[0]}.${parts[1]}`);
  const signature = base64UrlToUint8Array(parts[2]);
  const valid = await crypto.subtle.verify('RSASSA-PKCS1-v1_5', cryptoKey, signature, signingInput);
  if (!valid) throw new Error('Invalid signature');

  return payload.sub;
}

async function getServiceAccessToken(env) {
  if (Date.now() < cachedOAuth.expiresAt && cachedOAuth.token) {
    return cachedOAuth.token;
  }
  const sa = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT_JSON);
  const now = Math.floor(Date.now() / 1000);
  const headerB64 = strToBase64Url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claimB64 = strToBase64Url(
    JSON.stringify({
      iss: sa.client_email,
      scope: [
        'https://www.googleapis.com/auth/datastore',
        'https://www.googleapis.com/auth/firebase.messaging',
      ].join(' '),
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    })
  );

  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToArrayBuffer(sa.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign']
  );

  const sig = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(`${headerB64}.${claimB64}`)
  );
  const assertion = `${headerB64}.${claimB64}.${uint8ToBase64Url(new Uint8Array(sig))}`;

  const tokenRes = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!tokenRes.ok) throw new Error(`OAuth2 error: ${tokenRes.status}`);
  const data = await tokenRes.json();
  cachedOAuth = {
    token: data.access_token,
    expiresAt: Date.now() + ((data.expires_in || 3600) - 60) * 1000,
  };
  return cachedOAuth.token;
}

async function fetchFirestoreDoc(projectId, accessToken, docPath) {
  const url = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/${docPath}`;
  const res = await fetch(url, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (!res.ok) return null;
  return res.json();
}

function getStr(fields, key) {
  return fields?.[key]?.stringValue ?? '';
}

function getInt(fields, key) {
  const raw = fields?.[key]?.integerValue;
  return raw !== undefined ? parseInt(raw, 10) : 0;
}

async function checkRateLimit(uid, windowSec = 3) {
  const cache = caches.default;
  const key = new Request(`https://ratelimit.internal/call/${encodeURIComponent(uid)}`);
  const existing = await cache.match(key);
  if (existing) return false;
  await cache.put(
    key,
    new Response('1', {
      headers: { 'Cache-Control': `max-age=${windowSec}` },
    })
  );
  return true;
}

async function handleNotifyCall(request, env) {
  const authHeader = request.headers.get('Authorization') || '';
  if (!authHeader.startsWith('Bearer ')) return jsonResponse({ error: 'Unauthorized' }, 401);

  let uid;
  try {
    uid = await verifyFirebaseIdToken(authHeader.slice(7).trim(), env.FIREBASE_PROJECT_ID);
  } catch (e) {
    return jsonResponse({ error: 'Invalid auth token' }, 401);
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: 'Invalid JSON' }, 400);
  }

  const callId = typeof body.callId === 'string' ? body.callId.trim() : '';
  if (!/^[A-Za-z0-9_-]{8,64}$/.test(callId)) {
    return jsonResponse({ error: 'Invalid callId' }, 400);
  }

  const allowed = await checkRateLimit(uid, 3);
  if (!allowed) return jsonResponse({ error: 'Rate limit exceeded' }, 429);

  const accessToken = await getServiceAccessToken(env);
  const callDoc = await fetchFirestoreDoc(env.FIREBASE_PROJECT_ID, accessToken, `calls/${callId}`);
  if (!callDoc || !callDoc.fields) return jsonResponse({ error: 'Call not found' }, 404);

  const fields = callDoc.fields;
  const status = getStr(fields, 'status');
  const currentCallerUid = getStr(fields, 'currentCallerUid');
  const currentCalleeUid = getStr(fields, 'currentCalleeUid');

  if (currentCallerUid !== uid) {
    return jsonResponse({ error: 'Forbidden: caller mismatch' }, 403);
  }
  if (status !== 'ringing' && status !== 'inverted_ringing') {
    return jsonResponse({ error: 'Call is not ringing' }, 409);
  }

  const calleeDoc = await fetchFirestoreDoc(
    env.FIREBASE_PROJECT_ID,
    accessToken,
    `users/${currentCalleeUid}`
  );
  const fcmToken = getStr(calleeDoc?.fields, 'fcmToken');
  if (!fcmToken) {
    return jsonResponse({ sent: false, reason: 'callee_has_no_token' }, 200);
  }

  const fcmPayload = {
    message: {
      token: fcmToken,
      android: {
        priority: 'HIGH',
        ttl: '30s',
      },
      data: {
        type: 'incoming_voip_call',
        callId,
        callerName: getStr(fields, 'callerName'),
        callerIdentifier: getStr(fields, 'callerIdentifier'),
        isInverted: getInt(fields, 'flipCount') > 0 ? 'true' : 'false',
      },
    },
  };

  const fcmRes = await fetch(
    `https://fcm.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(fcmPayload),
    }
  );

  if (!fcmRes.ok) {
    const errText = await fcmRes.text();
    return jsonResponse({ sent: false, status: fcmRes.status, error: errText }, 502);
  }
  return jsonResponse({ sent: true });
}

async function handleTurnCredentials(request, env) {
  const authHeader = request.headers.get('Authorization') || '';
  if (!authHeader.startsWith('Bearer ')) return jsonResponse({ error: 'Unauthorized' }, 401);

  try {
    await verifyFirebaseIdToken(authHeader.slice(7).trim(), env.FIREBASE_PROJECT_ID);
  } catch {
    return jsonResponse({ error: 'Invalid auth token' }, 401);
  }

  const defaultStun = [
    { urls: ['stun:stun.l.google.com:19302', 'stun:stun1.l.google.com:19302'] },
  ];

  if (!env.METERED_APP_DOMAIN || !env.METERED_SECRET_KEY) {
    return jsonResponse({ iceServers: defaultStun });
  }

  try {
    const turnRes = await fetch(
      `https://${env.METERED_APP_DOMAIN}/api/v1/turn/credentials?apiKey=${encodeURIComponent(env.METERED_SECRET_KEY)}`
    );
    if (!turnRes.ok) return jsonResponse({ iceServers: defaultStun });
    const turnServers = await turnRes.json();
    return jsonResponse({ iceServers: [...defaultStun, ...turnServers] });
  } catch {
    return jsonResponse({ iceServers: defaultStun });
  }
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }
    const url = new URL(request.url);
    if (url.pathname === '/notify-call' && request.method === 'POST') {
      return handleNotifyCall(request, env);
    }
    if (url.pathname === '/turn-credentials' && request.method === 'GET') {
      return handleTurnCredentials(request, env);
    }
    return jsonResponse({ error: 'Not found' }, 404);
  },
};