# Gestion de Compte

Application complète de gestion de comptes bancaires/personnels combinant une application mobile **Flutter** et un serveur **C++ moderne**.

## 📋 Description

Plateforme sécurisée permettant de :
- ✅ S'authentifier (Login/Signup)
- ✅ Gérer ses comptes et consulter le solde
- ✅ Effectuer des transactions (dépôt, retrait, transfert)
- ✅ Générer et scanner des QR codes pour les paiements
- ✅ Consulter l'historique des transactions
- ✅ Utiliser le dark mode

## 🏗️ Architecture

```
Flutter Frontend ↔ HTTP/REST ↔ C++ Backend + MySQL
```

- **Frontend** : Interface mobile Flutter (Riverpod, Dio, Hive)
- **Backend** : API REST C++17 (JWT, authentification, transactions)
- **Base de données** : MySQL

## 📁 Structure

```
gestion-de-compte/
├── front_end/          # Application Flutter
│   ├── lib/            # Code source (screens, services, models)
│   └── pubspec.yaml    # Dépendances
├── back_end/           # Serveur C++
│   ├── src/            # Code source (controllers, services, models)
│   └── CMakeLists.txt  # Configuration build
└── README.md
```

## 🚀 Quick Start

### Frontend (Flutter)
```bash
cd front_end
flutter pub get
flutter run
```

### Backend (C++)
```bash
cd back_end
mkdir build && cd build
cmake ..
cmake --build . --config Release
./server
```

## 💻 Technologies

**Frontend :** Flutter, Dart, Riverpod, Dio, Hive, Flutter Secure Storage  
**Backend :** C++17, CMake, OpenSSL, MySQL, nlohmann/json

## 📝 API Endpoints

```
POST   /auth/login              # Login
POST   /auth/register           # Register
GET    /accounts                # Lister comptes
POST   /transactions/deposit    # Dépôt
POST   /transactions/withdraw   # Retrait
POST   /transactions/transfer   # Transfert
GET    /transactions            # Historique
```

## 🤝 Contribuer

Fork → Create branch → Commit → Push → Pull Request

## 📄 Licence

À définir (MIT, GPL v3, ou Apache 2.0)

---
**Version** : 1.0.0 (Beta) | **Dernière mise à jour** : Juillet 2026
