# 🛍️ MarketMate

<p align="center">
  <!-- LOGO PLACEHOLDER -->
  <img src="assets/images/logo.png" alt="MarketMate Logo" width="180" />
  <br/>
  <em>[ Replace with your actual logo — recommended size: 512×512px PNG with transparent background ]</em>
</p>

<p align="center">
  <b>A peer-to-peer marketplace app built with Flutter & Dart</b><br/>
  Buy and sell anything — anyone with an account can list items in seconds.
</p>

---

## 📸 Screenshots

<p align="center">
  <!-- SCREENSHOT 1 PLACEHOLDER -->
  <img src="assets/screenshots/home_feed.jpg" alt="Home Feed" width="220"/>
  &nbsp;&nbsp;&nbsp;
  <!-- SCREENSHOT 2 PLACEHOLDER -->
  <img src="assets/screenshots/item_detail.jpg" alt="Item Detail" width="220"/>
  &nbsp;&nbsp;&nbsp;
  <!-- SCREENSHOT 3 PLACEHOLDER -->
  <img src="assets/screenshots/sell_item.png" alt="Sell Item" width="220"/>
</p>

<p align="center">
  <em>[ Replace the above with screenshots from your running emulator or device ]</em><br/>
  <sub>Tip: Run the app → take emulator screenshots → save to <code>assets/screenshots/</code></sub>
</p>

---

## 📖 About

**MarketMate** is a class project demonstrating a fully functional peer-to-peer marketplace built entirely with Flutter and Dart. Any registered user can post items for sale, browse listings from others, and manage their own store — all stored locally using **SQLite** via the `sqflite` package.

---

## ✨ Features

- 🔐 **User Authentication** — Register & login with local account storage
- 🏪 **Sell Items** — Any logged-in user can list items with a title, description, price & category
- 🔍 **Browse Listings** — Scrollable home feed showing all available items from all sellers
- 📦 **Item Detail View** — Full item page with seller info and contact option
- 👤 **My Listings** — Each user can view, edit, and delete their own posts
- 💾 **SQLite Storage** — All data stored on-device using `sqflite` — no internet required
- 📱 **Cross-platform** — Runs on Android & iOS from a single codebase

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x |
| Language | Dart |
| Local Database | SQLite (`sqflite`) |
| State Management | `setState` / `Provider` |
| Navigation | Flutter Navigator 2.0 |
| Image Handling | `image_picker` |

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`
- Android Studio / Xcode (for emulator)

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-username/marketmate.git
cd marketmate

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run
```

> **Note:** No backend or API keys required — SQLite handles all persistence locally.

---

## 📁 Project Structure

```
lib/
├── main.dart                  # App entry point
├── db/
│   └── database_helper.dart   # SQLite setup & queries
├── models/
│   ├── user.dart              # User model
│   └── item.dart              # Item / listing model
├── screens/
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── home_screen.dart       # Browse all listings
│   ├── item_detail_screen.dart
│   ├── sell_item_screen.dart  # Create a new listing
│   └── my_listings_screen.dart
└── widgets/
    └── item_card.dart         # Reusable listing card
```

---

## 🗃️ Database Schema

```sql
-- Users table
CREATE TABLE users (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  name     TEXT NOT NULL,
  email    TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL
);

-- Items / listings table
CREATE TABLE items (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  seller_id   INTEGER NOT NULL,
  title       TEXT NOT NULL,
  description TEXT,
  price       REAL NOT NULL,
  category    TEXT,
  image_path  TEXT,
  created_at  TEXT DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (seller_id) REFERENCES users(id)
);
```

---

## 👥 Team / Author

| Name | Role |
|---|---|
| Your Name | Developer |

*This project was built as a class presentation demo.*

---

## 📄 License

This project is for academic/educational use only.
