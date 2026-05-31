# CrexScore 🏏

> The Ultimate Cricket Social Ecosystem — CricHeroes + Instagram + ESPN Cricinfo

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20.x-339933?logo=node.js)](https://nodejs.org)
[![MongoDB](https://img.shields.io/badge/MongoDB-Atlas-47A248?logo=mongodb)](https://mongodb.com)

---

## Features

- **Live Ball-by-Ball Scoring** — offline-first, auto-sync when online
- **Player Statistics** — batting, bowling, fielding, career analytics
- **Tournament Management** — points table, fixtures, knockout brackets
- **Team Management** — create teams, manage players, batting orders
- **Social Feed** — posts, likes, comments, follow players
- **Achievement Badges** — Century, 5-Wicket Haul, MVP, Orange Cap & more
- **Real-time Sync** — Socket.IO for live score broadcasting

---

## Tech Stack

| Layer | Tech |
|---|---|
| Frontend | Flutter (Dart), Riverpod, GoRouter, Freezed, Hive |
| Backend | Node.js, Express.js |
| Database | MongoDB Atlas |
| Auth | JWT (access + refresh tokens) |
| Real-time | Socket.IO |
| Storage | Cloudinary |

---

## Project Structure

```
crexscore/
├── lib/
│   ├── core/           # Theme, Router, Network, Storage, Constants
│   ├── features/
│   │   ├── auth/       # Login, Register, Forgot Password
│   │   ├── home/       # Social feed, Stats card, Achievements
│   │   ├── cricket/
│   │   │   ├── matches/      # Match list, detail, creation
│   │   │   ├── scoring/      # Live scoring engine
│   │   │   ├── tournaments/  # Tournament management
│   │   │   └── teams/        # Team management
│   │   ├── stats/      # Player stats, Leaderboards, Charts
│   │   └── profile/    # Profile, Settings, Edit profile
│   └── shared/
│       ├── widgets/    # CrexButton, CrexCard, CrexBadge, Shimmer
│       └── animations/
└── backend/
    └── src/
        ├── models/     # User, Match, Team, Tournament, Post, Notification
        ├── controllers/
        ├── routes/
        ├── middleware/ # JWT auth, validation, error handler
        └── socket/     # Socket.IO handler
```

---

## Getting Started

### Flutter App

```bash
# Install dependencies
flutter pub get

# Generate Freezed + Riverpod code
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run
```

### Backend

```bash
cd backend

# Install dependencies
npm install

# Set up environment
cp .env.example .env
# Edit .env with your MongoDB URI, JWT secrets, Cloudinary keys

# Start dev server
npm run dev
```

The API will be available at `http://localhost:3000/api/v1`

---

## Design System

| Token | Value |
|---|---|
| Background | `#0D1117` |
| Card | `#161B22` |
| Primary (Green) | `#00E676` |
| Secondary (Blue) | `#00B0FF` |
| Error | `#FF5252` |
| Font — Display | Rajdhani |
| Font — Body | Inter |

---

## API Endpoints

| Method | Route | Description |
|---|---|---|
| POST | `/api/v1/auth/register` | Register user |
| POST | `/api/v1/auth/login` | Login |
| GET | `/api/v1/users/me` | Get current user |
| GET | `/api/v1/matches` | List matches |
| POST | `/api/v1/matches` | Create match |
| POST | `/api/v1/matches/:id/ball` | Record a ball |
| GET | `/api/v1/posts/feed` | Social feed |
| GET | `/api/v1/stats/leaderboard` | Rankings |

---

## License

MIT © 2025 CrexScore
