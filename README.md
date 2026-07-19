# Gestion de compte

Un projet simple pour la gestion de comptes utilisateur. Ce dépôt contient notamment une application frontale Flutter dans le répertoire `front_end`.

## Table des matières

- [Aperçu](#aperçu)
- [Structure du dépôt](#structure-du-dépôt)
- [Prérequis](#prérequis)
- [Installation et exécution](#installation-et-exécution)
- [Tests](#tests)
- [Contribuer](#contribuer)
- [Licence](#licence)

## Aperçu

Ce projet a pour objectif de fournir une interface mobile (Flutter) pour gérer des comptes utilisateur : création, authentification, consultation et modification d'informations de profil. Le back-end n'est pas fourni dans ce dépôt (ou se trouve dans un autre dossier si ajouté ultérieurement). Le répertoire `front_end` contient l'application Flutter de démarrage.

## Structure du dépôt

- `front_end/` — application Flutter (UI et logique côté client)
- (À venir) `back_end/` — services et API côté serveur (si ajoutés)
- `README.md` — ce fichier

## Prérequis

- Flutter (version stable recommandée). Installez Flutter en suivant la documentation officielle : https://docs.flutter.dev/
- Un simulateur/emulateur ou un appareil mobile configuré pour le développement Flutter
- (Facultatif) Xcode pour iOS ou Android Studio pour Android si vous comptez construire les applications natives

## Installation et exécution

1. Cloner le dépôt :

   git clone https://github.com/newplayer500p/gestion-de-compte.git

2. Se positionner dans le dossier `front_end` :

   cd gestion-de-compte/front_end

3. Récupérer les dépendances Flutter :

   flutter pub get

4. Lancer l'application en mode développement :

   flutter run

   - Pour cibler un appareil ou un simulateur spécifique, démarrez d'abord le simulateur ou connectez votre appareil, puis exécutez `flutter devices` pour lister les cibles disponibles.

5. Construire une version de production :

   - Android (APK) : `flutter build apk --release`
   - iOS : `flutter build ios --release` (nécessite macOS et Xcode)

## Tests

Si des tests unitaires ou d'intégration sont présents, vous pouvez les exécuter avec :

  flutter test

Ajoutez des tests dans `test/` pour couvrir la logique métier et les widgets.

## Contribuer

Les contributions sont bienvenues. Pour contribuer :

1. Forkez le dépôt
2. Créez une branche de fonctionnalité : `git checkout -b feat/ma-fonctionnalite`
3. Faites vos changements et commitez
4. Ouvrez une Pull Request contre la branche `main` du dépôt original

Merci de fournir une description claire des changements et d'ajouter des tests lorsque c'est possible.

## Licence

Ce dépôt n'inclut pas de fichier de licence pour l'instant. Si vous souhaitez en ajouter une, le choix courant est la licence MIT. Ajoutez un fichier `LICENSE` à la racine du projet si vous souhaitez rendre le projet open source.

---

Si vous voulez, je peux :
- ajouter un fichier LICENSE (MIT) et l'engager; ou
- compléter la documentation du répertoire `front_end` avec des instructions plus détaillées (ex. structure des dossiers, commandes utiles, debug, variables d'environnement); ou
- créer une section décrivant l'API attendue du back-end si vous avez des spécifications.
