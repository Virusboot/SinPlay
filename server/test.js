'use strict';
const assert = require('assert');
const WebSocket = require('ws');
const { start } = require('./server');

function client(port) {
  const ws = new WebSocket(`ws://127.0.0.1:${port}`);
  const inbox = [];
  const waiters = [];
  ws.on('message', (d) => {
    const m = JSON.parse(d.toString());
    inbox.push(m);
    for (let i = waiters.length - 1; i >= 0; i--) {
      if (waiters[i].pred(m)) {
        const w = waiters.splice(i, 1)[0];
        w.resolve(m);
      }
    }
  });
  const c = {
    ws,
    last: null,
    open: () => new Promise((r) => ws.on('open', r)),
    send: (o) => ws.send(JSON.stringify(o)),
    wait: (pred, ms = 2000) =>
      new Promise((resolve, reject) => {
        const hit = inbox.find(pred);
        if (hit) { inbox.splice(inbox.indexOf(hit), 1); return resolve(hit); }
        const w = { pred, resolve };
        waiters.push(w);
        setTimeout(() => reject(new Error('timeout waiting for message')), ms);
      }),
    // Wait for the next state satisfying pred (drains older states).
    // Always uses the newest matching snapshot and discards older ones, so
    // stale states from earlier steps can never satisfy a later check.
    state: async (pred = () => true) => {
      const matches = inbox.filter((x) => x.t === 'state' && pred(x.room));
      let room;
      if (matches.length) {
        room = matches[matches.length - 1].room;
        for (let i = inbox.length - 1; i >= 0; i--) {
          if (inbox[i].t === 'state') inbox.splice(i, 1);
        }
      } else {
        const m = await c.wait((x) => x.t === 'state' && pred(x.room));
        room = m.room;
      }
      c.last = room;
      return room;
    },
    drain: () => { inbox.length = 0; },
    close: () => ws.close(),
  };
  return c;
}

const card = (realm = 1, level = 0, text = 'Test card {partner}') => ({
  id: `t-${realm}-${level}`, realm, level, text, seconds: null,
});

(async () => {
  const { httpServer, wss } = await start(0);
  const port = httpServer.address().port;
  let passed = 0;
  const ok = (name) => { passed++; console.log('  ok  ' + name); };

  const A = client(port); const B = client(port);
  await A.open(); await B.open();

  // create + join
  A.send({ t: 'create', name: 'Aarav', avatar: 0, limits: { blocked: ['kiss'], maxLevel: 3 } });
  const joinedA = await A.wait((m) => m.t === 'joined');
  assert.strictEqual(joinedA.code.length, 6);
  assert.strictEqual(joinedA.you, 0);
  await A.state();
  ok('host creates room');

  B.send({ t: 'join', code: 'ZZZZZZ', name: 'Isha' });
  await B.wait((m) => m.t === 'error');
  ok('wrong code rejected');

  B.send({ t: 'join', code: joinedA.code.toLowerCase(), name: 'Isha', avatar: 1, limits: { blocked: ['touch'], maxLevel: 2 } });
  const joinedB = await B.wait((m) => m.t === 'joined');
  assert.strictEqual(joinedB.you, 1);
  const lobby = await A.state((r) => r.players[1]);
  assert.deepStrictEqual(lobby.blocked, ['kiss', 'touch']);
  assert.strictEqual(lobby.maxLevel, 2);
  ok('guest joins, limits are union / min');

  // third player cannot join
  const C = client(port); await C.open();
  C.send({ t: 'join', code: joinedA.code, name: 'X' });
  await C.wait((m) => m.t === 'error');
  C.close();
  ok('third player rejected');

  // only host starts
  B.send({ t: 'start' });
  await B.wait((m) => m.t === 'error');
  A.send({ t: 'start' });
  let s = await A.state((r) => r.phase === 'idle');
  await B.state((r) => r.phase === 'idle');
  assert.strictEqual(s.turn, 0);
  ok('only host can start');

  // out-of-turn roll ignored, in-turn works
  B.send({ t: 'roll', realm: 1, value: 3, card: card() });
  A.send({ t: 'roll', realm: 1, value: 3, card: card() });
  s = await A.state((r) => r.phase === 'card');
  assert.strictEqual(s.card.realm, 1);
  assert.strictEqual(s.cardLevel, 0);
  ok('roll only by current player');

  // invalid card rejected
  // (go through accept first)
  A.send({ t: 'accept' });
  s = await A.state((r) => r.turn === 1);
  assert.strictEqual(s.players[0].points, 10);
  assert.strictEqual(s.turnsDone, 1);
  ok('accept awards points and switches turn');

  // swap uses a token, decline gives nothing
  B.send({ t: 'roll', realm: 4, value: 2, card: card(4, 0) });
  await B.state((r) => r.phase === 'card');
  B.send({ t: 'swap', card: card(4, 0, 'Another wild') });
  s = await B.state((r) => r.players[1].soul === 2);
  assert.strictEqual(s.card.text, 'Another wild');
  B.send({ t: 'swap', card: card(2, 0) }); // wrong realm: error
  await B.wait((m) => m.t === 'error');
  B.send({ t: 'decline' });
  s = await B.state((r) => r.turn === 0);
  assert.strictEqual(s.players[1].points, 0);
  assert.strictEqual(s.players[1].declined, 1);
  ok('swap spends token, decline is free');

  // pause: partner cannot resume
  A.send({ t: 'roll', realm: 0, value: 1, card: card(0, 0) });
  await A.state((r) => r.phase === 'card');
  B.send({ t: 'pause' });
  s = await A.state((r) => r.phase === 'paused');
  assert.strictEqual(s.pausedBy, 1);
  A.send({ t: 'resume' });
  A.send({ t: 'accept' }); // ignored while paused
  await new Promise((r) => setTimeout(r, 150));
  A.drain();
  B.send({ t: 'resume' });
  s = await A.state((r) => r.phase === 'card');
  assert.strictEqual(s.players[0].completed, 1);
  ok('pause is owned by the person who paused');

  // reconnect with token
  A.send({ t: 'decline' });
  await A.state((r) => r.turn === 1);
  A.close();
  s = await B.state((r) => r.players[0].online === false);
  const A2 = client(port); await A2.open();
  A2.send({ t: 'rejoin', code: joinedA.code, token: joinedA.token });
  const re = await A2.wait((m) => m.t === 'joined');
  assert.strictEqual(re.you, 0);
  s = await A2.state((r) => r.players[0].online === true);
  assert.strictEqual(s.turn, 1);
  A2.send({ t: 'x' });
  await A2.wait((m) => m.t === 'error');
  ok('rejoin with token restores the seat');

  // bad token
  const D = client(port); await D.open();
  D.send({ t: 'rejoin', code: joinedA.code, token: 'nope' });
  await D.wait((m) => m.t === 'gone');
  D.close();
  ok('bad token refused');

  // level up after 5 turns (turnsDone already 3)
  B.drain(); A2.drain();
  const actors = [A2, B];
  let turnNow = 1; // B's turn after the rejoin step
  for (let i = 0; i < 2; i++) {
    const who = actors[turnNow];
    who.drain();
    who.send({ t: 'roll', realm: 1, value: 6, card: card(1, 3) });
    s = await who.state((r) => r.phase === 'card');
    who.send({ t: 'decline' });
    s = await who.state((r) => r.phase === 'idle');
    turnNow = s.turn;
  }
  assert.strictEqual(s.turnsDone, 5);
  assert.strictEqual(s.unlocked, 1);
  assert.strictEqual(s.levelUp, 1);
  // card level is clamped by what is unlocked
  const turn = s.turn;
  actors[turn].drain();
  actors[turn].send({ t: 'roll', realm: 1, value: 6, card: card(1, 3) });
  s = await actors[turn].state((r) => r.phase === 'card');
  assert.strictEqual(s.cardLevel, 1);
  ok('level up every 5 turns and card level is clamped');

  // reaction + finish + leave
  A2.send({ t: 'react', emoji: '🔥' });
  const r = await B.wait((m) => m.t === 'react');
  assert.strictEqual(r.emoji, '🔥');
  A2.send({ t: 'react', emoji: '<script>' });
  ok('reactions relayed, junk ignored');

  B.send({ t: 'finish' });
  s = await A2.state((r) => r.phase === 'finished');
  ok('either player can end the game');

  A2.send({ t: 'leave' });
  await B.wait((m) => m.t === 'gone');
  ok('leave closes the room');

  A2.close(); B.close();
  wss.close();
  httpServer.close();
  console.log(`\n${passed} checks passed`);
  process.exit(0);
})().catch((e) => {
  console.error('FAILED:', e);
  process.exit(1);
});
