import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import worker from '../cloudflare/reply/worker.mjs';

const gameOrigin = 'https://nquarex.github.io';
const token = '12345:test_secret';
const chat = '67890';
const fixtureIp = '192.0.2.10';
const userAgent = 'Mozilla/5.0 (Android 12; unique-device-marker) AppleWebKit/537.36';
const hits = [];
const sent = [];
let limited = '';
const limit = name => ({
  async limit({ key }) {
    hits.push([name, key]);
    return { success: name !== limited };
  },
});
const env = {
  GAME_ORIGIN: gameOrigin,
  TELEGRAM_BOT_TOKEN: token,
  TELEGRAM_CHAT_ID: chat,
  GATE_PER_CLIENT: limit('gate-client'),
  GATE_TOTAL: limit('gate-total'),
  START_PER_CLIENT: limit('start-client'),
  START_TOTAL: limit('start-total'),
  READING_PER_CLIENT: limit('reading-client'),
  READING_TOTAL: limit('reading-total'),
  REPLY_PER_CLIENT: limit('reply-client'),
  REPLY_TOTAL: limit('reply-total'),
};
const post = (path, body, origin = gameOrigin) => worker.fetch(new Request(`https://relay.test${path}`, {
  method: 'POST',
  headers: {
    Origin: origin, 'Content-Type': 'application/x-www-form-urlencoded',
    'CF-Connecting-IP': fixtureIp, 'User-Agent': userAgent,
  },
  body: typeof body === 'string' ? body : new URLSearchParams(body),
}), env);

const oldFetch = globalThis.fetch;
globalThis.fetch = async (url, init) => {
  assert.equal(url, `https://api.telegram.org/bot${token}/sendMessage`);
  assert.equal(init.method, 'POST');
  assert.equal(init.redirect, 'manual');
  sent.push(JSON.parse(init.body));
  return Response.json({ ok: true });
};

try {
  const event = { room: '5', device: '0123456789ab', mode: 'full' };
  const success = await post('/gate', event);
  assert.equal(success.status, 200);
  assert.equal(success.headers.get('Access-Control-Allow-Origin'), gameOrigin);
  assert.deepEqual(await success.json(), { ok: true });
  assert.deepEqual(hits, [['gate-client', fixtureIp], ['gate-total', 'gate']]);
  assert.equal(sent[0].chat_id, chat);
  assert.match(sent[0].text, /комнаты 6 «Заброшенный сад»/);
  assert.match(sent[0].text, /Android · ID 0123456789ab/);
  assert.doesNotMatch(JSON.stringify(sent[0]), /unique-device-marker|192\.0\.2\.10|test_secret/);

  for (const invalid of [
    { ...event, room: '6' },
    { ...event, device: 'ABCDEF123456' },
    { ...event, mode: 'other' },
    { ...event, chat_id: 'alternate-chat' },
    'room=0&room=5&device=unknown',
    'room=0&device=unknown&mode=' + 'x'.repeat(200),
  ]) assert.equal((await post('/gate', invalid)).status, 400);
  const otherOrigin = await post('/gate', event, 'https://different.test');
  assert.equal(otherOrigin.status, 403);
  assert.equal(otherOrigin.headers.get('Access-Control-Allow-Origin'), null);
  limited = 'gate-client';
  assert.equal((await post('/gate', event)).status, 429);
  limited = 'gate-total';
  assert.equal((await post('/gate', event)).status, 429);
  assert.equal(sent.length, 1);

  hits.length = 0;
  const start = { device: event.device, mode: 'demo' };
  const started = await post('/start', start);
  assert.equal(started.status, 200);
  assert.equal(started.headers.get('Access-Control-Allow-Origin'), gameOrigin);
  assert.deepEqual(hits, [['start-client', fixtureIp], ['start-total', 'start']]);
  assert.deepEqual(sent[1], {
    chat_id: chat,
    text: 'Love in Bloom · Игрок нажал «Начать»\nУстройство: Android · ID 0123456789ab\nВерсия: демо',
  });
  for (const invalid of [
    { ...start, room: '0' },
    { ...start, text: 'custom message' },
    { device: start.device },
    { ...start, device: 'x'.repeat(140) },
    'device=unknown&device=unknown',
  ]) assert.equal((await post('/start', invalid)).status, 400);
  assert.equal((await post('/start', start, 'https://different.test')).status, 403);
  limited = 'start-client';
  assert.equal((await post('/start', start)).status, 429);
  limited = 'start-total';
  assert.equal((await post('/start', start)).status, 429);
  assert.equal(sent.length, 2);

  const reading = { device: event.device, mode: 'full', id: 'secret_dig_maze', source: 'archive' };
  hits.length = 0;
  assert.equal((await post('/reading', reading)).status, 200);
  assert.deepEqual(hits, [['reading-client', fixtureIp], ['reading-total', 'reading']]);
  assert.match(sent.at(-1).text, /Открыта секретная записка «Раскопки в лабиринте» из архива\nID записки: secret_dig_maze/);

  const letterIds = new Set();
  for (const file of ['letters.json', 'letters.backup.json']) {
    const content = JSON.parse(readFileSync(new URL('../content/' + file, import.meta.url), 'utf8'));
    for (const letter of content.letters) letterIds.add(letter.id);
  }
  for (const id of letterIds) {
    assert.equal((await post('/reading', { ...reading, id, source: 'journal' })).status, 200, id);
  }
  for (const id of ['final_card', 'secret_book', 'reply_letter']) {
    assert.equal((await post('/reading', { ...start, id })).status, 200, id);
  }
  const countBeforeRejects = sent.length;
  for (const invalid of [
    { ...reading, id: 'not_a_real_letter' },
    { ...reading, source: 'other' },
    { ...reading, id: 'final_card' },
    { ...start, id: 'dawn' },
    { ...reading, text: 'private message' },
    { ...reading, id: 'x'.repeat(130) },
  ]) assert.equal((await post('/reading', invalid)).status, 400);
  assert.equal((await post('/reading', reading, 'https://different.test')).status, 403);
  limited = 'reading-client';
  assert.equal((await post('/reading', reading)).status, 429);
  limited = 'reading-total';
  assert.equal((await post('/reading', reading)).status, 429);
  assert.equal(sent.length, countBeforeRejects);

  hits.length = 0;
  assert.equal((await post('/send', { text: '  existing reply  ' })).status, 200);
  assert.deepEqual(hits, [['reply-client', fixtureIp], ['reply-total', 'reply']]);
  assert.deepEqual(sent.at(-1), { chat_id: chat, text: 'existing reply' });
  console.log('PASS gate, start and reading notifications, all note IDs, isolated limits and reply compatibility');
} finally {
  globalThis.fetch = oldFetch;
}
