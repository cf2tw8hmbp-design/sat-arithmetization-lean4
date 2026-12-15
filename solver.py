"""
Solveur algébrique exact pour 3SAT par arithmétisation polynomiale multilinéaire.
Auteur : Guillaume TESAN (Ingénieur)
Date : Décembre 2026
"""

import itertools


def evaluate_clause_exact(clause, assignment):
    """Retourne 1 si la clause est satisfaite par l'assignation, 0 sinon."""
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


if __name__ == "__main__":
    # --- TEST 1 : L'exemple du club à 3 littéraux (A, B, C) ---
    club_clauses = [[1, 2, 3], [-1, -2], [-1, 3]]
    print("Test Club :", exact_polynomial_3sat_solver(club_clauses, 3))
    # Résultat attendu : {'status': 'SAT', 'solution': {1: 0, 2: 0, 3: 1}}

    # --- TEST 2 : Le cas piège insatisfiable (les 8 clauses possibles sur 3 variables) ---
    trap_clauses = [
        [1, 2, 3], [1, 2, -3], [1, -2, 3], [1, -2, -3],
        [-1, 2, 3], [-1, 2, -3], [-1, -2, 3], [-1, -2, -3]
    ]
    print("Test Piège :", exact_polynomial_3sat_solver(trap_clauses, 3))
    # Résultat attendu : {'status': 'UNSAT', 'solution': None}
