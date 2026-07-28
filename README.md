<div align="center">

# ✋ Earme

**Sign Language Dictionary Platform — Mobile App**

Interactive Indonesian Sign Language (SIBI/BISINDO) dictionary, originally built as a
Final Project (Tugas Akhir) at Politeknik TEDC Bandung — rebuilt into a full-stack
accessibility platform for the deaf community.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![GetX](https://img.shields.io/badge/State-GetX-9C27B0)
![License](https://img.shields.io/badge/license-MIT-blue)

[Backend API →](https://github.com/wiwinwidiaaan/earme-backend) · [Admin Dashboard →](https://github.com/wiwinwidiaaan/earme-admin)

</div>

---

## About

A mobile dictionary app for Indonesian Sign Language, consuming the
[Earme Laravel API](https://github.com/wiwinwidiaaan/earme-backend) for all of its
content — vocabulary, gesture videos, learning material, quizzes, and articles — rather
than bundling everything as local assets.

<!--
  📸 Add screenshots or a short screen recording once you have one, e.g.:
  <p align="center">
    <img src="docs/screenshot-home.png" width="220" />
    <img src="docs/screenshot-entry.png" width="220" />
    <img src="docs/screenshot-quiz.png" width="220" />
  </p>
-->

## Features

- ✋ **Direktori** — Kata Tanya & Kata Benda vocabulary, with video peragaan for each term
- 🔤 **Kategori** — Abjad (A–Z), Angka (1–20), and Ekspresi, each with a gesture video
- ▥ **Materi** — SIBI & BISINDO reading material
- ？ **Kuis** — shuffled multiple-choice quiz with instant right/wrong feedback and a results screen
- 📰 **Artikel** — short-form reading content
- 🎬 Custom video player (Chewie) for gesture videos, streamed from the backend
- 🔍 In-category vocabulary search

## Tech stack

| Layer           | Technology                |
| --------------- | ------------------------- |
| Framework       | Flutter                   |
| State / routing | GetX                      |
| HTTP            | Dio                       |
| Video           | `video_player` + `chewie` |
| Images          | `cached_network_image`    |
| Animation       | `flutter_animate`         |

## Design

Custom design system (teal + clay/coral palette, Poppins + Montserrat typography)
shared conceptually with the [admin dashboard](https://github.com/wiwinwidiaaan/earme-admin)
so the whole product feels cohesive — hero gradients, card-based navigation, shimmer
loading states, and an animated splash screen.

## Getting started

> Requirements: Flutter SDK, the [Earme backend](https://github.com/wiwinwidiaaan/earme-backend) running locally or deployed

```bash
flutter pub get
```

Point the app at your backend via `--dart-define` (defaults to an Android emulator
talking to `localhost`):

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000/api \
  --dart-define=STORAGE_BASE_URL=http://10.0.2.2:8000
```

For a physical device on the same network, swap `10.0.2.2` for your machine's LAN IP;
for a deployed backend, use its public URL.

> **Release builds:** make sure `android/app/src/main/AndroidManifest.xml` explicitly
> declares `<uses-permission android:name="android.permission.INTERNET"/>` — required
> for release builds since the app now streams video from the network.

## Project structure

```
lib/
  core/            # theme, API client/config
  models/          # JSON-serializable data classes
  services/        # EarmeApi - all endpoint calls
  widgets/         # AsyncView (shared loading/error/empty state)
  features/
    splash/ · home/ · category/ · entry/ · materi/ · quiz/ · artikel/
```

## Related repos

- 🔧 [earme-backend](https://github.com/wiwinwidiaaan/earme-backend) — Laravel REST API
- 🖥️ [earme-admin](https://github.com/wiwinwidiaaan/earme-admin) — Vue.js admin dashboard

## License

MIT — feel free to use this as a reference for your own projects.
