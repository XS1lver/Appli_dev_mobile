const express = require('express');
const fs = require('node:fs/promises');
const path = require('node:path');

const MAX_DURATION_MS = 7 * 24 * 60 * 60 * 1000;

function createApp({
  scoresFile = path.join(__dirname, 'json/scores.json'),
  questionsFile = path.join(__dirname, 'json/chapitre2.json'),
  chapter1File = path.join(__dirname, 'json/chapitre1.json'),
} = {}) {
  const app = express();
  let operationQueue = Promise.resolve();

  const withStorageLock = (operation) => {
    const result = operationQueue.then(operation);
    operationQueue = result.catch(() => {});
    return result;
  };

  async function readScores() {
    try {
      return JSON.parse(await fs.readFile(scoresFile, 'utf8'));
    } catch (error) {
      if (error.code === 'ENOENT') return [];
      throw error;
    }
  }

  async function writeScores(scores) {
    await fs.mkdir(path.dirname(scoresFile), { recursive: true });
    const temporaryFile = `${scoresFile}.tmp`;
    await fs.writeFile(temporaryFile, JSON.stringify(scores, null, 2));
    await fs.rename(temporaryFile, scoresFile);
  }

  async function readQuestions() {
    return JSON.parse(await fs.readFile(questionsFile, 'utf8'));
  }

  async function readChapter1() {
    return JSON.parse(await fs.readFile(chapter1File, 'utf8'));
  }

  app.use((request, response, next) => {
    response.set('Access-Control-Allow-Origin', '*');
    response.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    response.set('Access-Control-Allow-Headers', 'Content-Type');
    if (request.method === 'OPTIONS') return response.sendStatus(204);
    next();
  });
  app.use(express.json({ limit: '10kb' }));

  app.get('/api/questions', async (request, response, next) => {
    try {
      const questions = await readQuestions();
      response.json({
        questions: questions.map(({ solution, ...question }) => question),
      });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/questions/:id/verify', async (request, response, next) => {
    const { type, answer } = request.body ?? {};
    if (!['code', 'choice'].includes(type) || typeof answer !== 'string') {
      return response.status(400).json({ error: 'La réponse fournie est invalide.' });
    }

    try {
      const questions = await readQuestions();
      const question = questions.find((entry) => entry.id === request.params.id);
      if (!question) return response.status(404).json({ error: 'Question introuvable.' });

      const correct = type === 'code'
        ? answer.trim().toUpperCase() === question.code.toUpperCase()
        : answer === question.solution;
      response.json({ correct });
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/chapitre1', async (request, response, next) => {
    try {
      response.json(await readChapter1());
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/chapitre1/boutons/verifier', async (request, response, next) => {
    const { etape, bouton } = request.body ?? {};
    if (!Number.isInteger(etape) || !Number.isInteger(bouton)) {
      return response.status(400).json({ error: 'La commande fournie est invalide.' });
    }

    try {
      const { demarrage } = await readChapter1();
      if (
        etape < 0 || etape >= demarrage.boutonsAActiver.length ||
        bouton < 0 || bouton >= demarrage.nombreBoutons
      ) {
        return response.status(400).json({ error: 'La commande fournie est invalide.' });
      }
      response.json({ correct: demarrage.boutonsAActiver[etape] === bouton });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/chapitre1/combinaisons/verifier', async (request, response, next) => {
    const { page, combinaison } = request.body ?? {};
    if (!Number.isInteger(page) || !Array.isArray(combinaison)) {
      return response.status(400).json({ error: 'La combinaison fournie est invalide.' });
    }

    try {
      const { manuel } = await readChapter1();
      if (page < 1 || page >= manuel.pages.length || !combinaison.every((item) => typeof item === 'string')) {
        return response.status(400).json({ error: 'La combinaison fournie est invalide.' });
      }
      response.json({ correct: JSON.stringify(combinaison) === JSON.stringify(manuel.combinaisons[page - 1]) });
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/leaderboard', async (request, response, next) => {
    try {
      const requestedLimit = Number.parseInt(request.query.limit, 10) || 10;
      const limit = Math.min(Math.max(requestedLimit, 1), 100);
      const scores = await withStorageLock(readScores);
      scores.sort((left, right) => left.elapsedMs - right.elapsedMs);
      response.json({ scores: scores.slice(0, limit) });
    } catch (error) {
      next(error);
    }
  });

  app.get('/api/leaderboard/search', async (request, response, next) => {
    const pseudo = typeof request.query.pseudo === 'string'
      ? request.query.pseudo.trim()
      : '';
    if (!pseudo) {
      return response.status(400).json({ error: 'Le paramètre pseudo est requis.' });
    }

    try {
      const scores = await withStorageLock(readScores);
      const score = scores.find(
        (entry) => entry.pseudo.toLocaleLowerCase('fr-FR') === pseudo.toLocaleLowerCase('fr-FR'),
      );
      if (!score) return response.json({ player: null });

      const rank = scores
        .slice()
        .sort((left, right) => left.elapsedMs - right.elapsedMs)
        .findIndex((entry) => entry.pseudo.toLocaleLowerCase('fr-FR') === score.pseudo.toLocaleLowerCase('fr-FR')) + 1;
      response.json({ player: { ...score, rank } });
    } catch (error) {
      next(error);
    }
  });

  app.post('/api/scores', async (request, response, next) => {
    const pseudo = typeof request.body?.pseudo === 'string'
      ? request.body.pseudo.trim()
      : '';
    const elapsedMs = request.body?.elapsedMs;
    if (pseudo.length < 2 || pseudo.length > 20 || /[\u0000-\u001f]/.test(pseudo)) {
      return response.status(400).json({ error: 'Le pseudo doit contenir 2 à 20 caractères.' });
    }
    if (!Number.isSafeInteger(elapsedMs) || elapsedMs < 1 || elapsedMs > MAX_DURATION_MS) {
      return response.status(400).json({ error: 'Le temps de partie est invalide.' });
    }

    try {
      const score = await withStorageLock(async () => {
        const scores = await readScores();
        const existingIndex = scores.findIndex(
          (entry) => entry.pseudo.toLocaleLowerCase('fr-FR') === pseudo.toLocaleLowerCase('fr-FR'),
        );
        const current = existingIndex === -1 ? null : scores[existingIndex];
        const record = current && current.elapsedMs <= elapsedMs
          ? current
          : { pseudo, elapsedMs, updatedAt: new Date().toISOString() };

        if (!current || record !== current) {
          if (existingIndex === -1) scores.push(record);
          else scores[existingIndex] = record;
          await writeScores(scores);
        }
        return record;
      });
      response.status(201).json({ score });
    } catch (error) {
      next(error);
    }
  });

  app.use((error, request, response, next) => {
    if (response.headersSent) return next(error);
    response.status(500).json({ error: 'Erreur interne du serveur.' });
  });

  return app;
}

if (require.main === module) {
  const port = Number(process.env.PORT) || 3000;
  createApp().listen(port, '0.0.0.0', () => {
    console.log(`Leaderboard API disponible sur le port ${port}`);
  });
}

module.exports = { createApp };