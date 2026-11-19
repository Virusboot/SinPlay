'use strict';
/**
 * SinPlay room server.
 *
 * - No accounts, no database. Rooms live in memory and expire when idle.
 * - Two seats per room. Seat 0 = host.
 * - The server owns turn order, points and pause state, so both phones always agree.
 * - The player whose turn it is picks the card on their phone and sends it
 *   (card text is never stored beyond the live room).
 *
 * Run:  npm install && npm start      (PORT env var, default 8080)
 */
const http = require('http');
const crypto = require('crypto');
const { WebSocketServer } = require('ws');

const ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I
const POINTS = [10, 15, 20, 30];
const TURNS_PER_LEVEL = 5;
const MAX_SOUL = 3;
const MERCY = 5; // realm index of Mercy
const ROOM_IDLE_MS = 6 * 60 * 60 * 1000;
const SEAT_GRACE_MS = 15 * 60 * 1000;
const MAX_ROOMS = 5000;
const EMOJIS = new Set(['🔥', '😈', '😳', '💋', '❤️', '😂', '👏', '🥵']);

function makeCode(rooms) {
  for (let tries = 0; tries < 50; tries++) {
    let c = '';
    for (let i = 0; i < 6; i++) c += ALPHABET[crypto.randomInt(ALPHABET.length)];
    if (!rooms.has(c)) return c;
  }
  return null;
}

function cleanName(v) {
  const s = String(v == null ? '' : v).replace(/[\u0000-\u001f<>]/g, '').trim();
  return s.slice(0, 14);
}

function cleanLimits(l) {
  const blocked = Array.isArray(l && l.blocked)
    ? l.blocked.filter((x) => typeof x === 'string').map((x) => x.slice(0, 20)).slice(0, 20)
    : [];
  let maxLevel = Number.isInteger(l && l.maxLevel) ? l.maxLevel : 3;
  maxLevel = Math.max(0, Math.min(3, maxLevel));
  return { blocked, maxLevel };
}

function cleanCard(c) {
  if (!c || typeof c !== 'object') return null;
  const realm = c.realm;
  const level = c.level;
  if (!Number.isInteger(realm) || realm < 0 || realm > 5) return null;
  if (!Number.isInteger(level) || level < 0 || level > 3) return null;
  if (typeof c.text !== 'string' || c.text.length < 1 || c.text.length > 400) return null;
  let seconds = null;
  if (c.seconds != null) {
    if (!Number.isInteger(c.seconds) || c.seconds < 1 || c.seconds > 3600) return null;
    seconds = c.seconds;
  }
  return {
    id: String(c.id || '').slice(0, 60),
    realm,
    level,
    text: c.text,
    seconds,
  };
}

class Room {
  constructor(code) {
    this.code = code;
    this.seats = [null, null];
    this.touched = Date.now();
    this.seq = 0;
    this.state = {
      phase: 'lobby', // lobby | idle | card | paused | finished
      prevPhase: 'idle',
      pausedBy: -1,
      turn: 0,
      turnsDone: 0,
      card: null,
      diceRealm: null,
      diceValue: 1,
      cardLevel: null,
      maxLevel: 3,
      blocked: [],
      levelUp: 0, // increments on each level up
    };
  }

  unlocked() {
    const byTurns = Math.floor(this.state.turnsDone / TURNS_PER_LEVEL);
    return Math.min(byTurns, 3, this.state.maxLevel);
  }

  effectiveLimits() {
    let maxLevel = 3;
    const blocked = new Set();
    for (const s of this.seats) {
      if (!s) continue;
      maxLevel = Math.min(maxLevel, s.limits.maxLevel);
      s.limits.blocked.forEach((b) => blocked.add(b));
    }
    this.state.maxLevel = maxLevel;
    this.state.blocked = [...blocked].sort();
  }

  snapshot() {
    const s = this.state;
    return {
      code: this.code,
      seq: this.seq,
      phase: s.phase,
      pausedBy: s.pausedBy,
      turn: s.turn,
      turnsDone: s.turnsDone,
      unlocked: this.unlocked(),
      maxLevel: s.maxLevel,
      blocked: s.blocked,
      levelUp: s.levelUp,
      card: s.card,
      diceRealm: s.diceRealm,
      diceValue: s.diceValue,
      cardLevel: s.cardLevel,
      players: this.seats.map((p) =>
        p
          ? {
              name: p.name,
              avatar: p.avatar,
              points: p.points,
              soul: p.soul,
              completed: p.completed,
              declined: p.declined,
              online: p.ws != null,
            }
          : null
      ),
    };
  }
}

function start(port) {
  const rooms = new Map();

  const httpServer = http.createServer((req, res) => {
    if (req.url === '/health' || req.url === '/') {
      res.writeHead(200, { 'content-type': 'text/plain' });
      res.end('sinplay ok');
      return;
    }
    res.writeHead(404);
    res.end();
  });

  const wss = new WebSocketServer({ server: httpServer, maxPayload: 8 * 1024 });

  function send(ws, obj) {
    if (ws && ws.readyState === 1) ws.send(JSON.stringify(obj));
  }

  function broadcast(room) {
    room.seq += 1;
    room.touched = Date.now();
    const snap = room.snapshot();
    room.seats.forEach((p, i) => {
      if (p && p.ws) send(p.ws, { t: 'state', you: i, room: snap });
    });
  }

  function err(ws, msg) {
    send(ws, { t: 'error', msg });
  }

  function newSeat(msg, ws) {
    return {
      name: cleanName(msg.name) || 'Player',
      avatar: Number.isInteger(msg.avatar) ? Math.max(0, Math.min(3, msg.avatar)) : 0,
      token: crypto.randomBytes(16).toString('hex'),
      ws,
      limits: cleanLimits(msg.limits),
      points: 0,
      soul: MAX_SOUL,
      completed: 0,
      declined: 0,
      leftAt: 0,
    };
  }

  function endTurn(room) {
    const s = room.state;
    const before = room.unlocked();
    s.turnsDone += 1;
    if (room.unlocked() > before) s.levelUp += 1;
    s.turn = (s.turn + 1) % 2;
    s.card = null;
    s.diceRealm = null;
    s.cardLevel = null;
    s.phase = 'idle';
  }

  function handle(ws, msg) {
    const t = msg.t;
    if (t === 'ping') return send(ws, { t: 'pong' });

    if (t === 'create') {
      if (rooms.size >= MAX_ROOMS) return err(ws, 'Server abhi full hai, thodi der baad try karo.');
      const code = makeCode(rooms);
      if (!code) return err(ws, 'Room nahi ban paya, dobara try karo.');
      const room = new Room(code);
      const seat = newSeat(msg, ws);
      room.seats[0] = seat;
      room.effectiveLimits();
      rooms.set(code, room);
      ws.ctx = { room, seat: 0 };
      send(ws, { t: 'joined', code, token: seat.token, you: 0 });
      return broadcast(room);
    }

    if (t === 'join') {
      const code = String(msg.code || '').toUpperCase().replace(/[^A-Z0-9]/g, '');
      const room = rooms.get(code);
      if (!room) return err(ws, 'Ye room code nahi mila. Code dobara check karo.');
      if (room.seats[1] || room.state.phase !== 'lobby') {
        return err(ws, 'Ye room already full hai ya khel shuru ho chuka hai.');
      }
      const seat = newSeat(msg, ws);
      room.seats[1] = seat;
      room.effectiveLimits();
      ws.ctx = { room, seat: 1 };
      send(ws, { t: 'joined', code, token: seat.token, you: 1 });
      return broadcast(room);
    }

    if (t === 'rejoin') {
      const code = String(msg.code || '').toUpperCase();
      const room = rooms.get(code);
      if (!room) return send(ws, { t: 'gone', msg: 'Room band ho chuka hai.' });
      const idx = room.seats.findIndex((p) => p && p.token === msg.token);
      if (idx < 0) return send(ws, { t: 'gone', msg: 'Is room mein aapki seat nahi mili.' });
      const seat = room.seats[idx];
      if (seat.ws && seat.ws !== ws) {
        try { seat.ws.terminate(); } catch (_) { /* ignore */ }
      }
      seat.ws = ws;
      seat.leftAt = 0;
      ws.ctx = { room, seat: idx };
      send(ws, { t: 'joined', code, token: seat.token, you: idx });
      return broadcast(room);
    }

    const ctx = ws.ctx;
    if (!ctx) return err(ws, 'Pehle room banao ya join karo.');
    const { room, seat: me } = ctx;
    const s = room.state;
    const mySeat = room.seats[me];
    room.touched = Date.now();

    switch (t) {
      case 'limits': {
        if (s.phase !== 'lobby') return;
        mySeat.limits = cleanLimits(msg.limits);
        room.effectiveLimits();
        return broadcast(room);
      }
      case 'start': {
        if (me !== 0) return err(ws, 'Sirf host game shuru kar sakta hai.');
        if (s.phase !== 'lobby') return;
        if (!room.seats[0] || !room.seats[1]) return err(ws, 'Partner ka wait karo.');
        room.effectiveLimits();
        room.seats.forEach((p) => {
          p.points = 0;
          p.soul = MAX_SOUL;
          p.completed = 0;
          p.declined = 0;
        });
        s.phase = 'idle';
        s.turn = 0;
        s.turnsDone = 0;
        s.card = null;
        s.levelUp = 0;
        return broadcast(room);
      }
      case 'roll': {
        if (s.phase !== 'idle' || s.turn !== me) return;
        const card = cleanCard(msg.card);
        if (!card || card.realm !== msg.realm) return err(ws, 'Card galat tha.');
        const value = Number.isInteger(msg.value) ? Math.max(1, Math.min(6, msg.value)) : 1;
        s.card = card;
        s.diceRealm = card.realm;
        s.diceValue = value;
        s.cardLevel = Math.min(card.level, room.unlocked());
        s.phase = 'card';
        return broadcast(room);
      }
      case 'accept': {
        if (s.phase !== 'card' || s.turn !== me || !s.card) return;
        if (s.card.realm === MERCY) {
          mySeat.points += 5;
          mySeat.soul = Math.min(MAX_SOUL, mySeat.soul + 1);
        } else {
          mySeat.points += POINTS[s.cardLevel] || 10;
        }
        mySeat.completed += 1;
        endTurn(room);
        return broadcast(room);
      }
      case 'decline': {
        if (s.phase !== 'card' || s.turn !== me) return;
        mySeat.declined += 1;
        endTurn(room);
        return broadcast(room);
      }
      case 'swap': {
        if (s.phase !== 'card' || s.turn !== me || mySeat.soul < 1) return;
        const card = cleanCard(msg.card);
        if (!card || card.realm !== s.diceRealm) return err(ws, 'Card galat tha.');
        mySeat.soul -= 1;
        s.card = card;
        s.cardLevel = Math.min(card.level, room.unlocked());
        return broadcast(room);
      }
      case 'pause': {
        if (s.phase !== 'idle' && s.phase !== 'card') return;
        s.prevPhase = s.phase;
        s.phase = 'paused';
        s.pausedBy = me;
        return broadcast(room);
      }
      case 'resume': {
        // Only the person who paused can resume (safe word means safe word).
        if (s.phase !== 'paused' || s.pausedBy !== me) return;
        s.phase = s.prevPhase;
        s.pausedBy = -1;
        return broadcast(room);
      }
      case 'finish': {
        if (s.phase === 'lobby' || s.phase === 'finished') return;
        s.phase = 'finished';
        return broadcast(room);
      }
      case 'react': {
        if (!EMOJIS.has(msg.emoji)) return;
        const other = room.seats[1 - me];
        if (other && other.ws) send(other.ws, { t: 'react', from: me, emoji: msg.emoji });
        return;
      }
      case 'leave': {
        const other = room.seats[1 - me];
        if (other && other.ws) send(other.ws, { t: 'gone', msg: `${mySeat.name} ne room chhod diya.` });
        rooms.delete(room.code);
        room.seats.forEach((p) => {
          if (p && p.ws) p.ws.ctx = null;
        });
        return;
      }
      default:
        return err(ws, 'Unknown message.');
    }
  }

  wss.on('connection', (ws) => {
    ws.alive = true;
    ws.msgCount = 0;
    ws.on('pong', () => { ws.alive = true; });

    const rate = setInterval(() => { ws.msgCount = 0; }, 1000);

    ws.on('message', (data) => {
      ws.alive = true;
      if (++ws.msgCount > 30) return; // flood guard
      let msg;
      try {
        msg = JSON.parse(data.toString());
      } catch (_) {
        return;
      }
      if (!msg || typeof msg !== 'object') return;
      try {
        handle(ws, msg);
      } catch (e) {
        console.error('handler error', e);
        err(ws, 'Server mein gadbad hui.');
      }
    });

    ws.on('close', () => {
      clearInterval(rate);
      const ctx = ws.ctx;
      if (!ctx) return;
      const seat = ctx.room.seats[ctx.seat];
      if (seat && seat.ws === ws) {
        seat.ws = null;
        seat.leftAt = Date.now();
        broadcast(ctx.room);
      }
    });

    ws.on('error', () => { /* handled by close */ });
  });

  const heartbeat = setInterval(() => {
    wss.clients.forEach((ws) => {
      if (!ws.alive) return ws.terminate();
      ws.alive = false;
      try { ws.ping(); } catch (_) { /* ignore */ }
    });
  }, 25000);

  const janitor = setInterval(() => {
    const now = Date.now();
    for (const [code, room] of rooms) {
      const anyOnline = room.seats.some((p) => p && p.ws);
      const idle = now - room.touched > ROOM_IDLE_MS;
      const abandoned =
        !anyOnline &&
        room.seats.every((p) => !p || (p.leftAt && now - p.leftAt > SEAT_GRACE_MS));
      if (idle || abandoned) rooms.delete(code);
    }
  }, 60 * 1000);

  httpServer.on('close', () => {
    clearInterval(heartbeat);
    clearInterval(janitor);
  });

  return new Promise((resolve) => {
    httpServer.listen(port, () => resolve({ httpServer, wss, rooms }));
  });
}

module.exports = { start };

if (require.main === module) {
  const port = Number(process.env.PORT) || 8080;
  start(port).then(() => console.log(`SinPlay server listening on :${port}`));
}
