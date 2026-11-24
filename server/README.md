# API du leaderboard

## Démarrer en local

```sh
cd server
npm install
npm start
```

Le serveur écoute sur le port `3000` et conserve les meilleurs temps dans `server/scores.json`.

L’application utilise `http://localhost:3000/api` par défaut sur Linux, macOS, Windows et Flutter Web. L’émulateur Android utilise automatiquement `http://10.0.2.2:3000/api`. Sur un appareil Android physique, passez l’adresse IP locale de l’ordinateur:

```sh
flutter run --dart-define=LEADERBOARD_API_URL=http://192.168.1.10:3000/api
```

En production, hébergez l’API en HTTPS et fournissez son URL avec `--dart-define=LEADERBOARD_API_URL=https://votre-serveur/api`; le HTTP non chiffré n’est activé que dans le manifeste Android debug.

## API

- `POST /api/scores` avec `{ "pseudo": "Ada", "elapsedMs": 42000 }`: crée ou améliore le record personnel. Le pseudo est insensible à la casse pour éviter les doublons.
- `GET /api/leaderboard?limit=10`: retourne les meilleurs temps, triés du plus rapide au plus lent.
- `GET /api/leaderboard/search?pseudo=Ada`: retourne le record et le rang du joueur; `player` vaut `null` si aucun score n’existe.

Les pseudos doivent contenir 2 à 20 caractères et les temps doivent être des entiers positifs.