# Handout : Algorithme de Dehornoy & Fonction `poigne`

Ce document résume le fonctionnement de la détection de poignées dans ton projet TIPE.

## 1. Définition d'une poignée (Handle)
Une **$i$-poignée** est un mot de la forme :
$$\sigma_i^j \cdot w \cdot \sigma_i^{-j}$$
Où :
- $i$ est l'indice du brin (le plus petit de la tresse).
- $j$ est le signe du premier croisement ($1$ ou $-1$).
- $w$ est un mot (une suite de croisements) dont tous les indices sont **strictement supérieurs** à $i$.

## 2. Rôle de la variable `j`
La variable `j` sert d'état pour la machine à états de la fonction `aux` :

| Valeur de `j` | Signification | Action du code |
| :--- | :--- | :--- |
| **`0`** | Recherche du début | On attend de croiser le premier indice $i$ pour fixer le signe de départ. |
| **`b`** (même signe) | Redémarrage (Reset) | On a trouvé un $\sigma_i$ de même signe. On recommence la poignée ici pour garantir que $w$ ne contient pas d'indice $i$. |
| **`-b`** (signe opposé) | Fin de poignée | On a trouvé la borne de fin. La poignée est complète et prête à être réduite. |

## 3. Schéma de l'algorithme `poigne`
La fonction parcourt la liste et maintient trois accumulateurs :
1. **`avant`** : Les croisements situés avant la poignée.
2. **`poi`** : Les croisements à l'intérieur de la poignée ($w$).
3. **`rest`** (le reste de la liste) : Les croisements après la poignée.

### Logique simplifiée :
- Si on voit un indice **égal à $i$** :
    - Soit c'est le même signe $ightarrow$ Reset de la poignée.
    - Soit c'est le signe opposé $ightarrow$ Victoire, on renvoie le résultat.
- Si on voit un indice **supérieur à $i$** :
    - On l'ajoute dans `poi` (on est "dans" la poignée).
    - Si on n'a pas encore commencé (`j=0`), on l'ajoute dans `avant`.

## 4. Pourquoi c'est important ?
La réduction de poignée est l'opération fondamentale qui prouve qu'une tresse est équivalente à l'identité ou non. Si après plusieurs réductions il ne reste aucune poignée et que la liste n'est pas vide, alors la tresse est **"i-positive"** ou **"i-négative"**, ce qui permet d'ordonner les tresses.

---

## 5. Résumé des Travaux & Exigences

### Modifications effectuées
- **Optimisation de `nettoi`** :
    - Passage d'une version instable (`List.hd`/`List.tl`) à une version robuste utilisant le **pattern matching**.
    - Implémentation d'un **point fixe** : la fonction boucle tant que des simplifications sont possibles (ex: `[σ1; σ2; σ2⁻¹; σ1⁻¹]` $\rightarrow$ `[]`).
- **Refactoring de `poigne`** :
    - Suppression du code mort (`if a < i`) car l'indice minimal est pré-calculé.
    - Encapsulation de la logique récursive dans une fonction locale `aux`.
    - Sécurisation contre les listes vides.
- **Analyse de `impr`** : Clarification de l'affichage ASCII sur 4 lignes par croisement.

### Exigences Techniques & Style
1.  **Code OCaml Idiomatique** : Priorité absolue au pattern matching (`match ... with`) sur les structures de listes. Interdiction des fonctions partielles `List.hd` et `List.tl` sans vérification préalable.
2.  **Précision et Concision** : Les explications doivent être techniques et directes, sans remplissage conversationnel.
3.  **Robustesse** : Chaque fonction doit gérer les cas limites (liste vide, liste à un seul élément) sans lever d'exception système.
4.  **Efficacité algorithmique** : Recherche du minimum global avant le parcours pour simplifier la logique de détection de poignée.
