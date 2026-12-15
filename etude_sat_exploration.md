# La problématique de P, NP et SAT
**Étude exploratoire d’une méthode de comptage homogène et d’arithmétisation exacte appliquée aux cas à deux, trois et quatre littéraux**

---

## 1. Introduction

La question **P versus NP** occupe une place centrale en théorie de la complexité. Elle demande si tout problème dont une solution peut être vérifiée efficacement peut également être résolu efficacement. Parmi les problèmes les plus étudiés dans ce cadre figure **SAT**, le problème de satisfiabilité booléenne, ainsi que sa variante **3SAT**.

Le présent document propose une démarche exploratoire fondée sur des tableaux de contraintes et sur un comptage explicite des opérations nécessaires aux calculs matriciels associés à SAT. Afin d’établir une comparaison rigoureuse, la même convention de comptage optimisée (passage unique sur chaque tableau) est appliquée de manière uniforme aux cas à 2, 3 et 4 littéraux. L’étude est complétée par la formulation algébrique exacte permettant de garantir la rigueur logique (SAT / UNSAT) sans faux positifs.

Le document est organisé en six parties :
1. Rappel du cadre théorique.
2. Étude du cas à deux littéraux (2SAT).
3. Étude du cas à trois littéraux (3SAT — comptage optimisé).
4. Étude du cas à quatre littéraux (4SAT — comptage optimisé).
5. Synthèse comparative et vérification de la croissance exponentielle.
6. Annexe — Arithmétisation exacte et implémentation Python vérifiée.

---

## 2. Cadre théorique

### 2.1. La classe NP-complet

Si l’on trouvait un algorithme polynomial pour résoudre ne serait-ce qu’un seul problème NP-complet, alors tous les problèmes de la classe NP pourraient également être résolus en temps polynomial, ce qui répondrait positivement à la question $P = NP$.

Quelques exemples classiques de problèmes NP-complets incluent :
* **Le problème du voyageur de commerce** : trouver le plus court chemin permettant de visiter un ensemble de villes et de revenir au point de départ.
* **Le problème du sac à dos** : sélectionner des objets avec poids et valeurs pour maximiser la valeur totale sans dépasser une capacité donnée.
* **Le problème de la couverture par sommets** : choisir le plus petit ensemble de sommets d’un graphe couvrant toutes les arêtes.
* **Le problème de la clique** : trouver le plus grand sous-graphe complet au sein d’un graphe donné.

### 2.2. De 1SAT à 3SAT

* **1SAT (Classe P)** : chaque clause contient 1 littéral. Résolution triviale en temps linéaire.
* **2SAT (Classe P)** : chaque clause contient 2 littéraux. Résoluble en temps polynomial via un graphe d’implications.
* **3SAT (NP-complet)** : chaque clause contient 3 littéraux. Il constitue le seuil où apparaît l’explosion combinatoire dans les algorithmes classiques.

---

## 3. Étude du cas à deux littéraux (Exemple fonctionnel)

### 3.1. Exemple introductif et résolution logique

Deux personnes — Alice ($A$) et Bob ($B$) — souhaitent entrer dans un club selon deux contraintes :
* Au moins l'un des deux doit entrer : $(A \lor B)$
* Si Alice entre, Bob ne peut pas entrer : $(
eg A \lor 
eg B)$

**Résolution logique :**
* Si Alice entre ($A$), Bob ne peut pas entrer ($
eg B$) $ightarrow$ configuration $(A, 
eg B)$ valide.
* Si Alice n'entre pas ($
eg A$), Bob doit entrer ($B$) $ightarrow$ configuration $(
eg A, B)$ valide.

Les configurations $(A, B)$ et $(
eg A, ¬B)$ sont exclues. Le problème est satisfiable (**SAT**).

### 3.2. Tableaux de contraintes (2 littéraux)

*Convention : $X$ désigne l'entrée dans le club ; $(X)$ ou $-X$ désigne l'exclusion.*

**Tableau 1 — Ensemble des possibilités (2 littéraux)**

| Catégorie | Combinaisons |
| :--- | :--- |
| Cas simples | A, B |
| Cas complet (paire) | AB |

**Tableau 2 — Contraintes initiales et réécrites**

| Règle | Contraintes initiales | Contraintes réécrites |
| :--- | :--- | :--- |
| Contrainte 1 | A &nbsp;&nbsp; B | (A) &nbsp;&nbsp; (B) |
| Contrainte 2 | (A) &nbsp;&nbsp; (B) | A &nbsp;&nbsp; B |

### 3.3. Calcul matriciel et comptage optimisé (2 littéraux)

En appliquant la méthode homogène (passage unique sur les tableaux) :

1. **Calcul matriciel principal $K$ (littéraux simples $A, B$) :**
   $$K = [E \quad F] \cdot 	ext{diag}(A,B) + [G \quad H] \cdot 	ext{diag}(A,B)$$
   Avec les coefficients extraits du tableau $2 	imes 2$ : $E = 1 	imes (1/1) 	imes (-1)$, $F = 1 	imes (1/1) 	imes (-1)$, $G = 1 	imes (1/1) 	imes 1$, $H = 1 	imes (1/1) 	imes 1$.
   * **Vérifications** : Lecture unique du tableau (2 lignes $	imes$ 2 colonnes) = **4 vérifications**.
   * **Arithmétique** : 4 coefficients (4 divisions, 8 multiplications) + produits diagonaux et somme (4 multiplications, 2 additions) = **18 opérations**.
   * **Total $K$** : **22 opérations**.

2. **Calcul final réduit $L$ (paire $AB$) :**
   $$L = [D] \cdot AB \quad 	ext{avec} \quad D = (2/2 - 0)^2 \cdot (0 - 2/2)^2$$
   * **Vérifications** : Lecture des 4 cases remplies = **4 vérifications**.
   * **Arithmétique** : 2 divisions + 2 soustractions + 2 carrés (multiplications) + 1 produit entre parenthèses + 1 produit par $AB$ = **8 opérations**.
   * **Total $L$** : **12 opérations**.

**Total global pour 2 littéraux :** $22 + 12 = \mathbf{34	ext{ opérations}}$.

---

## 4. Étude du cas à trois littéraux (Comptage optimisé)

### 4.1. Exemple introductif : l'entrée au club

Trois personnes — Alice ($A$), Bob ($B$) et Charlie ($C$) — sont soumises aux règles :
* $(A \lor B \lor C)$ — Au moins une personne entre.
* $(
eg A \lor 
eg B)$ — Alice et Bob n'entrent pas ensemble.
* $(
eg A \lor C)$ — Si Alice entre, Charlie entre (ou selon la contrainte du tableau : Charlie entre si Alice n'entre pas).

**Solutions valides :** $(
eg A, 
eg B, C)$ pour la formule stricte $(A \lor B \lor C) \land (
eg A \lor 
eg B) \land (
eg A \lor C)$.

### 4.2. Tableaux de contraintes (3 littéraux)

**Tableau 3 — Ensemble des possibilités (3 littéraux)**

| Catégorie | Combinaisons |
| :--- | :--- |
| Cas simples | A, B, C |
| Cas par paires | AB, BC, AC |
| Cas complet | ABC |

**Tableau 4 — Contraintes initiales et réécrites**

| Règle | Contraintes initiales | Contraintes réécrites |
| :--- | :--- | :--- |
| Contrainte 1 | A &nbsp;&nbsp; B &nbsp;&nbsp; C | A &nbsp;&nbsp; B &nbsp;&nbsp; C |
| Contrainte 2 | (A) &nbsp;&nbsp; (B) &nbsp;&nbsp; — | A &nbsp;&nbsp; B &nbsp;&nbsp; — |
| Contrainte 3 | (A) &nbsp;&nbsp; — &nbsp;&nbsp; C | A &nbsp;&nbsp; — &nbsp;&nbsp; (C) |

### 4.3. Calcul matriciel et comptage optimisé (3 littéraux)

Afin d'harmoniser le comptage de 3 littéraux avec celui de 4 littéraux, on supprime le rescannage redondant de $K$ au profit d'un passage unique de lecture sur le tableau de contraintes.

1. **Calcul matriciel principal $K$ (littéraux simples — version optimisée) :**
   $$K = [0 \quad 0 \quad 1] \cdot 	ext{diag}(A,B,C) + [-1 \quad -1 \quad 0] \cdot 	ext{diag}(A,B,C) = 	ext{diag}(-A,-B,C)$$
   * **Vérifications** : Passage unique sur le tableau utile (2 lignes $	imes$ 3 colonnes des contraintes 2 et 3) = **6 vérifications**.
   * **Arithmétique** : Construction de $C$ (2 divisions, 3 multiplications), construction de $-A$ et $-B$ (2 divisions, 4 multiplications), et produits avec les matrices diagonales (6 multiplications) = **17 opérations**.
   * **Total $K$ optimisé** : **23 opérations**.

2. **Calcul des paires $L$ (sur tableau étendu $6 	imes 2$) :**
   $$L = [D \quad E \quad F] \cdot 	ext{diag}(0,AB,AC) + [G \quad H \quad I] \cdot 	ext{diag}(0,0,BC)$$
   * **Vérifications** : Passage unique sur $6 	imes 2$ cases = **12 vérifications**.
   * **Arithmétique** : 6 opérations pour $E$, 6 pour $F$, 6 pour $I$, et 3 affectations nulles ($D, G, H$) = **21 opérations**.
   * **Total $L$** : **33 opérations**.

3. **Calcul final réduit $M$ (triplet $ABC$) :**
   $$M = \left[(0 - 2/2)^2 \cdot (1/1 - 1/1)^2 \cdot (1/1)^2ight] \cdot ABC$$
   * **Vérifications** : Lecture des 5 cellules remplies = **5 vérifications**.
   * **Arithmétique** : Évaluation des parenthèses et produit par $ABC$ = **14 opérations**.
   * **Total $M$** : **19 opérations**.

**Total global optimisé pour 3 littéraux :** $23 + 33 + 19 = \mathbf{75	ext{ opérations}}$.

---

## 5. Étude du cas à quatre littéraux (Comptage optimisé)

### 5.1. Tableaux de contraintes (4 littéraux)

**Tableau 5 — Ensemble des possibilités (4 littéraux)**

| Catégorie | Combinaisons |
| :--- | :--- |
| Littéraux simples | A, B, C, D |
| Paires | AB, AC, BC, AD, BD, CD |
| Triplets | ABC, ACD, ABD, BCD |
| Cas complet | ABCD |

**Tableau 6 — Contraintes de référence et réécrites (4 littéraux)**

| Ligne | Contraintes initiales | Contraintes réécrites |
| :--- | :--- | :--- |
| 1 | (A) &nbsp;&nbsp; (B) &nbsp;&nbsp; — &nbsp;&nbsp; — | A &nbsp;&nbsp; B &nbsp;&nbsp; — &nbsp;&nbsp; — |
| 2 | (A) &nbsp;&nbsp; — &nbsp;&nbsp; C &nbsp;&nbsp; — | A &nbsp;&nbsp; — &nbsp;&nbsp; (C) &nbsp;&nbsp; — |
| 3 | — &nbsp;&nbsp; — &nbsp;&nbsp; C &nbsp;&nbsp; D | — &nbsp;&nbsp; — &nbsp;&nbsp; (C) &nbsp;&nbsp; (D) |

### 5.2. Calcul matriciel et comptage optimisé (4 littéraux)

1. **Calcul matriciel principal $K$ (littéraux simples) :**
   $$K = [E \quad F \quad G \quad H] \cdot 	ext{diag}(A,B,C,D) + [I \quad J \quad K \quad L] \cdot 	ext{diag}(A,B,C,D)$$
   * **Vérifications** : Lecture globale du tableau ($3 	imes 4$) = **12 vérifications**.
   * **Arithmétique** : 13 opérations pour les coefficients (5 divisions, 8 multiplications) + 12 opérations pour les produits et la somme vectorielle (8 multiplications, 4 additions) = **25 opérations**.
   * **Total $K$** : **37 opérations**.

2. **Calcul des paires $L_1$ (sur tableau étendu $6 	imes 2$) :**
   $$L_1 = [D \quad E \quad F \quad G] \cdot 	ext{diag}(0,AB,AC,AD) + [H \quad I \quad J \quad K] \cdot 	ext{diag}(0,0,BC,BD) + [\dots]$$
   * **Vérifications** : Passage unique sur $6 	imes 2$ cases utiles = **12 vérifications**.
   * **Arithmétique** : 9 divisions + 18 multiplications + 7 affectations nulles = **34 opérations**.
   * **Total $L_1$** : **46 opérations**.

3. **Calcul des triplets $M$ (sur tableau $6 	imes 3$) :**
   $$M = [E \quad F \quad G \quad H] \cdot 	ext{diag}(ABC,ACD,ABD,BCD)$$
   * **Vérifications** : Passage unique sur $6 	imes 3$ cases = **18 vérifications**.
   * **Arithmétique** : 9 divisions + 18 multiplications = **27 opérations**.
   * **Total $M$** : **45 opérations**.

4. **Calcul final réduit $G_1$ (cas complet $ABCD$) :**
   $$G_1 = \left[(0 - 2/2)^2 \cdot (1/1 - 1/1)^2 \cdot (2/2)^2ight] \cdot ABCD$$
   * **Vérifications** : Lecture des 6 cases remplies = **6 vérifications**.
   * **Arithmétique** : Évaluation des trois parenthèses et produits = **14 opérations**.
   * **Total $G_1$** : **20 opérations**.

**Total global optimisé pour 4 littéraux :** $37 + 46 + 45 + 20 = \mathbf{148	ext{ opérations}}$.

---

## 6. Synthèse comparative et vérification de la croissance

### 6.1. Tableau comparatif global (Méthode homogène optimisée)

| Nombre de littéraux ($n$) | Détail par étape | Total global d'opérations | Facteur de croissance |
| :--- | :--- | :--- | :--- |
| $n = 2$ littéraux | $K(22) + L(12)$ | **34** | — |
| $n = 3$ littéraux | $K(23) + L(33) + M(19)$ | **75** | $	imes 2,21$ (+41) |
| $n = 4$ littéraux | $K(37) + L_1(46) + M(45) + G_1(20)$ | **148** | $	imes 1,97$ (+73) |

### 6.2. Verdict mathématique : une croissance exponentielle

Même avec le comptage optimisé (passage unique sur les tableaux), le nombre total d'opérations double quasiment à chaque ajout d'un littéral ($34 ightarrow 75 ightarrow 148$).

Cette progression suit directement la loi combinatoire des sous-ensembles construits dans les tableaux de possibilités :
$$\sum_{k=1}^{n} inom{n}{k} = 2^n - 1 	ext{ configurations}$$

* Pour $n = 2$ : $2 + 1 = 3$ configurations.
* Pour $n = 3$ : $3 + 3 + 1 = 7$ configurations.
* Pour $n = 4$ : $4 + 6 + 4 + 1 = 15$ configurations.

L'optimisation par passage unique réduit la constante multiplicative, mais la complexité asymptotique reste en $\mathcal{O}(2^n)$, c'est-à-dire exponentielle.

---

## Annexe — Arithmétisation exacte et implémentation Python vérifiée

### A.1. Correction algébrique : élimination des faux positifs

Un simple comptage additif des présences de variables dans un tableau peut générer des faux positifs sur des formules insatisfiables (UNSAT), car les signes opposés ($A$ et $
eg A$) ne s'annulent pas.

Pour obtenir une évaluation algébrique 100 % exacte (compatible avec une vérification formelle de type Lean), on encode chaque variable $x_k \in \{0,1\}$ ($0 = 	ext{Faux}$, $1 = 	ext{Vrai}$) par un polynôme multilinéaire :
* Littéral positif $x_k \mapsto x_k$
* Littéral négatif $
eg x_k \mapsto (1 - x_k)$

Une clause $j$ de la forme $(L_{j,1} \lor L_{j,2} \lor L_{j,3})$ est évaluée par :
$$C_j(x) = 1 - (1 - L_{j,1})(1 - L_{j,2})(1 - L_{j,3})$$

La formule complète à $m$ clauses est évaluée par le produit global :
$$P(x_1,\dots,x_n) = \prod_{j=1}^{m} \left[1 - (1 - L_{j,1})(1 - L_{j,2})(1 - L_{j,3})ight]$$

**Propriété d'exactitude :** $P(x) = 1$ si et seulement si l'assignation $x$ satisfait simultanément toutes les clauses (**SAT**). Si $P(x) = 0$ pour l'ensemble des $2^n$ assignations, la formule est garantie insatisfiable (**UNSAT**).

### A.2. Implémentation Python exacte et tests de validation

```python
import itertools

def evaluate_clause_exact(clause, assignment):
    """Retourne 1 si la clause est satisfaite, 0 sinon."""
    product_false = 1
    for lit in clause:
        var = abs(lit)
        val = assignment[var]  # 1 pour Vrai, 0 pour Faux
        lit_val = val if lit > 0 else (1 - val)
        product_false *= (1 - lit_val)
    return 1 - product_false

def exact_polynomial_3sat_solver(clauses, n_vars):
    """Solveur algébrique exact sans faux positifs (complexité pire cas O(2^n))."""
    for bits in itertools.product([0, 1], repeat=n_vars):
        assignment = {i + 1: bits[i] for i in range(n_vars)}
        
        total_score = 1
        for clause in clauses:
            total_score *= evaluate_clause_exact(clause, assignment)
            if total_score == 0:
                break  # Court-circuit dès qu'une clause échoue
                
        if total_score == 1:
            return {"status": "SAT", "solution": assignment}
            
    return {"status": "UNSAT", "solution": None}

# --- TEST 1 : L'exemple du club à 3 littéraux (A, B, C) ---
club_clauses = [[1, 2, 3], [-1, -2], [-1, 3]]
print("Test Club :", exact_polynomial_3sat_solver(club_clauses, 3))
# Résultat : {'status': 'SAT', 'solution': {1: 0, 2: 0, 3: 1}}

# --- TEST 2 : Le cas piège insatisfiable (les 8 clauses possibles sur 3 variables) ---
trap_clauses = [
    [1, 2, 3], [1, 2, -3], [1, -2, 3], [1, -2, -3],
    [-1, 2, 3], [-1, 2, -3], [-1, -2, 3], [-1, -2, -3]
]
print("Test Piège :", exact_polynomial_3sat_solver(trap_clauses, 3))
# Résultat : {'status': 'UNSAT', 'solution': None}
```

---

## Auteur

**Guillaume TESAN**  
Ingénieur  
Tél. : 06 58 75 99 88  
Décembre 2026
