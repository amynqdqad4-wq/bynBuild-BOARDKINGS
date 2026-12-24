# BOARD KINGS

Application Flutter Android BOARD KINGS. Cette version contient une base jouable hors ligne et un workflow Android:

- Ludo: mode local 2-4 joueurs, lancement au 6, capture et arrivée.
- Chess: jeu local ou ordinateur, déplacements usuels, échec, roque, prise en passant et promotion automatique en dame.
- Domino: 2 ou 4 joueurs, pioche, poses et fin par blocage.
- Ronda, Chkobba et Rami: implémentations locales avec distribution, captures et score; les variantes régionales restent configurables.

Les comptes, résultats et paramètres sont conservés uniquement sur l'appareil avec `SharedPreferences`. Ce stockage local n'empêche pas la modification des données par l'utilisateur. Aucun compte en ligne ni serveur Firebase n'est inclus.

## État actuel

La construction locale nécessite Flutter 3.24.5 et Android SDK 35. La session ne dispose pas du SDK Dart requis (HTTP 403); l'APK doit être produit par GitHub Actions.

## Build local

```bash
flutter pub get
flutter create --platforms=android .
flutter build apk --release
```

GitHub Actions génère aussi les fichiers Android puis construit `app-release.apk`.
