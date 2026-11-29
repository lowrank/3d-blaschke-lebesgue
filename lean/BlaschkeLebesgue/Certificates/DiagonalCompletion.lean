module

public import BlaschkeLebesgue.Certificates.CompletionBudgetSoundness

/-! The completion estimate on a line, extended horizontally by verified secant bounds. -/

@[expose] public noncomputable section

open Set

namespace BlaschkeLebesgue.Certificates.DiagonalCompletion

open ParameterCover CompletionBudget

def pivot : ℚ := 763 / 10000
def low : ℚ := -1 / 50
def high : ℚ := 1 / 50
def height : ℚ := 1047 / 1000000
def slope : ℚ := 1093 / 50000
def anchor (b : ℝ) : ℝ := max 0 ((pivot : ℝ) - b)

def Bounded (q : Box) : Prop :=
  ∀ {x y b : ℝ}, q.Contains x b → q.Contains y b → x ≤ y → 0 ≤ x → 0 ≤ b → y+b ≤ 2/25 →
    (y+b ≤ (pivot : ℝ) → Completion.F y b - Completion.F x b ≤ (high : ℝ) * (y-x)) ∧
    ((pivot : ℝ) ≤ x+b → (low : ℝ) * (y-x) ≤ Completion.F y b - Completion.F x b)

theorem outside {q : Box} (h : 2 / 25 < q.aLo + q.bLo) : Bounded q := by
  intro x y b hx _ hxy _ _ hdom
  have hh : (2/25 : ℝ) < (q.aLo : ℝ) + (q.bLo : ℝ) := by
    simpa only [Rat.cast_div, Rat.cast_ofNat, Rat.cast_add] using (Rat.cast_lt (K := ℝ)).2 h
  exact False.elim (by linarith only [hh, hx.1, hx.2.2.1, hxy, hdom])

theorem splitB {q : Box} (l : Bounded q.leftB) (r : Bounded q.rightB) : Bounded q := by
  intro x y b hx hy hxy hx0 hb0 hdom
  by_cases h : b ≤ (q.bMid : ℝ)
  · exact l ⟨hx.1,hx.2.1,hx.2.2.1,h⟩ ⟨hy.1,hy.2.1,hy.2.2.1,h⟩ hxy hx0 hb0 hdom
  · have hh := (lt_of_not_ge h).le
    exact r ⟨hx.1,hx.2.1,hh,hx.2.2.2⟩ ⟨hy.1,hy.2.1,hh,hy.2.2.2⟩ hxy hx0 hb0 hdom

theorem splitA {q : Box} (l : Bounded q.leftA) (r : Bounded q.rightA) : Bounded q := by
  intro x y b hx hy hxy hx0 hb0 hdom
  let m : ℝ := q.aMid
  by_cases h : y ≤ m
  · exact l ⟨hx.1,hxy.trans h,hx.2.2⟩ ⟨hy.1,h,hy.2.2⟩ hxy hx0 hb0 hdom
  by_cases k : m ≤ x
  · exact r ⟨k,hx.2.1,hx.2.2⟩ ⟨k.trans hxy,hy.2.1,hy.2.2⟩ hxy hx0 hb0 hdom
  have hxm : x ≤ m := (lt_of_not_ge k).le
  have hmy : m ≤ y := (lt_of_not_ge h).le
  have h₁ := l (x := x) (y := m) (b := b) ⟨hx.1,hxm,hx.2.2⟩
    ⟨hx.1.trans hxm,le_rfl,hx.2.2⟩ hxm hx0 hb0 (by linarith)
  have h₂ := r (x := m) (y := y) (b := b) ⟨le_rfl,hmy.trans hy.2.1,hx.2.2⟩
    ⟨hmy,hy.2.1,hy.2.2⟩ hmy (hx0.trans hxm) hb0 hdom
  constructor
  · intro hr
    have ht := add_le_add (h₁.1 (by linarith)) (h₂.1 hr)
    linarith only [ht]
  · intro hr
    have ht := add_le_add (h₁.2 hr) (h₂.2 (by linarith))
    linarith only [ht]

theorem of_gradient {q : Box} {p n : ℕ} {I : FixedPoint.Interval}
    (hc : ProjectiveGradientIntegral.check p n true (ProjectiveAnalyticBounds.boxA p q)
      (ProjectiveAnalyticBounds.boxB p q) = some I) (hn : 0 < n)
    (hu : pivot < q.aLo+q.bLo ∨ ProjectiveAnalyticBounds.ratValue p I.hi ≤ high)
    (hl : q.aHi+q.bHi < pivot ∨ low ≤ ProjectiveAnalyticBounds.ratValue p I.lo) :
    Bounded q := by
  intro x y b hx hy hxy hx0 hb0 hdom
  have hy0 := hx0.trans hxy
  have hxdom : x+b ≤ 2/25 := by linarith
  have h := ProjectiveGradientIntegral.check_sound (fixed := b) hc hn hxy
    (fun z hz ↦ ProjectiveAnalyticBounds.boxA_contains (q := q) ⟨hx.1.trans hz.1, hz.2.trans hy.2.1⟩)
    (fun _ _ ↦ ProjectiveAnalyticBounds.boxB_contains (q := q) hx.2.2)
    (fun z hz ↦ ⟨hx0.trans hz.1, hb0, by change z+b ≤ 1/10; linarith [hz.2]⟩)
  change _ ≤ Completion.fixedSquareIntegral y b - Completion.fixedSquareIntegral x b ∧
    Completion.fixedSquareIntegral y b - Completion.fixedSquareIntegral x b ≤ _ at h
  rw [← Completion.F_eq_fixedSquareIntegral hy0 hb0 hdom,
      ← Completion.F_eq_fixedSquareIntegral hx0 hb0 hxdom] at h
  constructor
  · intro hz
    rcases hu with hu | hu
    · have h' : (pivot : ℝ) < (q.aLo : ℝ) + (q.bLo : ℝ) := by exact_mod_cast hu
      linarith only [hz, h', hy.1, hy.2.2.1]
    · exact h.2.trans (mul_le_mul_of_nonneg_right (ProjectiveAnalyticBounds.value_le hu)
        (sub_nonneg.mpr hxy))
  · intro hz
    rcases hl with hl | hl
    · have h' : (q.aHi : ℝ) + (q.bHi : ℝ) < (pivot : ℝ) := by exact_mod_cast hl
      linarith only [hz, h', hx.2.1, hx.2.2.2]
    · exact (mul_le_mul_of_nonneg_right (ProjectiveAnalyticBounds.le_value hl)
        (sub_nonneg.mpr hxy)).trans h.1

theorem sufficient (hgrad : Bounded ParameterCover.root)
    (hline : ∀ b ∈ Icc (0 : ℝ) (2/25), (height : ℝ) + (slope : ℝ)*b ≤ Completion.F (anchor b) b)
    {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hab : a+b ≤ 2/25) :
    pairLower a b ≤ Completion.F a b := by
  have hb1 : b ≤ 2/25 := by linarith
  have hp0 : 0 ≤ (pivot : ℝ) := by norm_num [pivot]
  have hp1 : (pivot : ℝ) ≤ 2/25 := by norm_num [pivot]
  have ha0 : 0 ≤ anchor b := le_max_left _ _
  have hab' : anchor b+b ≤ 2/25 := by
    unfold anchor
    rcases le_total 0 ((pivot : ℝ)-b) with h | h
    · rw [max_eq_right h]
      linarith
    · simpa only [max_eq_left h, zero_add] using hb1
  have inside (x : ℝ) (hx : 0 ≤ x) (hs : x+b ≤ 2/25) : ParameterCover.root.Contains x b := by
    norm_num [ParameterCover.root, Box.Contains]
    exact ⟨hx,by linarith,hb,hb1⟩
  have h₀ := hline b ⟨hb,hb1⟩
  have hhi := min_le_left (427/200000 : ℝ) (133/2000*(a+b)-579/200000)
  have hlo := min_le_right (427/200000 : ℝ) (133/2000*(a+b)-579/200000)
  unfold pairLower averageReal
  by_cases hs : a+b ≤ (pivot : ℝ)
  · have he : anchor b = (pivot : ℝ)-b := max_eq_right (by linarith)
    have hg := (hgrad (inside _ ha hab) (inside _ ha0 hab') (by rw [he]; linarith) ha hb hab').1
      (by rw [he]; linarith)
    rw [he] at hg h₀
    norm_num [pivot, height, high, slope] at hg h₀ hs
    by_cases hc : a+b ≤ (427/200000 + 579/200000)/(133/2000)
    · linarith only [hg,h₀,hlo,hc]
    · linarith only [hg,h₀,hhi,hs,le_of_not_ge hc]
  · have hp := (lt_of_not_ge hs).le
    have hh : anchor b ≤ a := max_le ha (by linarith)
    have hg := (hgrad (inside _ ha0 hab') (inside _ ha hab) hh ha0 hb hab).2
      (by have := le_max_right 0 ((pivot : ℝ)-b); change (pivot : ℝ) ≤ max 0 _ + b; linarith)
    have hlow : (low : ℝ) ≤ 0 := by norm_num [low]
    have he := mul_le_mul_of_nonpos_left (show (pivot : ℝ)-b ≤ anchor b from le_max_right _ _) hlow
    norm_num [pivot, height, low, slope] at hg h₀ hp he
    linarith only [hg,h₀,hhi,he,hab,hp]

end BlaschkeLebesgue.Certificates.DiagonalCompletion
