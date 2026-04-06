# 🗺️ MarketMate — Build Plan

> **Project Type:** Class Presentation Demo  
> **Stack:** Flutter · Dart · SQLite (`sqflite`)  
> **Scope:** Single-device, no external backend  
> **Estimated Total Time:** ~3–5 days (part-time)

---

## 🎯 Goals

1. Allow any user to register an account and log in
2. Allow logged-in users to post items for sale
3. Allow all users to browse and view item listings
4. Keep everything local — SQLite only, no internet needed
5. Produce a clean, presentable UI for the class demo

---

## 📋 Phases

---

### Phase 1 — Project Setup
**Estimated time: 2–3 hours**

- [ ] Create Flutter project: `flutter create marketmate`
- [ ] Add dependencies to `pubspec.yaml`:
  ```yaml
  dependencies:
    sqflite: ^2.3.0
    path: ^1.9.0
    provider: ^6.1.0
    image_picker: ^1.0.7
    intl: ^0.19.0
  ```
- [ ] Set up folder structure (`db/`, `models/`, `screens/`, `widgets/`)
- [ ] Add placeholder assets folders (`assets/images/`, `assets/screenshots/`)
- [ ] Configure `pubspec.yaml` assets section
- [ ] Run `flutter pub get` and confirm app launches

---

### Phase 2 — Database Layer
**Estimated time: 3–4 hours**

- [ ] Create `db/database_helper.dart`
  - [ ] Initialize SQLite database with `sqflite`
  - [ ] Create `users` table on first launch
  - [ ] Create `items` table on first launch
- [ ] Implement User CRUD methods:
  - [ ] `insertUser(User user)`
  - [ ] `getUserByEmail(String email)`
  - [ ] `getUserById(int id)`
- [ ] Implement Item CRUD methods:
  - [ ] `insertItem(Item item)`
  - [ ] `getAllItems()` — for home feed
  - [ ] `getItemsByUser(int sellerId)` — for My Listings
  - [ ] `updateItem(Item item)`
  - [ ] `deleteItem(int id)`
- [ ] Test all queries with debug print statements

---

### Phase 3 — Models
**Estimated time: 1–2 hours**

- [ ] Create `models/user.dart`
  ```dart
  class User {
    int? id;
    String name;
    String email;
    String password; // plain text fine for demo
  }
  ```
- [ ] Create `models/item.dart`
  ```dart
  class Item {
    int? id;
    int sellerId;
    String title;
    String description;
    double price;
    String category;
    String? imagePath;
    String createdAt;
  }
  ```
- [ ] Add `toMap()` and `fromMap()` methods to each model

---

### Phase 4 — Authentication Screens
**Estimated time: 3–4 hours**

- [ ] **Register Screen** (`screens/register_screen.dart`)
  - [ ] Fields: Name, Email, Password, Confirm Password
  - [ ] Validate inputs (non-empty, email format, passwords match)
  - [ ] Insert user into DB → navigate to Home on success
  - [ ] Show error snackbar if email already exists

- [ ] **Login Screen** (`screens/login_screen.dart`)
  - [ ] Fields: Email, Password
  - [ ] Query DB → compare credentials
  - [ ] Store logged-in user in a simple session (e.g. static variable or Provider)
  - [ ] Navigate to Home on success

- [ ] **Session Management**
  - [ ] Store `currentUser` globally (static field or Provider)
  - [ ] Add logout option that clears session and returns to Login

---

### Phase 5 — Home Feed Screen
**Estimated time: 2–3 hours**

- [ ] **Home Screen** (`screens/home_screen.dart`)
  - [ ] Fetch all items from DB on `initState()`
  - [ ] Display items in a `GridView` or `ListView`
  - [ ] Each card shows: image/placeholder, title, price, seller name
  - [ ] Pull-to-refresh support
  - [ ] Tapping a card navigates to Item Detail Screen
  - [ ] Bottom nav bar: Home | Sell | My Listings | Logout

---

### Phase 6 — Item Detail Screen
**Estimated time: 2 hours**

- [ ] **Item Detail Screen** (`screens/item_detail_screen.dart`)
  - [ ] Show full item info: image, title, description, price, category
  - [ ] Show seller name
  - [ ] Show posted date (formatted with `intl`)
  - [ ] "Contact Seller" button (can show seller email in a dialog for demo)

---

### Phase 7 — Sell Item Screen
**Estimated time: 3 hours**

- [ ] **Sell Item Screen** (`screens/sell_item_screen.dart`)
  - [ ] Fields: Title, Description, Price, Category (dropdown)
  - [ ] Optional image picker from gallery (`image_picker`)
  - [ ] Validate all required fields before saving
  - [ ] Insert item into DB with current user's ID as `seller_id`
  - [ ] Navigate back to Home on success with success snackbar

---

### Phase 8 — My Listings Screen
**Estimated time: 2–3 hours**

- [ ] **My Listings Screen** (`screens/my_listings_screen.dart`)
  - [ ] Fetch items where `seller_id == currentUser.id`
  - [ ] Show "No listings yet" empty state if none
  - [ ] Each item has Edit and Delete actions
  - [ ] Delete: confirm dialog → remove from DB → refresh list
  - [ ] Edit: navigate to a pre-filled Sell Item screen in edit mode

---

### Phase 9 — Polish & UI Refinement
**Estimated time: 3–4 hours**

- [ ] Add a consistent color scheme / theme in `main.dart`
- [ ] Add app logo to Login and Register screens
- [ ] Add loading indicators while DB queries run
- [ ] Handle empty states gracefully (no items, no listings)
- [ ] Add form validation error messages inline (not just snackbars)
- [ ] Test full user flow end-to-end on emulator:
  - Register → Login → Browse → Post Item → View Own Listing → Delete → Logout

---

### Phase 10 — Presentation Prep
**Estimated time: 1–2 hours**

- [ ] Take 3 screenshots from emulator for README
  1. Home feed with a few listings
  2. Item detail page
  3. Sell item form
- [ ] Add screenshots to `assets/screenshots/` and update `README.md`
- [ ] Add logo to `assets/images/` and update `README.md`
- [ ] Do a final clean run: `flutter clean && flutter pub get && flutter run`
- [ ] Prepare a short live demo flow for class (2–3 minutes):
  1. Register a new account
  2. Post an item for sale
  3. Log in as a second user (pre-seeded) and browse the listing

---

## 🗓️ Suggested Timeline

| Day | Focus |
|---|---|
| Day 1 | Phase 1 + 2 + 3 (Setup, DB, Models) |
| Day 2 | Phase 4 (Auth screens) |
| Day 3 | Phase 5 + 6 (Home feed + Item detail) |
| Day 4 | Phase 7 + 8 (Sell + My Listings) |
| Day 5 | Phase 9 + 10 (Polish + Screenshots + Presentation) |

---

## ⚠️ Known Limitations (for presentation, mention these)

- Passwords stored as plain text — acceptable for local demo only
- No real-time updates — must manually refresh to see new listings
- Images stored as file paths — may break if device path changes
- SQLite is device-local — no sharing between devices
- No chat or payment system — contact is simulated

---

## 🔮 Future Improvements (mention as "next steps")

- Replace SQLite with Firebase Firestore for real backend
- Add Firebase Auth for secure authentication
- Add image upload to Firebase Storage / Cloudinary
- Add in-app messaging between buyer and seller
- Add search and filter functionality
- Deploy as a web app using Flutter Web

---

*Build plan created for class presentation purposes.*
