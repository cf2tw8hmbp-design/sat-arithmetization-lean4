# Exploration matricielle, arithmétisation de SAT et vérification formelle (Lean 4)

Ce dépôt présente une démarche exploratoire autour du problème de satisfiabilité booléenne (**SAT / 3SAT**) et de la question **P vs NP**, menée avec l'assistance d'outils d'intelligence artificielle et validée à l'aide de l'assistant de preuve **Lean 4**.

## Genèse et démarche scientifique

1. **Intuition initiale** : Représenter les contraintes d'un problème 3SAT sous forme de tableaux et de calculs matriciels afin d'évaluer le nombre d'opérations élémentaires sur des instances de petite taille ($n = 2, 3, 4$ littéraux).
2. **Analyse critique et limites** : L'extension combinatoire montre que le comptage des configurations conserve une complexité asymptotique exponentielle en $\mathcal{O}(2^n)$, et qu'un simple comptage additif génère des faux positifs sur les formules insatisfiables (**UNSAT**).
3. **Correction algébrique et preuve formelle** : Le modèle a été corrigé par une arithmétisation polynomiale exacte, dont l'équivalence stricte avec la logique booléenne (absence de faux positifs et de faux négatifs) a été formellement démontrée en **Lean 4**.

## Portée de la preuve formelle : Exactitude vs Complexité

Il est important de distinguer deux notions fondamentales en informatique théorique :

* **L'exactitude logique (*Soundness & Completeness*) — Certifiée ici :** Le théorème démontré en Lean 4 garantit que pour toute assignation donnée, l'évaluation du polynôme coïncide à 100 % avec la vérité booléenne de la formule CNF, sans aucun faux positif ni faux négatif.
* **La complexité algorithmique (*P vs NP*) — Non résolue par ce modèle :** Cette équivalence porte sur l'évaluation d'une configuration donnée. La recherche d'une solution valide parmi l'ensemble des $2^n$ combinaisons possibles conserve une complexité exponentielle en $\mathcal{O}(2^n)$ dans le pire des cas. Ce dépôt ne constitue donc pas une preuve de $P = NP$, mais la formalisation rigoureuse d'une méthode d'arithmétisation exacte.

## Contenu du dépôt

* [`etude_sat_exploration.md`](./etude_sat_exploration.md) : Document complet détaillant le cadre théorique, l'analyse des cas à 2, 3 et 4 littéraux, le comptage optimisé des opérations et le bilan de complexité.
* [`solver.py`](./solver.py) : Implémentation Python de l'arithmétisation polynomiale exacte, accompagnée de tests unitaires sur des instances satisfiables et insatisfiables.
* [`Arithmetization.lean`](./Arithmetization.lean) : Preuve formelle autonome en Lean 4 certifiant le théorème `arithmetization_sound_and_complete` (équivalence entre le score polynomial et la satisfiabilité logique pour toute formule CNF).
* [`CITATION.cff`](./CITATION.cff) : Fichier de métadonnées permettant de citer ce travail au format académique.

## Vérification rapide

* **En ligne (sans installation)** : Copier le contenu de `Arithmetization.lean` dans l'éditeur officiel [Lean 4 Web](https://live.lean-lang.org/) pour vérifier la validation complète du théorème.
* **En local (Python 3)** : Exécuter `python solver.py` pour lancer les tests de validation sur les cas d'exemple.

## Auteur

**Guillaume TESAN** — Dipl.-Ing.  
Tél. : 06 58 75 99 88  
Décembre 2026

## Licence

Ce projet est mis à disposition sous licence **MIT** (pour le code source Python et Lean 4) et **CC-BY 4.0** (pour l'étude théorique). Toute réutilisation ou citation doit mentionner l'auteur original.
