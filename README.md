# TP – Pipeline CI/CD avec Jenkins, Docker, ngrok et webhook GitHub

Ce dossier contient tout ce qu'il faut pour réaliser le TP : le projet Spring Boot (dans `POV-JAVA`), le pipeline Jenkins (`Jenkinsfile` et `pipeline-script-a-coller.groovy`), deux petits scripts PowerShell, un schéma et un modèle de rapport.

![Schéma du pipeline](docs/pipeline.svg)

Le projet de base est celui du TP (`github.com/lachgar/jenkins`, sous-dossier `POV-JAVA`). Je lui ai ajouté un test `HelloControllerTest` pour que l'étape Build exécute de vrais tests. Ce test ne vérifie que le début du message (« Hello »), il continue donc de passer quand vous modifiez le texte à la tâche 17.

Une partie du TP ne se fait que dans votre environnement : installer Jenkins, créer le compte ngrok, configurer le webhook. Ce guide donne les étapes dans l'ordre, avec les commandes exactes et les pièges rencontrés sous Windows.

## Avant de commencer

Lancez `scripts\check-prerequis.ps1` dans PowerShell : il indique si Java, Git, Docker et ngrok sont présents, si Docker Desktop répond et si Jenkins tourne sur `http://localhost:8080`. Docker Desktop doit être démarré avant le pipeline.

Si le stack du TP précédent (book-service, MySQL) tourne encore, arrêtez-le avec `docker compose down` dans son dossier : il libère de la mémoire pour Jenkins et Maven.

## Partie A – Installer Jenkins

Téléchargez l'installeur Windows (version LTS) sur `jenkins.io`, puis lancez-le. À l'étape du compte de service, le plus simple est de choisir **Run service as local or domain user** avec votre propre compte Windows : c'est ce qui permet à Jenkins d'utiliser Docker Desktop. Gardez le port 8080.

Ouvrez `http://localhost:8080`. Jenkins demande un mot de passe administrateur initial, que vous trouvez dans le fichier :

```
C:\ProgramData\Jenkins\.jenkins\secrets\initialAdminPassword
```

Collez-le, choisissez **Install suggested plugins**, créez votre compte administrateur et validez l'URL proposée. Attendez le message « Jenkins is ready » : vous arrivez sur le Dashboard (capture 01).

## Partie B – Configurer Maven

Allez dans **Manage Jenkins**, puis **Tools**. Dans **Maven installations**, cliquez sur **Add Maven**, nommez-le exactement `maven`, cochez **Install automatically** et choisissez une version (3.9.6 par exemple). Enregistrez (capture 02). Ce nom doit être identique à celui du pipeline (`tools { maven 'maven' }`).

## Partie C – Préparer le projet

Pour tester en local, ouvrez un terminal dans `POV-JAVA` et lancez `mvn clean install`. Vous devez obtenir `BUILD SUCCESS` (capture 03). Si Maven n'est pas installé sur votre machine, passez directement à Jenkins : il fera ce build à votre place.

Ensuite, publiez le projet sur votre propre dépôt GitHub. Créez sur github.com un dépôt `first_test_jenkis` sans README, puis, dans le dossier `tp-jenkins-cicd` :

```powershell
git init
git add .
git commit -m "TP Jenkins : pipeline CI/CD Spring Boot + Docker"
git branch -M main
git remote add origin https://github.com/AitBoutarganteFatimaZohra/first_test_jenkis.git
git push -u origin main
```

Le projet Maven se trouve dans le sous-dossier `POV-JAVA`, c'est pourquoi le pipeline utilise `dir('POV-JAVA')` avant `mvn` et `docker build`.

## Partie D – Créer le job Pipeline

Dans le Dashboard, cliquez sur **New Item**, nommez le job `my project`, choisissez **Pipeline** puis OK. Dans la configuration :

1. Ajoutez une description, par exemple « CI/CD Spring Boot + Docker ».
2. Cochez **GitHub project** et saisissez l'URL de votre dépôt (`https://github.com/AitBoutarganteFatimaZohra/first_test_jenkis/`).
3. Dans **Build Triggers**, cochez **GitHub hook trigger for GITScm polling**. Cette case n'apparaît qu'après l'installation du plugin de la partie F : si elle manque, revenez la cocher plus tard.
4. Dans **Pipeline**, choisissez **Pipeline script** et collez le contenu de `pipeline-script-a-coller.groovy`, après avoir remplacé `VOTRE_PSEUDO` par `AitBoutarganteFatimaZohra`.

Enregistrez (capture 04). Vous pouvez aussi choisir **Pipeline script from SCM** avec le `Jenkinsfile` du dépôt : il fait la même chose avec une étape de contrôle de plus.

Le pipeline supprime l'ancien conteneur `test-pos` avant d'en lancer un nouveau, donc le `docker run` n'échoue plus au deuxième build.

## Partie E – Premier build manuel

Cliquez sur **Build Now**. Dans **Stage View**, vous devez voir Git Clone, Build, Create Docker Image et Run passer au vert (capture 05). Ouvrez ensuite `http://localhost:8585` : la page affiche « Hello from spring boot application :) » (capture 06).

Le premier build est long (téléchargement de Maven et des dépendances, puis de l'image Docker de base) ; les suivants sont rapides. Pour lire un échec, ouvrez le build puis **Console Output**.

## Partie F – ngrok et webhook GitHub

Téléchargez ngrok pour Windows depuis `ngrok.com/download`, placez `ngrok.exe` dans `C:\ngrok` et ajoutez ce dossier au `Path` (facultatif mais pratique). Créez un compte, copiez votre authtoken, puis :

```powershell
ngrok config add-authtoken VOTRE_TOKEN
ngrok http 8080
```

Notez l'URL HTTPS affichée (de la forme `https://xxxx.ngrok-free.app`) et laissez ce terminal ouvert (capture 07, en masquant le token). L'authtoken est un secret : ne le mettez ni dans le dépôt ni dans le rapport.

Côté GitHub, ouvrez votre dépôt, **Settings**, **Webhooks**, **Add webhook** :

- Payload URL : `https://VOTRE-URL.ngrok-free.app/github-webhook/` (avec le `/` final)
- Content type : `application/json`
- Events : Just the push event
- Active : coché

Enregistrez (capture 08).

Côté Jenkins, installez le plugin : **Manage Jenkins**, **Plugins**, onglet **Available plugins**, cherchez « GitHub Integration » puis installez-le (redémarrage si demandé). Retournez dans la configuration du job pour cocher **GitHub hook trigger for GITScm polling** si ce n'était pas fait. Dans **Manage Jenkins**, **System**, renseignez l'URL ngrok (sans `/github-webhook/`) dans **Jenkins URL** si le champ est proposé.

## Test complet

Dans `HelloController.java`, changez le message de la méthode `hello()` :

```java
@GetMapping
public String hello(){
    return "Hello from New Test :)";
}
```

Puis :

```powershell
git add .
git commit -m "Modification du message Hello"
git push
```

Sur GitHub, **Settings**, **Webhooks**, **Recent Deliveries** : un événement `push` doit apparaître avec le statut 200 (capture 09). Dans Jenkins, un nouveau build démarre tout seul, avec la mention « Started by GitHub push » (capture 10). Une fois terminé, `http://localhost:8585` affiche le nouveau message (capture 11).

## Problèmes fréquents

Si Docker répond « permission denied » ou « pipe not found » dans Jenkins, c'est que le service Jenkins tourne sous un compte sans accès à Docker Desktop. Dans `services.msc`, ouvrez le service Jenkins, onglet **Log On**, mettez votre compte Windows, puis redémarrez le service.

Si le webhook affiche une erreur dans Recent Deliveries, vérifiez que ngrok tourne toujours et que l'URL n'a pas changé : avec le plan gratuit, elle change à chaque redémarrage de ngrok, et il faut alors modifier le webhook. Vérifiez aussi le `/github-webhook/` final.

Si le port 8585 est déjà occupé, changez la partie gauche de `-p 8585:8282` dans le pipeline. Pour tout nettoyer après le TP, lancez `scripts\nettoyer.ps1`.

## Rendu

Les captures d'écran se déposent dans le dossier `captures/`, avec des noms sans espace ni accent (la liste des noms est dans `captures/LISEZ-MOI.txt`). Le modèle de rapport est `RAPPORT.md`. Chaque capture est ensuite affichée dans la section ci-dessous.

## Preuves d'exécution

### Stage View du pipeline

Résultat du build manuel : les étapes Git Clone, Build, Create Docker Image et Run.

![Stage View](captures/05_build_manuel_stageview.png)

<!--
Au fur et à mesure que vous ajoutez les captures dans captures/, copiez le bloc voulu
au-dessus de ce commentaire, hors de celui-ci. Les images s'afficheront.

### Tableau de bord Jenkins
![Dashboard Jenkins](captures/01_jenkins_dashboard.png)

### Maven configuré dans Jenkins
![Outil Maven](captures/02_maven_tool.png)

### Build local
![mvn clean install](captures/03_mvn_install_local.png)

### Configuration du job
![Configuration du job](captures/04_pipeline_config.png)

### Application sur le port 8585
![Application](captures/06_app_8585.png)

### Tunnel ngrok
![ngrok](captures/07_ngrok_tunnel.png)

### Webhook GitHub
![Webhook](captures/08_webhook_github.png)

### Recent Deliveries
![Recent Deliveries](captures/09_recent_deliveries.png)

### Build déclenché automatiquement
![Build automatique](captures/10_build_automatique.png)

### Application après modification
![Application modifiée](captures/11_app_apres_modif.png)
-->