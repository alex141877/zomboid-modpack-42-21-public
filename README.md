# Mods Zomboid 42.21

Installe les 28 mods du serveur pour **Project Zomboid 42.21.0**. L’installateur récupère les fichiers publiés par leurs auteurs via Steam Workshop et les compare aux versions du serveur avant de les copier. Il installe aussi le correctif de carte et adapte le HUD de statistiques à la 42.21, avec la mémorisation des barres masquées.

## Installation sur Windows

Ferme le jeu, télécharge le dépôt en ZIP depuis le bouton **Code**, puis extrais-le. Ouvre PowerShell dans le dossier extrait et lance cette commande.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Installer-Mods.ps1
```

Le script installe les mods dans `%USERPROFILE%\Zomboid\mods`. L’exécution ne demande pas les droits administrateur. Choisis ensuite la branche **42.21** et lance le jeu avec `-nosteam`.

Si tu as déjà tous les éléments dans une bibliothèque Steam, tu peux passer son dossier Workshop à l’installateur.

```powershell
.\Installer-Mods.ps1 -WorkshopCache 'D:\SteamLibrary\steamapps\workshop\content\108600'
```

Si le Workshop fournit une nouvelle version d’un mod, le script signale une différence avant de toucher aux versions déjà installées.

## Sources des mods

- [Combat Text](https://steamcommunity.com/sharedfiles/filedetails/?id=2286124931)
- Carte révélée 42.21
- [Tactical Weapons](https://steamcommunity.com/sharedfiles/filedetails/?id=2324223029)
- [Vanilla Vehicles Animated](https://steamcommunity.com/sharedfiles/filedetails/?id=3281755175), avec Pikamy’s Delighter, Snappy Doors, disable passenger rendering et window transparency BETA
- [Srak Spike Defenses](https://steamcommunity.com/sharedfiles/filedetails/?id=3848527941)
- [Simple Player Stats Bars](https://steamcommunity.com/sharedfiles/filedetails/?id=3388974146)
- [Antique Swords](https://steamcommunity.com/sharedfiles/filedetails/?id=3717809483) par Arlo.
- [Pallontras Melee Weapons](https://steamcommunity.com/sharedfiles/filedetails/?id=3775929564)
- [Zombita Overhaul Melee Weapons](https://steamcommunity.com/sharedfiles/filedetails/?id=3811410515)
- [Medieval Z](https://steamcommunity.com/sharedfiles/filedetails/?id=3661164291)
- [Aegis Admin Panel](https://steamcommunity.com/sharedfiles/filedetails/?id=3766508989)
- [Server Shop](https://steamcommunity.com/sharedfiles/filedetails/?id=3638990871)
- [Safehouse Expansion](https://steamcommunity.com/sharedfiles/filedetails/?id=3815263299)
- [that DAMN Library](https://steamcommunity.com/sharedfiles/filedetails/?id=3171167894)
- [Ford Falcon 1973](https://steamcommunity.com/sharedfiles/filedetails/?id=3490370700)
- [Ford Mustang 1969](https://steamcommunity.com/sharedfiles/filedetails/?id=3756938756)
- [Ford Ranger 1991](https://steamcommunity.com/sharedfiles/filedetails/?id=3539691958)
- [Ford Escort 1970](https://steamcommunity.com/sharedfiles/filedetails/?id=3670063857)
- [NeatUI Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3508537032)
- [Common Sense](https://steamcommunity.com/sharedfiles/filedetails/?id=3750253491)
- [Better Sorting](https://steamcommunity.com/sharedfiles/filedetails/?id=3413005308)
- [Has Been Read](https://steamcommunity.com/sharedfiles/filedetails/?id=2544353492)
- [Gurney Transport](https://steamcommunity.com/sharedfiles/filedetails/?id=3801382099)
- [Show Wall Health](https://steamcommunity.com/sharedfiles/filedetails/?id=3002666175)

Les fichiers des auteurs arrivent directement du Workshop. [Règles de The Indie Stone](https://projectzomboid.com/blog/modding-policy/)
