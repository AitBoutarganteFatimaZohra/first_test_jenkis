# TP – Pipeline CI/CD avec Jenkins, Docker, ngrok et webhook GitHub

**Étudiante :** Fatima Zohra Ait Boutargante
**Filière :** 5e année, Développement Digital et Systèmes d'Information (DSI), EMSI Marrakech

---

## 1. Objectif du TP

Ce TP met en place une chaîne d'intégration et de livraison continues pour un projet Spring Boot. À chaque push sur GitHub, Jenkins récupère le code, compile et teste le projet avec Maven, construit une image Docker et lance un conteneur de l'application.

![Schéma du pipeline](docs/pipeline.svg)

## 2. CI et CD en bref

L'intégration continue (CI) consiste à compiler et tester automatiquement le projet à chaque changement de code, afin de repérer vite les erreurs d'intégration. La livraison continue (CD) automatise la mise à disposition de l'application sur un environnement. Dans ce TP, la CI correspond aux étapes Git Clone et Build (compilation et tests), et la CD à la création de l'image Docker et au lancement du conteneur.

## 3. Mise en place

### 3.1 Installation de Jenkins

Jenkins a été installé sur Windows et est accessible sur `http://localhost:8080`.

*Insérer `captures/01_jenkins_dashboard.png`.*

### 3.2 Configuration de Maven

Maven est déclaré dans **Manage Jenkins > Tools** sous le nom `maven`, avec installation automatique, afin que le pipeline puisse l'utiliser sans configuration dans chaque job.

*Insérer `captures/02_maven_tool.png`.*

### 3.3 Le projet Spring Boot

Le projet (`POV-JAVA`) expose une API REST sur le port 8282. Le build local avec `mvn clean install` réussit, tests compris.

*Insérer `captures/03_mvn_install_local.png`.*

### 3.4 Le pipeline

Le job `my project` est un pipeline à quatre étapes : Git Clone (récupération du code sur GitHub), Build (`mvn clean install` dans le sous-dossier `POV-JAVA`), Create Docker Image (`docker build -t lachgar/pos .`) et Run (`docker run` sur le port hôte 8585, port conteneur 8282). Avant le `docker run`, l'ancien conteneur est supprimé pour que le build puisse être relancé.

*Insérer `captures/04_pipeline_config.png`.*

## 4. Résultats

### 4.1 Build manuel

Le build lancé avec Build Now passe les quatre étapes. L'application répond sur `http://localhost:8585`.

*Insérer `captures/05_build_manuel_stageview.png` et `captures/06_app_8585.png`.*

### 4.2 Exposition de Jenkins avec ngrok

Jenkins n'étant accessible qu'en local, GitHub ne peut pas l'appeler directement. ngrok crée un tunnel HTTPS qui expose `localhost:8080` sur une URL publique.

*Insérer `captures/07_ngrok_tunnel.png` (authtoken masqué).*

### 4.3 Webhook GitHub

Un webhook pointant vers `https://<url-ngrok>/github-webhook/` est configuré sur le dépôt pour l'événement push. Le plugin GitHub Integration et l'option « GitHub hook trigger for GITScm polling » permettent à Jenkins de réagir à cet appel.

*Insérer `captures/08_webhook_github.png`.*

### 4.4 Déclenchement automatique

Le message du contrôleur a été modifié puis poussé sur GitHub. Le webhook a été livré avec le statut 200 et Jenkins a lancé un build sans intervention manuelle. Après le build, l'application affiche le nouveau message.

*Insérer `captures/09_recent_deliveries.png`, `captures/10_build_automatique.png` et `captures/11_app_apres_modif.png`.*

## 5. Difficultés rencontrées

*À compléter avec vos propres observations (temps du premier build, accès de Jenkins à Docker, changement d'URL ngrok, conteneur déjà existant, etc.).*

## 6. Conclusion

Ce TP a permis de construire une chaîne CI/CD complète, du push de code jusqu'au conteneur en exécution. Jenkins automatise des tâches répétitives et sujettes aux oublis (compiler, tester, empaqueter, déployer), et le webhook rend le tout réactif : le développeur n'a plus qu'à pousser son code, et un échec de build ou de test est signalé tout de suite. Docker garantit que l'application tourne de la même façon quelle que soit la machine, et ngrok a permis de montrer le principe du déclenchement automatique avec un Jenkins local.

La limite de cette installation est qu'elle reste locale : l'URL ngrok change à chaque redémarrage, et le « déploiement » se limite à un conteneur sur la machine. En entreprise, on remplacerait ngrok par un serveur Jenkins accessible en permanence, et le conteneur par un déploiement sur un environnement de test puis de production.
