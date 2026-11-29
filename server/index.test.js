// Tests automatisés de l'API Node.js (classement, questions du Chapitre 2, énigmes du Chapitre 1).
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

test('sert les questions et valide leurs réponses côté serveur', async (context) => {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'questions-'));
  const questionsFile = path.join(directory, 'questions.json');
  await fs.copyFile(path.join(__dirname, 'questions.json'), questionsFile);
  const server = createApp({ questionsFile })
    .listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  context.after(async () => {
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
    await fs.rm(directory, { recursive: true, force: true });
  });

  const baseUrl = `http://127.0.0.1:${server.address().port}/api/questions`;
  const dataset = await fetch(baseUrl).then((response) => response.json());
  assert.equal(dataset.questions.length, 5);
  assert.equal('solution' in dataset.questions[0], false);

  const verify = (type, answer) => fetch(`${baseUrl}/obj-101/verify`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ type, answer }),
  }).then((response) => response.json());

  assert.deepEqual(await verify('code', 'obj-101'), { correct: true });
  assert.deepEqual(await verify('choice', 'CapteurNord = Capteur()'), { correct: true });
  assert.deepEqual(await verify('choice', 'class CapteurNord'), { correct: false });
});

test('sert le chapitre 1 et vérifie boutons et combinaisons côté serveur', async (context) => {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'chapitre1-'));
  const chapter1File = path.join(directory, 'chapitre 1.json');
  await fs.copyFile(path.join(__dirname, 'chapitre 1.json'), chapter1File);
  const server = createApp({ chapter1File }).listen(0, '127.0.0.1');
  await new Promise((resolve) => server.once('listening', resolve));
  context.after(async () => {
    await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
    await fs.rm(directory, { recursive: true, force: true });
  });

  const baseUrl = `http://127.0.0.1:${server.address().port}/api/chapitre1`;
  const chapter = await fetch(baseUrl).then((response) => response.json());
  assert.equal(chapter.manuel.pages.length, 5);
  assert.equal(chapter.demarrage.boutonsAActiver.length, 6);

  const verify = (path, body) => fetch(`${baseUrl}/${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  }).then((response) => response.json());

  assert.deepEqual(await verify('boutons/verifier', { etape: 0, bouton: 0 }), { correct: true });
  assert.deepEqual(await verify('boutons/verifier', { etape: 0, bouton: 1 }), { correct: false });
  assert.deepEqual(await verify('combinaisons/verifier', { page: 1, combinaison: ['↑', '↑', '↓'] }), { correct: true });
  assert.deepEqual(await verify('combinaisons/verifier', { page: 1, combinaison: ['↑', '↓', '↑'] }), { correct: false });
});