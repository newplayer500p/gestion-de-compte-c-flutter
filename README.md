# Gestion de Compte

Un projet complet de gestion de comptes utilisateur combinant une application mobile **Flutter** (frontend) et un serveur **C++ moderne** (backend). Ce projet a pour objectif de démontrer les bonnes pratiques en développement full-stack : architecture modulaire, gestion d'authentification JWT, persistence de données, et interface utilisateur intuitive.

## 📋 Table des matières

- [Aperçu](#aperçu)
- [Architecture générale](#architecture-générale)
- [Structure du dépôt](#structure-du-dépôt)
- [Frontend (Flutter/Dart)](#frontend-flutterdart)
- [Backend (C++)](#backend-c)
- [Prérequis](#prérequis)
- [Installation et exécution](#installation-et-exécution)
- [Technologies utilisées](#technologies-utilisées)
- [Features implémentées](#features-implémentées)
- [Tests](#tests)
- [Contribuer](#contribuer)
- [Licence](#licence)

---

## 🎯 Aperçu

Ce projet fournit une **plateforme de gestion de comptes bancaires/personnels** avec :

- **Interface mobile intuitive** (Flutter) - UI/UX moderne avec support du dark mode
- **API REST sécurisée** (C++ moderne) - gestion d'authentification JWT, hachage des mots de passe
- **Gestion des transactions** - dépôts, retraits, transferts entre comptes
- **Génération de QR codes** - codes de paiement pour les transactions
- **Persistent local** - stockage sécurisé des tokens et préférences utilisateur
- **Logs et audits** - traçabilité des opérations

---

## 🏗️ Architecture générale

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter Frontend                          │
│  (UI/UX, State Management avec Riverpod, Local Storage)     │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTP/REST
                         ▼
┌─────────────────────────────────────────────────────────────┐
│           C++ Backend (Modern C++17 / REST API)            │
│  (Auth, Transactions, DB MySQL, Logging)                    │
└─────────────────────────────────────────────────────────────┘
```

### Flux d'authentification
1. L'utilisateur se connecte via Flutter
2. Credentials envoyées au backend
3. Backend valide et génère un JWT
4. JWT stocké localement (secure storage)
5. Requêtes ultérieures inclus le JWT dans les headers

---

## 📁 Structure du dépôt

```
gestion-de-compte/
├── front_end/                    # Application Flutter
│   ├── lib/
│   │   ├── main.dart            # Entrée principale, thème (light/dark)
│   │   ├── routes.dart          # Définition des routes de l'app
│   │   ├── config/              # Configuration app (API base URL, etc)
│   │   ├── models/              # Modèles Dart (User, Account, Transaction)
│   │   ├── providers/           # Providers Riverpod (state management)
│   │   │   └── theme_provider.dart   # Gestion du thème light/dark
│   │   ├── service/             # Services API (dio pour HTTP)
│   │   ├── view/                # Écrans de l'application
│   │   │   ├── connexion/       # Login/Signup
│   │   │   ├── dashBoard/       # Accueil & Dashboard principal
│   │   │   ├── depot/           # Page dépôt (versement)
│   │   │   ├── retrait/         # Page retrait (retrait argent)
│   │   │   ├── transfer/        # Page transfert (transfert entre comptes)
│   │   │   ├── compte/          # Gestion du compte utilisateur
│   │   │   ├── scanner/         # Scanner QR code
│   │   │   ├── code/            # Affichage QR code personnel
│   │   │   ├── log/             # Historique des transactions
│   │   │   └── profile/         # Profil utilisateur
│   │   ├── widget/              # Widgets réutilisables
│   │   └── utils/               # Utilitaires
│   ├── pubspec.yaml             # Dépendances Flutter
│   ├── pubspec.lock             # Lock des dépendances
│   ├── analysis_options.yaml    # Lint rules
│   └── README.md
│
├── back_end/                     # Serveur C++
│   ├── CMakeLists.txt           # Configuration CMake
│   ├── src/
│   │   ├── main.cpp             # Entrée serveur, gestion exceptions globales
│   │   ├── app/
│   │   │   ├── run_server.cpp   # Setup serveur HTTP (port, CORS)
│   │   │   ├── routes.cpp       # Déclaration routes REST
│   │   │   └── middleware.cpp   # Middleware JWT, logging
│   │   ├── controllers/         # Handlers des requêtes HTTP
│   │   │   ├── auth_controller.cpp       # POST /login, /register
│   │   │   ├── accounts_controller.cpp   # GET /accounts, /accounts/:id
│   │   │   └── transactions_controller.cpp # POST /transfer, /deposit, /withdraw
│   │   ├── services/            # Logique métier
│   │   │   ├── auth_service.cpp         # Hachage pwd, JWT
│   │   │   ├── account_service.cpp      # Logique comptes (solde, vérifs)
│   │   │   └── transaction_service.cpp  # Logique transactions
│   │   ├── repos/               # Couche données
│   │   │   ├── db.cpp           # Wrapper MySQL/SQLite
│   │   │   └── account_repo.cpp # CRUD comptes
│   │   ├── models/              # Structures de données
│   │   │   ├── user.hpp         # User model
│   │   │   ├── account.hpp      # Account model
│   │   │   └── transaction.hpp  # Transaction model
│   │   ├── utils/               # Utilitaires
│   │   │   ├── json_utils.hpp   # Conversion model ↔ JSON
│   │   │   ├── config.hpp       # Config environnement (port, secret JWT)
│   │   │   └── password.hpp     # Hash/Verify passwords
│   │   └── scripts/             # Scripts utilitaires
│   │       └── init_db.sql      # Création tables DB
│   ├── structur.txt             # Documentation structure projet
│   └── .gitignore
│
├── .vscode/                     # Configuration VS Code
├── README.md                    # Ce fichier
└── .gitignore                   # Ignore patterns globaux
```

---

## 🎨 Frontend (Flutter/Dart)

### Dépendances principales

```yaml
# État management & Données
flutter_riverpod: ^2.6.1        # Gestion d'état réactive
hive: ^2.2.3                    # Base données locale
hive_flutter: ^1.1.0            # Intégration Hive

# Réseau
dio: ^5.9.0                     # Client HTTP
json_serializable: ^6.9.5       # Sérialisation JSON

# Sécurité
flutter_secure_storage: ^8.0.0  # Stockage sécurisé (tokens)

# QR Code
mobile_scanner: ^3.0.0          # Scanner QR codes
qr_flutter: ^4.1.0              # Génération QR codes
qr: ^3.0.1

# Autres
shared_preferences: ^2.1.1      # Thème persistant
image_picker: ^1.2.0            # Sélection images
intl: ^0.20.2                   # Internationalisation
```

### Fonctionnalités implémentées

- ✅ **Authentification** : Login/Signup avec validation
- ✅ **Dark Mode** : Basé sur `shared_preferences` et Riverpod
- ✅ **Dashboard** : Vue d'ensemble du compte avec actions rapides
- ✅ **Transactions** : Dépôt, retrait, transfert
- ✅ **QR Codes** : Génération et scan pour les paiements
- ✅ **Historique** : Logs détaillés des transactions
- ✅ **Profil** : Gestion des informations utilisateur
- ✅ **Stockage sécurisé** : JWT en `flutter_secure_storage`

### Écrans principaux

| Route | Écran | Description |
|-------|-------|-------------|
| `/` | `AccueilPage` | Splash/Welcome screen |
| `/login` | `ConnexionPage` | Formulaire connexion |
| `/signup` | `InscriptionPage` | Formulaire inscription |
| `/home` | `DashboardPage` | Tableau de bord principal |
| `/depot` | `DepotPage` | Effectuer un versement |
| `/retrait` | `RetraitPage` | Effectuer un retrait |
| `/transfert` | `TransferPage` | Transfert entre comptes |
| `/compte` | `ComptePage` | Gestion du compte |
| `/scanner` | `QrCodePage` | Scanner QR code |
| `/code` | `CodePage` | Affichage du QR code perso |
| `/log` | `LogPage` | Historique transactions |

---

## ⚙️ Backend (C++)

### Architecture REST API

```
POST   /auth/login               # Authentification (retour JWT)
POST   /auth/register            # Création compte
GET    /accounts                 # Lister les comptes (JWT requis)
GET    /accounts/:id             # Détails d'un compte
POST   /transactions/deposit     # Dépôt
POST   /transactions/withdraw    # Retrait
POST   /transactions/transfer    # Transfert
GET    /transactions             # Historique
GET    /logs                     # Logs serveur
```

### Dépendances principales

- **nlohmann_json** : Sérialisation JSON
- **OpenSSL** : Cryptographie (JWT, HTTPS)
- **MySQL Connector/C++** : Accès à MySQL
- **argon2** : Hachage sécurisé des passwords

### Modèles de données

#### User
```cpp
struct User {
    int id;
    std::string username;
    std::string email;
    std::string password_hash;
    std::string created_at;
};
```

#### Account
```cpp
struct Account {
    int id;
    int user_id;
    std::string account_number;
    double balance;
    std::string currency;
    std::string created_at;
};
```

#### Transaction
```cpp
struct Transaction {
    int id;
    int account_id;
    std::string type;      // "deposit", "withdraw", "transfer"
    double amount;
    std::string timestamp;
    std::string description;
};
```

### Services principaux

- **auth_service** : Gestion authentification, JWT, hachage passwords
- **account_service** : Logique métier comptes (création, validation solde)
- **transaction_service** : Enregistrement et validation transactions
- **log_service** : Audit et traçabilité

---

## 📋 Prérequis

### Frontend (Flutter)

- **Flutter** (version stable `^3.7.2`)
  - Installation : https://docs.flutter.dev/get-started/install
- **Dart** (inclus avec Flutter)
- Un **simulateur/émulateur** ou **appareil mobile** configuré

#### Pour builds spécifiques:
- **iOS** : macOS + Xcode (build iOS)
- **Android** : Android Studio ou SDK commandline

### Backend (C++)

- **CMake** `>= 3.16`
- **Compilateur C++** supportant C++17 ou supérieur
  - MSVC (Windows 10+)
  - GCC (Linux)
  - Clang (macOS/Linux)
- **MySQL** 5.7+ ou compatible
- **vcpkg** (gestionnaire de packages C++)
  - Installation : https://github.com/Microsoft/vcpkg

#### Dépendances à installer avec vcpkg:
```bash
./vcpkg install nlohmann-json:x64-windows
./vcpkg install openssl:x64-windows
./vcpkg install mysql-connector-cpp:x64-windows
./vcpkg install argon2:x64-windows
```

---

## 🚀 Installation et exécution

### Frontend (Flutter)

```bash
# 1. Cloner le dépôt
git clone https://github.com/newplayer500p/gestion-de-compte.git
cd gestion-de-compte

# 2. Se positionner dans front_end
cd front_end

# 3. Récupérer les dépendances
flutter pub get

# 4. Lancer l'application (sur simulateur/appareil)
flutter run

# 5. (Optionnel) Build release
# Android:
flutter build apk --release

# iOS:
flutter build ios --release
```

### Backend (C++)

```bash
# 1. Se positionner dans back_end
cd back_end

# 2. Créer répertoire build
mkdir build
cd build

# 3. Générer fichiers CMake (sur Windows avec vcpkg)
cmake -DCMAKE_TOOLCHAIN_FILE="D:\INSTALLER\vcpkg\scripts\buildsystems\vcpkg.cmake" ..

# 4. Compiler
cmake --build . --config Release

# 5. Lancer le serveur
./server
# ou sur Windows:
.\Release\server.exe
```

### Configuration environment

Créer un fichier `.env` ou configurer les variables:

```bash
# Backend
SERVER_PORT=8080
JWT_SECRET=your-super-secret-key
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=yourpassword
DB_NAME=gestion_compte

# Frontend (dans lib/config/api_config.dart)
API_BASE_URL=http://localhost:8080
```

---

## 💻 Technologies utilisées

### Frontend
- **Flutter 3.7+** : Framework UI multi-plateforme
- **Dart** : Langage de programmation
- **Riverpod** : Gestion d'état moderne
- **Dio** : Client HTTP
- **Hive** : Base données locale NoSQL
- **Flutter Secure Storage** : Stockage sécurisé

### Backend
- **C++17** : Langage système moderne
- **CMake** : Système de build
- **nlohmann/json** : Sérialisation JSON
- **OpenSSL** : Cryptographie
- **MySQL** : Base données
- **argon2** : Hachage passwords

### DevOps & Tools
- **Git** : Contrôle version
- **GitHub** : Hébergement
- **VS Code** : Éditeur recommandé

---

## ✨ Features implémentées

### Phase 1 (Actuel)
- ✅ Système d'authentification (login/signup)
- ✅ Gestion de comptes utilisateur
- ✅ Transactions (dépôt, retrait, transfert)
- ✅ QR codes pour paiements
- ✅ Historique des transactions
- ✅ Sécurité JWT

### Phase 2 (À venir)
- 📋 Notifications push
- 📋 Importation de relevés bancaires
- 📋 Graphiques et statistiques
- 📋 Budgets et catégories de dépenses
- 📋 Multi-devise support
- 📋 API webhooks

---

## 🧪 Tests

### Tests Frontend (Flutter)

```bash
cd front_end

# Exécuter tous les tests
flutter test

# Avec couverture
flutter test --coverage

# Test spécifique
flutter test test/services/auth_service_test.dart
```

### Tests Backend (C++)

```bash
cd back_end

# Avec CMake/CTest
ctest --output-on-failure

# Ou utiliser un framework comme Google Test
cmake -DENABLE_TESTING=ON ..
```

> 📝 **À faire** : Ajouter des tests unitaires et d'intégration

---

## 🤝 Contribuer

Les contributions sont bienvenues ! Pour contribuer :

1. **Fork** le dépôt
2. **Créer une branche** de fonctionnalité
   ```bash
   git checkout -b feat/ma-fonctionnalite
   ```
3. **Faire vos changements** et **committer**
   ```bash
   git commit -m "feat: description claire du changement"
   ```
4. **Ouvrir une Pull Request** contre `main`
   ```bash
   git push origin feat/ma-fonctionnalite
   ```

### Guidelines

- ✅ Code lisible et commenté
- ✅ Tests pour nouvelles features
- ✅ Respecter la structure du projet
- ✅ Messages de commit explicites
- ✅ Linter warnings résolus (`flutter analyze`)

---

## 📄 Licence

Ce dépôt n'inclut pas de fichier de licence pour l'instant.

**Options recommandées** :
- **MIT License** : Permissive, usage commercial libre
- **GPL v3** : Code ouvert obligatoire
- **Apache 2.0** : Approche équilibrée

Pour ajouter une licence, créez un fichier `LICENSE` à la racine avec le texte complet.

---

## 📞 Support & Questions

- **Issues** : Signaler des bugs via les [GitHub Issues](https://github.com/newplayer500p/gestion-de-compte/issues)
- **Discussions** : Questions générales dans [Discussions](https://github.com/newplayer500p/gestion-de-compte/discussions)
- **Documentation** : Flutter https://docs.flutter.dev | C++ https://isocpp.org

---

## 📈 Roadmap

- [ ] Mise en place de tests complets
- [ ] Documentation API (Swagger/OpenAPI)
- [ ] Docker setup (frontend + backend)
- [ ] CI/CD avec GitHub Actions
- [ ] Performance optimizations
- [ ] Métriques et monitoring

---

**Dernière mise à jour** : 19 juillet 2026  
**Version** : 1.0.0 (Beta)
