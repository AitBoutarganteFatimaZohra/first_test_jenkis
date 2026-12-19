# Supprime le conteneur et l'image crees par le pipeline.
docker rm -f test-pos
docker rmi lachgar/pos
Write-Host "Nettoyage termine."
