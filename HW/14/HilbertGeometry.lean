namespace HilbertPlane

/-! ### 1. 基本無定義元素 (Primitive Notions) -/

opaque Point : Type
opaque Line : Type

/-! ### 2. 基本關係與幾何物件定義 -/

opaque On : Point → Line → Prop

opaque Between : Point → Point → Point → Prop
notation:50 A " -[" B "]- " C => Between A B C

opaque SegCong : Point → Point → Point → Point → Prop

opaque AngCong : Point → Point → Point → Point → Point → Point → Prop

def Collinear (A B C : Point) : Prop :=
  ∃ l : Line, On A l ∧ On B l ∧ On C l

def Parallel (l₁ l₂ : Line) : Prop :=
  l₁ ≠ l₂ ∧ ¬ ∃ P : Point, On P l₁ ∧ On P l₂

def SameSide (A B : Point) (l : Line) : Prop :=
  ¬ On A l ∧ ¬ On B l ∧ ¬ ∃ X : Point, On X l ∧ (A -[X]- B)

def OnRay (O A P : Point) : Prop :=
  P = A ∨ (O -[P]- A) ∨ (O -[A]- P)

structure Triangle where
  A : Point
  B : Point
  C : Point
  noncollinear : ¬ Collinear A B C

/-! ### 3. 第一組：結合公理 (Axioms of Incidence) -/

axiom line_existence (A B : Point) (h : A ≠ B) :
  ∃ l : Line, On A l ∧ On B l

axiom line_uniqueness (A B : Point) (l₁ l₂ : Line) (h : A ≠ B) :
  On A l₁ → On B l₁ → On A l₂ → On B l₂ → l₁ = l₂

axiom line_two_points (l : Line) :
  ∃ A B : Point, A ≠ B ∧ On A l ∧ On B l

axiom three_noncollinear_points :
  ∃ A B C : Point, ¬ Collinear A B C

/-! ### 4. 第二組：順序公理 (Axioms of Order) -/

axiom between_symm {A B C : Point} :
  (A -[B]- C) → (C -[B]- A)

axiom between_distinct {A B C : Point} :
  (A -[B]- C) → (A ≠ B ∧ B ≠ C ∧ A ≠ C)

axiom between_collinear {A B C : Point} :
  (A -[B]- C) → Collinear A B C

axiom between_extension (A C : Point) (h : A ≠ C) :
  ∃ B : Point, A -[C]- B

axiom between_exclusive {A B C : Point} :
  (A -[B]- C) → ¬ (B -[A]- C)

axiom pasch (T : Triangle) (l : Line)
    (hA : ¬ On T.A l) (hB : ¬ On T.B l) (hC : ¬ On T.C l)
    (hAB : ∃ D : Point, On D l ∧ (T.A -[D]- T.B)) :
    (∃ E : Point, On E l ∧ (T.A -[E]- T.C)) ∨
    (∃ F : Point, On F l ∧ (T.B -[F]- T.C))

/-! ### 5. 第三組：全等公理 (Axioms of Congruence) -/

axiom seg_construct (A B C D : Point) (hAB : A ≠ B) (hCD : C ≠ D) :
  ∃ E : Point, OnRay C D E ∧ SegCong A B C E

axiom seg_refl (A B : Point) :
  SegCong A B A B

axiom seg_symm {A B C D : Point} :
  SegCong A B C D → SegCong C D A B

axiom seg_symm_endpoints (A B : Point) :
  SegCong A B B A

axiom seg_trans {A B C D E F : Point} :
  SegCong A B C D → SegCong C D E F → SegCong A B E F

axiom seg_add {A B C A' B' C' : Point} :
  (A -[B]- C) → (A' -[B']- C') →
  SegCong A B A' B' → SegCong B C B' C' → SegCong A C A' C'

-- 修正：純 Lean 4 標準庫不使用 ∃!，改用存在且唯一寫法
axiom ang_construct (A B C D E P : Point) (l : Line)
    (h_noncol : ¬ Collinear A B C)
    (hD : On D l) (hE : On E l) (hDE : D ≠ E) (hP : ¬ On P l) :
    ∃ F : Point, (SameSide F P l ∧ AngCong A B C F D E) ∧
      ∀ F' : Point, (SameSide F' P l ∧ AngCong A B C F' D E) → F' = F

axiom ang_refl {A B C : Point} (h : ¬ Collinear A B C) :
  AngCong A B C A B C

axiom ang_symm_rays {A B C : Point} (h : ¬ Collinear A B C) :
  AngCong A B C C B A

axiom ang_trans {A B C D E F G H I : Point} :
  AngCong A B C D E F → AngCong D E F G H I → AngCong A B C G H I

axiom sas_congruence {A B C A' B' C' : Point}
    (h1 : ¬ Collinear A B C) (h2 : ¬ Collinear A' B' C')
    (hAB : SegCong A B A' B')
    (hAC : SegCong A C A' C')
    (hAng : AngCong B A C B' A' C') :
    AngCong A B C A' B' C' ∧ AngCong A C B A' C' B' ∧ SegCong B C B' C'

/-! ### 6. 第四組：平行公理 (Axiom of Parallels) -/

axiom parallel_uniqueness (l m₁ m₂ : Line) (P : Point)
    (hP_not_l : ¬ On P l)
    (hP_m1 : On P m₁) (hP_m2 : On P m₂)
    (hpar1 : Parallel l m₁) (hpar2 : Parallel l m₂) :
    m₁ = m₂

/-! ### 7. 第五組：連續公理 (Axioms of Continuity) -/

-- 修正：將變數名稱 Pₙ 與 Pₙ₊₁ 改為合法識別字 Pn 與 Pn1
inductive MultiStep (A₀ A₁ : Point) : Nat → Point → Prop
  | zero : MultiStep A₀ A₁ 0 A₀
  | one  : MultiStep A₀ A₁ 1 A₁
  | succ {n : Nat} {Pn Pn1 : Point} :
      MultiStep A₀ A₁ n Pn →
      (A₀ -[Pn]- Pn1) →
      SegCong A₀ A₁ Pn Pn1 →
      MultiStep A₀ A₁ (n + 1) Pn1

axiom archimedes (A B C D : Point) (hAB : A ≠ B) (hCD : C ≠ D) :
  ∃ (n : Nat) (Pn : Point), MultiStep A B n Pn ∧ (A -[C]- Pn)

/-! ### 8. 基礎與進階定理證明 (Theorems) -/

theorem two_lines_at_most_one_point (l₁ l₂ : Line) (P Q : Point)
    (hl : l₁ ≠ l₂) (hP1 : On P l₁) (hP2 : On P l₂)
    (hQ1 : On Q l₁) (hQ2 : On Q l₂) : P = Q := by
  by_cases hPQ : P = Q
  · exact hPQ
  · have h_eq : l₁ = l₂ := line_uniqueness P Q l₁ l₂ hPQ hP1 hQ1 hP2 hQ2
    contradiction

theorem exists_point_not_on_line (l : Line) :
    ∃ P : Point, ¬ On P l := by
  obtain ⟨A, B, C, h_noncol⟩ := three_noncollinear_points
  by_cases hA : On A l
  · by_cases hB : On B l
    · by_cases hC : On C l
      · exfalso
        apply h_noncol
        exact ⟨l, hA, hB, hC⟩
      · exact ⟨C, hC⟩
    · exact ⟨B, hB⟩
  · exact ⟨A, hA⟩

theorem noncollinear_swap_12 {A B C : Point} (h : ¬ Collinear A B C) :
    ¬ Collinear B A C := by
  intro ⟨l, hB, hA, hC⟩
  exact h ⟨l, hA, hB, hC⟩

theorem noncollinear_swap_23 {A B C : Point} (h : ¬ Collinear A B C) :
    ¬ Collinear A C B := by
  intro ⟨l, hA, hC, hB⟩
  exact h ⟨l, hA, hB, hC⟩

theorem pons_asinorum (T : Triangle)
    (h_iso : SegCong T.A T.B T.A T.C) :
    AngCong T.A T.B T.C T.A T.C T.B := by
  have h_noncol_BAC : ¬ Collinear T.B T.A T.C := noncollinear_swap_12 T.noncollinear
  have h_noncol_ACB : ¬ Collinear T.A T.C T.B := noncollinear_swap_23 T.noncollinear
  have hAC_AB : SegCong T.A T.C T.A T.B := seg_symm h_iso
  have hAng : AngCong T.B T.A T.C T.C T.A T.B := ang_symm_rays h_noncol_BAC
  obtain ⟨hBase1, _, _⟩ := sas_congruence T.noncollinear h_noncol_ACB h_iso hAC_AB hAng
  exact hBase1

end HilbertPlane
