# Education — laboratoire Java 26.4.1

Projet indépendant pour EduGeyser et EduFloodgate. **Non validé pour la production.** Toutes les adaptations et la CI sont dans ce dépôt; les sources MIT d'origine sont référencées par des sous-modules Git à des commits précis. Aucun changement dans Larry SMP.

## Premier portage

- EduFloodgate : patch de compatibilité Paper 26.4 issu du [commit officiel 822957f](https://github.com/GeyserMC/Floodgate/commit/822957f856c8321a8dd53c6a2902db9b17286a31), appliqué au fork Education. Contextes vérifiés dans les fichiers d'origine.
- EduGeyser : essai de fusion de [Geyser PR 7018](https://github.com/GeyserMC/Geyser/pull/7018), figé au commit 4883c9213f8ccaf5e5a7b24aa6f2fa8b3e33ec24. Aucun conflit n'est résolu automatiquement en supprimant les fonctions Education.
- Compilation du module common d'EduGeyser dans Maven local avant EduFloodgate.
- GitHub Actions : mode baseline (EduGeyser Java 26.3 et EduFloodgate patché) et mode native (portage 26.4.1). Les logs, conflits et JAR réellement compilés sont dans les artefacts.

## Validation nécessaire

1. Compiler les deux plugins et réussir les tests unitaires.
2. Démarrer sur une copie isolée de Paper 26.4.1 et Velocity; vérifier le protocole et les mappings.
3. Connexion réelle avec Education 26.34 et Bedrock 26.71; vérifier identités, UUID, inventaires, transfert Lobby/SMP, blocs et objets.
4. Ne jamais copier de clés privées ou comptes réels dans ce dépôt. Ne pas désactiver la vérification d'identité pour faire passer un test.
5. Conserver le réseau 26.3 jusqu'à validation complète.

## Construction locale

`git clone --recurse-submodules https://github.com/popati1919-sudo/education.git`, JDK 27 pour Gradle et JDK 25 pour les tests, puis `bash scripts/build.sh baseline` ou `bash scripts/build.sh native` dans une copie propre. Aucun déploiement automatique.
