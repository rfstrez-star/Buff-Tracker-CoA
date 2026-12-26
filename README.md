# CoA Buff Tracker

Addon World of Warcraft pour **Ascension – Conquest of Azeroth** (client 3.3.5a, Interface 30300).

Il suit les buffs que **votre personnage lance lui-même** sur chaque membre du groupe ou du raid, et permet de les relancer en un clic.

## Fonctionnalités

- Grille joueurs × buffs : case **rouge** = buff manquant, **jaune** avec minuteur = buff qui expire bientôt (5 min par défaut).
- **Clic** sur une case : lance le buff sur ce joueur. **Maj + clic** : version « Greater » (de groupe).
- **Rafraîchir en une touche** : raccourci clavier (Touches → CoA Buff Tracker) ou macro `/click CoABuffTrackerNextButton`, qui lance le prochain buff manquant ou bientôt expiré.
- Base intégrée des **buffs de classe CoA** (21 classes, 10 catégories : Endurance, Force, Agilité, Toutes les caractéristiques, Armure, Puissance d'attaque, Puissance des sorts, Esprit, Régénération de mana, Coût des sorts), reconnus par ID de sort, donc quelle que soit la langue du client.
- Seuls les buffs que le personnage connaît sont proposés.
- Rien n'est suivi par défaut : un lien **« Choisir mes buffs à suivre »** ouvre la configuration pour la première sélection.
- **Fenêtre de configuration** (bouton minimap ou `/cbt config`) :
  - cases à cocher par catégorie ;
  - **glisser-déposer** d'un sort du grimoire, d'un objet (élixir, nourriture…) ou d'un de vos buffs actifs pour l'ajouter ;
  - glisser vers la **corbeille** (ou hors de la fenêtre) pour le retirer.
- **Profils** (Solo, Donjon, Raid, PvP… ou les vôtres) avec **changement automatique** selon le lieu (monde, donjon, raid, champ de bataille, arène). Sélecteur de profil en haut à droite de la fenêtre de suivi.
- Fenêtre déplaçable et **redimensionnable** (poignée en bas à droite), verrouillable.
- `/cbt alts` : état des buffs de vos autres personnages.
- Noms de sorts en français si l'addon CoA Traduction FR est installé.

## Installation

1. Téléchargez **[CoABuffTracker.zip](https://github.com/rfstrez-star/Buff-Tracker-CoA/raw/main/CoABuffTracker.zip)** (fichier `CoABuffTracker.zip` à la racine du dépôt).
2. Décompressez-le dans le dossier des addons du jeu, par exemple `D:\ascension\CoA\Jeu\Interface\AddOns\`.
3. Vérifiez que vous obtenez exactement ceci :
   ```
   Interface\AddOns\CoABuffTracker\CoABuffTracker.toc
   Interface\AddOns\CoABuffTracker\Core.lua
   Interface\AddOns\CoABuffTracker\Media\
   ```
4. Lancez le jeu (un `/reload` ne suffit pas pour un nouvel addon) et cochez **CoA Buff Tracker** dans la liste des addons.

> **Important :** le dossier doit s'appeler exactement `CoABuffTracker`. N'utilisez pas le bouton **Code → Download ZIP** de GitHub : il donne un dossier en trop et l'addon n'apparaît pas.

## Commandes

| Commande | Effet |
| --- | --- |
| `/cbt` ou `/coabuff` | Aide |
| `/cbt config` | Fenêtre de configuration |
| `/cbt list` | Buffs suivis et sort lancé par chacun |
| `/cbt add <sort>[;<variante>]` | Ajouter un buff perso |
| `/cbt remove <n>` | Retirer le buff perso n |
| `/cbt mode mine\|none` | Buffs de classe + perso, ou perso seulement |
| `/cbt profil [nom \| new <nom> \| copy <nom> \| delete <nom> \| auto]` | Gérer les profils |
| `/cbt seuil <secondes>` | Seuil d'alerte avant expiration |
| `/cbt solo` | Suivre seulement vous / tout le groupe |
| `/cbt next` | Prochain buff à lancer |
| `/cbt alts` | Buffs de vos autres personnages |
| `/cbt lock`, `/cbt scale <0.5-2.5>`, `/cbt show`, `/cbt minimap` | Fenêtre et bouton minimap |

## Bon à savoir

- Le changement de profil et le redimensionnement sont bloqués en combat (limite du jeu sur les boutons de sort) : ils s'appliquent à la fin du combat.
- La liste des buffs de classe vient du code d'un projet de serveur CoA ; si un buff manque, ajoutez-le par glisser-déposer.
