# Forme Normale De Garside

## Pourquoi on en a besoin

Dans le groupe de tresses `B_n`, un même élément peut s'écrire de beaucoup de façons différentes.

Par exemple, dans `B_3`, on a la relation de tresses :

`σ1 σ2 σ1 = σ2 σ1 σ2`

Donc deux mots différents peuvent représenter exactement la même tresse.

C'est le point de départ du problème :

- si on veut seulement manipuler des tresses comme objets abstraits, ce n'est pas gênant ;
- si on veut comparer deux écritures, ou retrouver exactement le même mot à la fin d'un chiffrement, il faut une écriture canonique ;
- c'est précisément le rôle d'une forme normale.

Une forme normale doit avoir la propriété suivante :

`deux tresses sont égales si et seulement si leurs formes normales sont identiques`.

Autrement dit, on cherche une méthode qui prenne une tresse et la réécrive d'une manière unique.

## Le cadre : groupe de tresses et monoïde positif

Le groupe de tresses `B_n` est engendré par `σ1, ..., σ(n-1)` avec les relations :

- `σi σj = σj σi` si `|i-j| >= 2`
- `σi σ(i+1) σi = σ(i+1) σi σ(i+1)`

Le groupe contient aussi les inverses `σi^-1`.

À l'intérieur de `B_n`, on regarde d'abord le sous-ensemble des tresses positives, c'est-à-dire les mots écrits uniquement avec les `σi`, sans inverse. Cet ensemble forme un monoïde, noté en général `B_n^+`.

Pourquoi est-ce important ?

Parce que Garside commence par comprendre très bien les tresses positives, puis s'en sert pour décrire toutes les tresses.

## L'élément fondamental Delta

L'objet central de toute la théorie est l'élément fondamental `Δ_n`, défini par :

`Δ_n = (σ1 σ2 ... σ(n-1))(σ1 σ2 ... σ(n-2))... (σ1 σ2)σ1`

Exemples :

- `Δ_2 = σ1`
- `Δ_3 = σ1 σ2 σ1`
- `Δ_4 = (σ1 σ2 σ3)(σ1 σ2)σ1`

Géométriquement, `Δ_n` correspond à une sorte de demi-tour global des `n` brins.

Algébriquement, `Δ_n` est spécial parce qu'il contient, sous forme condensée, toute la structure combinatoire du monoïde positif.

Dans la théorie de Garside, `Δ_n` sert de référence pour découper les tresses en morceaux élémentaires bien choisis.

## Les éléments simples

Les éléments simples sont les diviseurs positifs de `Δ_n`.

Dire qu'un élément positif `x` divise `Δ_n` à gauche signifie :

`il existe un élément positif y tel que Δ_n = x y`

Les éléments simples sont donc tous les préfixes positifs possibles de `Δ_n`, au sens de la divisibilité dans le monoïde positif.

Ce sont les briques de base de la forme normale.

Propriété fondamentale :

dans `B_n`, il y a exactement `n!` éléments simples.

Pourquoi ce nombre ?

Parce qu'ils correspondent aux permutations des `n` brins.

Exemple dans `B_3` :

les éléments simples sont

- `1`
- `σ1`
- `σ2`
- `σ1 σ2`
- `σ2 σ1`
- `Δ_3 = σ1 σ2 σ1`

Cela fait bien `3! = 6` éléments.

Cette finitude est cruciale : au lieu de manipuler une infinité de mots possibles, on décompose les tresses à l'aide d'un alphabet fini d'éléments simples.

## L'idée générale de la forme normale

La grande idée de Garside est que toute tresse `x` peut s'écrire sous la forme :

`x = Δ^p x1 x2 ... xr`

où :

- `p` est un entier relatif ;
- chaque `xk` est un élément simple ;
- la suite `x1, ..., xr` vérifie une condition de normalité.

Cette écriture sépare la tresse en deux parties :

1. une puissance de `Δ`, qui capte une partie globale de la tresse ;
2. une partie positive décomposée en facteurs simples.

Mais attention :

écrire une tresse comme `Δ^p x1 ... xr` ne suffit pas encore à obtenir une forme normale, car il peut y avoir plusieurs écritures de ce type.

Il faut donc imposer une règle supplémentaire pour rendre le découpage unique.

## La normalité à gauche

La forme normale de Garside la plus utilisée est la forme normale gauche.

Elle s'obtient en imposant que chaque facteur simple soit le plus grand possible à gauche.

Intuition :

- on prend la tresse ;
- on extrait d'abord la plus grande puissance possible de `Δ` ;
- dans ce qui reste, on prend le plus grand préfixe simple possible ;
- puis on recommence sur le reste ;
- et ainsi de suite.

Le mot “greedy” ou “glouton” apparaît souvent pour cette raison : à chaque étape, on prend le plus gros morceau simple possible.

La décomposition finale a donc la forme :

`x = Δ^p x1 x2 ... xr`

avec chaque `xk` choisi de manière maximale à gauche.

C'est cette maximalité qui enlève l'ambiguïté.

## Pourquoi l'écriture devient unique

Le point fort de la théorie est que cette décomposition est unique.

Donc :

- si deux tresses ont la même forme normale, elles sont égales ;
- si deux tresses sont égales, alors elles ont la même forme normale.

C'est exactement ce qu'on attend d'une écriture canonique.

Conséquence immédiate :

pour résoudre le problème du mot, il suffit de mettre deux tresses sous forme normale puis de comparer les résultats.

Conséquence pour ton TIPE :

si tu codes une phrase par un mot de tresses, que tu effectues des opérations algébriques, puis que tu veux retrouver exactement le mot canonique associé, il faut passer par une forme normale. Sinon tu récupères seulement “la même tresse”, mais pas nécessairement “la même écriture”.

## Différence entre réduction locale et forme normale

C'est un point important pour éviter une confusion.

Une réduction locale, comme la réduction de poignées, sert à simplifier un mot et à détecter certaines structures. Elle peut être très utile pour :

- montrer qu'une tresse est triviale ;
- ordonner les tresses ;
- prouver des propriétés théoriques.

Mais elle ne donne pas automatiquement une écriture canonique unique.

Autrement dit :

- une réduction peut te dire qu'un mot représente l'identité ;
- une forme normale te donne une représentation standard de toute tresse.

Dans ton cas, c'est la différence essentielle entre :

- “je sais si deux tresses sont égales” ;
- “je peux relire exactement le même mot codant le message”.

## Comment la forme normale résout le problème du mot

Supposons qu'on ait deux tresses `t1` et `t2`.

Méthode 1 :

- calculer la forme normale de `t1`
- calculer la forme normale de `t2`
- comparer

Méthode 2 :

- former `t1 t2^-1`
- calculer sa forme normale
- vérifier si c'est la tresse triviale

Les deux approches utilisent le fait qu'on dispose d'une écriture canonique.

Sans forme normale, deux écritures différentes mais égales comme tresses peuvent rester différentes comme listes de symboles.

## Que signifie vraiment le facteur Delta^p

Le facteur `Δ^p` est là pour absorber la partie “globale” de la tresse.

Pourquoi a-t-on besoin d'exposants négatifs si l'on travaille avec des tresses positives ?

Parce qu'une tresse générale n'est pas positive. Elle peut contenir des inverses. La théorie de Garside montre qu'on peut néanmoins toujours réécrire une tresse sous la forme :

`Δ^p` fois une tresse positive bien factorisée.

Donc :

- la difficulté des inverses est déplacée dans la puissance entière `p` ;
- la partie restante est décrite avec des facteurs simples positifs.

C'est une manière très élégante de ramener un problème de groupe à une combinatoire sur le monoïde positif.

## Exemple conceptuel dans B3

Dans `B_3`, on a :

- `Δ = σ1 σ2 σ1`
- les éléments simples sont en nombre fini ;
- il est donc réaliste de les lister explicitement.

Cela fait de `B_3` un très bon terrain d'expérimentation pour une première implémentation.

Si tu voulais coder la forme normale de Garside, commencer par `B_3` serait raisonnable, car :

- l'ensemble des éléments simples est petit ;
- les calculs restent visibles à la main ;
- tu peux vérifier les résultats plus facilement.

## Ce qu'il faudrait coder en pratique

Pour implémenter une vraie forme normale de Garside, il faut au minimum :

1. représenter les mots de tresses ;
2. représenter `Δ_n` ;
3. connaître ou calculer les éléments simples ;
4. savoir reconnaître si un élément simple divise à gauche une tresse positive ;
5. extraire le plus grand préfixe simple possible ;
6. répéter le procédé jusqu'à obtenir

`Δ^p x1 ... xr`

avec la condition de normalité à gauche.

Le cœur de l'algorithme est donc :

- convertir la tresse en une partie `Δ^p` et une partie positive ;
- factoriser la partie positive en une suite gloutonne de facteurs simples.

## Pourquoi cette théorie ajoute de la complexité au TIPE

Elle ajoute de la complexité à trois niveaux :

1. Algébrique  
Tu ne travailles plus seulement avec des générateurs `σi`, mais avec un monoïde positif, une divisibilité, des facteurs simples et un élément fondamental.

2. Combinatoire  
Les éléments simples sont reliés aux permutations, donc la structure devient finie mais riche.

3. Algorithmique  
Tu ne te contentes plus de simplifier localement un mot : tu construis une factorisation canonique globale.

Donc c'est une vraie montée en gamme théorique par rapport à une simple réduction de poignées.

## Ce qu'il faut retenir absolument

Si tu veux résumer tout cela en quelques phrases solides pour ton TIPE, retiens :

- Le groupe de tresses admet de nombreuses écritures d'un même élément.
- La forme normale de Garside fournit une écriture canonique.
- Elle repose sur l'élément fondamental `Δ_n` et sur les éléments simples, qui sont les diviseurs positifs de `Δ_n`.
- Toute tresse s'écrit sous la forme `Δ^p x1 ... xr`.
- En imposant une condition de maximalité à gauche, cette écriture devient unique.
- Cette unicité résout le problème du mot et permet d'espérer un décodage canonique d'un message représenté par une tresse.

## Ce que tu dois savoir expliquer oralement

Après lecture de cette fiche, tu dois pouvoir répondre clairement à :

1. Pourquoi une simple réduction ne suffit pas à retrouver un message mot à mot ?
2. Qu'est-ce que `Δ_n` et pourquoi joue-t-il un rôle spécial ?
3. Que sont les éléments simples ?
4. Pourquoi leur nombre est-il fini ?
5. Que signifie `x = Δ^p x1 ... xr` ?
6. Pourquoi la maximalité à gauche rend-elle l'écriture unique ?
7. Pourquoi cette forme normale est-elle plus adaptée au décodage qu'une simple simplification ?

## Conclusion pour ton projet

Dans ton projet, la bonne logique est la suivante :

- le codage `phrase -> tresse` produit un mot ;
- les opérations de chiffrement modifient ce mot ;
- le déchiffrement redonne une tresse égale au message initial, mais pas forcément écrite pareil ;
- pour revenir à une écriture unique et donc à une phrase lisible de manière canonique, il faut une vraie forme normale ;
- la forme normale de Garside est le bon candidat théorique pour cela.

Si tu veux ensuite implémenter quelque chose, le plus raisonnable est de viser d'abord `B_3` ou `B_4`, pas `B_n` général dès le départ.
