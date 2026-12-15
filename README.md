# Disc Tracer 1.0

C'est un petit ray marcher fait dans le cadre du projet de semestre de 3ème année dans la filière ISC.


## Prérequis

Avant de pouvoir compiler, il faut ajouter tinyvdb au dossier `/external` :

```sh
cd external
git clone https://github.com/syoyo/tinyvdb.git
```

Cette librairie est utilisée pour chargé et manipuler les fichiers VDB.


Ensuite, il faut créer un dossier `/output` si il n'existe pas :

```sh
mkdir output
```

Ce dossier est utilisé pour stocker les images intermédiaires pour les VDB animés.


Et pour finir, il faut télécharger les VDB de tests :

```sh
git lfs fetch --all
```


/!\ La génération vidéo nécéssite le package `ffmpeg`, pour l'installer :

```sh
sudo apt install ffmpeg
```

## Compilation et execution

Pour compiler et executer le ray marcher :

```sh
make && ./DiscTracer
```

## Le fichier de configuration

Pour configurer le rendu, il faut utiliser le fichier `config.h`, il suffit de commenter les blocks

```cpp
namespace config {
    ...
}
```

qui ne vous intéresse pas. Il est possible d'en créer des nouveaux.

La liste des configurations :

```cpp
const int scene_index = ?;
```

Permet de choisir la scène à afficher :
- 1 : La scène de test des SDF
- 2 : La scène de test avec les nuages
- 3 : Les nuages
- 4 : Le feu
- 5 : Scène pour les VDB


```cpp
const int samples_per_pixels = ?;           // Nombre de rayon par pixel
const int max_depth = ?;                    // Profondeur maximal pour les rebonds
const float volume_march_step_size = ?;     // Taille du pas dans un volume
const float light_march_step_size = ?;      // Taille du pas dans un volume pour le rayon de la lumière
```

```cpp
const bool black = ?;                       // true : fond noir / false : ciel bleu
```

```cpp
const float henyey_greenstein_g = ?;        // Paramètre g de la fonction de phase de HenyeyGreenstein
const float temperature_factor = ?;         // Facteur de température
```

```cpp
// Position de la caméra
const float lookfrom_x = ?;
const float lookfrom_y = ?;
const float lookfrom_z = ?;

// Le point que la caméra regarde
const float lookat_x = ?;
const float lookat_y = ?;
const float lookat_z = ?;
```

```cpp
// Mode de rendu
const RenderMode render_mode = RenderMode::?;
```

```cpp
// Paramètre pour le rendu VIDEO
inline const char* folder_path = "?";               // Chemin vers les vdb
inline const char* output_name = "output/?";        // Sortie pour les images intermédiaires
inline const char* video_name = "?";                // Nom du fichier MP4 de sortie
```

```cpp
// Paramètre pour le rendu IMAGE
inline const char* vdb_path = "";                   // Chemin vers le VDB (optionnel)
inline const char* output_image = "";               // Nom du fichier PNG de sortie
```

```cpp
const int density_grid_index = ?;           // Index de la grille de densité dans le VDB
const int temperature_grid_index = ?;       // Index de la grille de temperature dans le vdb
```


## Les résultats

Le dossier `/result` contient 3 sous-dossiers qui contiennent les résultats des rendus :

`/images` : Contient les images rendus

`/video` : Contient les videos des rendus des animations .vdb

`/archives` : Contient des rendus obtenus pendant le développement

Certaines images et vidéos n'ont pas de fichier d'information car ils n'existaient pas encore lors du rendu.


## Les sources

Certaines fonctions ont été récupéré sur internet et parfois modifié :

Les fonctions de bruits du fichier `noise.cuh` proviennent principalement de Inigo Quilez : https://iquilezles.org/articles/morenoise/

Certaines fonctions de SDF proviennent de : https://iquilezles.org/articles/distfunctions/

Le rendu du feu, notamment la forme, a été prit et modifié sur le shader : https://www.shadertoy.com/view/XsXSWS

Les fichier `vec3.h`, `rnd_gen.h` `utils.h` proviennent de l'ancien raytracer du cours 302.

Le fichier `camera.hpp` provient en partie de l'ancien raytracer, plusieurs fonctions ont été ajouté et modifié.


Le reste du code (si je n'ai rien oublié), provient de Discretos2022.



*`Copyright © 2026 Joshua Siedel`*

