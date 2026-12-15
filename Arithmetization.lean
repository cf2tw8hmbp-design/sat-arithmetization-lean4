-- 1. Définition des structures logiques (Littéral, Clause, Formule CNF)
inductive Literal where
  | pos (var : Nat) : Literal
  | neg (var : Nat) : Literal

abbrev Clause := List Literal
abbrev CNF := List Clause
abbrev Assignment := Nat → Bool

-- 2. Évaluation booléenne classique (la vérité logique)
def evalLitBool (a : Assignment) : Literal → Bool
  | .pos v => a v
  | .neg v => !(a v)

def evalClauseBool (a : Assignment) (c : Clause) : Bool :=
  c.any (evalLitBool a)

def evalCNFBool (a : Assignment) (f : CNF) : Bool :=
  f.all (evalClauseBool a)

-- 3. Produit d'une liste d'entiers et arithmétisation polynomiale
def prodList : List Nat → Nat
  | [] => 1
  | x :: xs => x * prodList xs

def evalLitPoly (a : Assignment) : Literal → Nat
  | .pos v => if a v then 1 else 0
  | .neg v => 1 - (if a v then 1 else 0)

def evalClausePoly (a : Assignment) (c : Clause) : Nat :=
  1 - prodList (c.map (fun l => 1 - evalLitPoly a l))

def evalCNFPoly (a : Assignment) (f : CNF) : Nat :=
  prodList (f.map (evalClausePoly a))

-- 4. Théorèmes intermédiaires (briques de la preuve)
theorem mul_eq_one_iff (a b : Nat) : a * b = 1 ↔ a = 1 ∧ b = 1 := by
  cases a with
  | zero => simp
  | succ a =>
    cases b with
    | zero => simp
    | succ b =>
      cases a with
      | zero =>
        cases b with
        | zero => decide
        | succ b => simp [Nat.succ_mul]
      | succ a =>
        simp only [Nat.succ_mul, Nat.mul_succ]
        omega

theorem prodList_eq_one_iff : ∀ (xs : List Nat),
    prodList xs = 1 ↔ ∀ x ∈ xs, x = 1
  | [] => by simp [prodList]
  | x :: xs => by
    simp only [prodList, mul_eq_one_iff, List.mem_cons, forall_eq_or_imp, prodList_eq_one_iff xs]

theorem prodList_eq_zero_iff : ∀ (xs : List Nat),
    prodList xs = 0 ↔ 0 ∈ xs
  | [] => by simp [prodList]
  | x :: xs => by
    simp only [prodList, Nat.mul_eq_zero, List.mem_cons, prodList_eq_zero_iff xs, eq_comm]

theorem one_sub_lit_poly (a : Assignment) (l : Literal) :
    1 - evalLitPoly a l = if evalLitBool a l then 0 else 1 := by
  cases l with
  | pos v =>
    simp only [evalLitPoly, evalLitBool]
    split <;> simp_all
  | neg v =>
    simp only [evalLitPoly, evalLitBool]
    split <;> simp_all

theorem evalClausePoly_eq_one_iff (a : Assignment) (c : Clause) :
    evalClausePoly a c = 1 ↔ evalClauseBool a c = true := by
  unfold evalClausePoly evalClauseBool
  have h1 : (1 - prodList (c.map (fun l => 1 - evalLitPoly a l)) = 1) ↔
            (prodList (c.map (fun l => 1 - evalLitPoly a l)) = 0) := by omega
  rw [h1, prodList_eq_zero_iff, List.mem_map, List.any_eq_true]
  constructor
  · intro ⟨l, hl, hzero⟩
    rw [one_sub_lit_poly] at hzero
    refine ⟨l, hl, ?_⟩
    cases h : evalLitBool a l with
    | true => rfl
    | false => rw [h] at hzero; contradiction
  · intro ⟨l, hl, htrue⟩
    refine ⟨l, hl, ?_⟩
    rw [one_sub_lit_poly, htrue]
    rfl

-- 5. THÉORÈME PRINCIPAL D'ÉQUIVALENCE
-- Prouve que le score polynomial vaut 1 <=> la formule SAT est vraie
theorem arithmetization_sound_and_complete (a : Assignment) (f : CNF) :
    evalCNFPoly a f = 1 ↔ evalCNFBool a f = true := by
  unfold evalCNFPoly evalCNFBool
  rw [prodList_eq_one_iff, List.all_eq_true]
  simp only [List.mem_map, forall_exists_index, and_imp, forall_apply_eq_imp_iff₂]
  constructor
  · intro h c hc
    exact (evalClausePoly_eq_one_iff a c).mp (h c hc)
  · intro h c hc
    exact (evalClausePoly_eq_one_iff a c).mpr (h c hc)
