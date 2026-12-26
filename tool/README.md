# Outils facultatifs

Le développement Android sous Windows suit `INSTALLATION/INSTALLATION_WINDOWS.md`. Les outils ci-dessous ne sont pas nécessaires pour lancer DEMO.

- `dart run tool/export_seed.dart` exporte le catalogue fictif.
- `python tool/seed_firestore.py` peuple l’émulateur local par défaut ; le cloud exige une option et des identifiants externes.
- `node tool/provision_agent.mjs UID ADMINISTRATION_ID` requiert Firebase Admin SDK et des droits de confiance hors mobile. Aucun compte de service n’est fourni.

Le PPTX livré est directement éditable dans PowerPoint. Son générateur optionnel `build_slides.mjs` utilise le runtime documentaire Codex. Pour le régénérer dans un environnement Codex, fournir `RUNTIME_NODE_MODULES`, `CODEX_PRESENTATIONS_SKILL_DIR` et `RUNTIME_PYTHON` d’après les chemins retournés par cet environnement. Les variables facultatives `IDARA_SLIDES_BUILD_DIR` et `IDARA_SLIDES_OUTPUT_DIR` permettent de choisir des dossiers de travail et de sortie neufs. Aucun chemin du poste d’origine n’est codé dans le générateur.

Le générateur historique de rapport accepte, si nécessaire, `IDARA_REPORT_FONT` et `IDARA_REPORT_BOLD_FONT` pour des fichiers de fontes ; il dispose d’un repli standard. Il n’a pas été exécuté pendant cette migration et aucun rapport PDF supplémentaire n’est livré.
