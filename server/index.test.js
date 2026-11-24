const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const test = require('node:test');
const { createApp } = require('./index');

test('enregistre le meilleur temps et permet de rechercher un joueur', async (context) => {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'leaderboard-'));
  const server = createApp({ scoresFile: path.join(directory, 'scores.json') })
    .listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  context.after(async () => {
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
    await fs.rm(directory, { recursive: true, force: true });
  });

  const baseUrl = `http://127.0.0.1:${server.address().port}`;
  const submit = (elapsedMs) => fetch(`${baseUrl}/api/scores`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pseudo: 'Ada', elapsedMs }),
  });

  assert.equal((await submit(12000)).status, 201);
  assert.equal((await submit(15000)).status, 201);

  const leaderboard = await fetch(`${baseUrl}/api/leaderboard`).then((response) => response.json());
  assert.equal(leaderboard.scores.length, 1);
  assert.equal(leaderboard.scores[0].elapsedMs, 12000);

  const search = await fetch(`${baseUrl}/api/leaderboard/search?pseudo=ada`)
    .then((response) => response.json());
  assert.equal(search.player.pseudo, 'Ada');
  assert.equal(search.player.rank, 1);
});

test('rejette un temps invalide', async (context) => {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'leaderboard-'));
  const server = createApp({ scoresFile: path.join(directory, 'scores.json') })
    .listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  context.after(async () => {
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
    await fs.rm(directory, { recursive: true, force: true });
  });

  const response = await fetch(`http://127.0.0.1:${server.address().port}/api/scores`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ pseudo: 'Ada', elapsedMs: -1 }),
  });
  assert.equal(response.status, 400);
});