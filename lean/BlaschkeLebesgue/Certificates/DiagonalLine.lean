module

public import BlaschkeLebesgue.Certificates.DiagonalCompletion
public import BlaschkeLebesgue.Certificates.CenteredAnalyticBounds

/-! Checked lower bounds on the line used to extend the completion estimate. -/

@[expose] public noncomputable section

open Set

namespace BlaschkeLebesgue.Certificates.DiagonalCompletion

open ParameterCover ProjectiveAcceptance ProjectiveAnalyticBounds FixedPoint

def band (l r : ℚ) : Box := ⟨max 0 (pivot-r), max 0 (pivot-l), l, r⟩

def LineBound (l r : ℚ) : Prop :=
  ∀ b ∈ Icc (l : ℝ) (r : ℝ), (height : ℝ) + (slope : ℝ)*b ≤ Completion.F (anchor b) b

theorem joinLine {l m r : ℚ} (hl : LineBound l m) (hr : LineBound m r) : LineBound l r := by
  intro b hb
  rcases le_total b (m : ℝ) with hm | hm
  · exact hl _ ⟨hb.1,hm⟩
  · exact hr _ ⟨hm,hb.2⟩

theorem anchor_mem {l r : ℚ} {b : ℝ} (hb : b ∈ Icc (l : ℝ) (r : ℝ)) :
    (band l r).Contains (anchor b) b := by
  change ((max 0 (pivot-r) : ℚ) : ℝ) ≤ anchor b ∧ anchor b ≤ ((max 0 (pivot-l) : ℚ) : ℝ) ∧ _
  push_cast
  exact ⟨max_le_max le_rfl (by linarith [hb.2]), max_le_max le_rfl (by linarith [hb.1]), hb⟩

theorem anchor_domain {b : ℝ} (hhi : b ≤ 2/25) :
    0 ≤ anchor b ∧ anchor b+b ≤ 2/25 := by
  refine ⟨le_max_left _ _, ?_⟩
  unfold anchor
  rcases le_total 0 ((pivot : ℝ)-b) with hm | hm
  · rw [max_eq_right hm]
    norm_num [pivot]
  · simpa only [max_eq_left hm, zero_add] using hhi

theorem uniform_line {l r : ℚ} {n : ℕ} {v : ℤ} (hl : 0 ≤ l) (hr : r ≤ 2/25) (hn : 0<n)
    (hc : ∃ masks : Array ℕ, CenteredProjective.maskedCheck 52 n masks (boxA 52 (band l r)) (boxB 52 (band l r)) = some v)
    (hv : height+slope*r ≤ ratValue 52 v) : LineBound l r := by
  intro b hb
  have hb0 := ((Rat.cast_nonneg (K := ℝ)).2 hl).trans hb.1
  have hb1 : b ≤ 2/25 := hb.2.trans (by simpa only [Rat.cast_div, Rat.cast_ofNat] using (Rat.cast_le (K := ℝ)).2 hr)
  obtain ⟨ha0, hab⟩ := anchor_domain hb1
  have hmem := anchor_mem hb
  have hchi := Completion.obliquity_abs_lt_one_of_total_lt_one hb0 (by linarith : anchor b+b<1)
  rw [Completion.F_eq_fixedSquareIntegral ha0 hb0 hab]
  obtain ⟨masks, hmask⟩ := hc
  have h := CenteredProjective.maskedCheck_sound hmask hn
    (boxA_contains (q := band l r) ⟨hmem.1,hmem.2.1⟩) (boxB_contains (q := band l r) hb) ha0 hchi
  have hq := le_value hv
  push_cast at hq
  have hs : (0 : ℝ) ≤ (slope : ℝ) := by norm_num [slope]
  linarith only [mul_le_mul_of_nonneg_left hb.2 hs, hq, h]

def Encloses (outer inner : Box) : Prop :=
  outer.aLo ≤ inner.aLo ∧ inner.aHi ≤ outer.aHi ∧ outer.bLo ≤ inner.bLo ∧ inner.bHi ≤ outer.bHi

theorem encloses_mem {o q : Box} (h : Encloses o q) {a b : ℝ} (hm : q.Contains a b) :
    o.Contains a b :=
  ⟨((Rat.cast_le (K := ℝ)).2 h.1).trans hm.1,
    hm.2.1.trans ((Rat.cast_le (K := ℝ)).2 h.2.1),
    ((Rat.cast_le (K := ℝ)).2 h.2.2.1).trans hm.2.2.1,
    hm.2.2.2.trans ((Rat.cast_le (K := ℝ)).2 h.2.2.2)⟩

def AxisBounds (q : Box) (dir : Bool) (s : Interval) : Prop :=
  if dir then ∀ y ∈ Icc (q.bLo : ℝ) (q.bHi : ℝ), SecantBounds
    (fun x ↦ Completion.fixedSquareIntegral x y) (q.aLo : ℝ) (q.aHi : ℝ) (value 52 s.lo) (value 52 s.hi)
  else ∀ x ∈ Icc (q.aLo : ℝ) (q.aHi : ℝ), SecantBounds
    (Completion.fixedSquareIntegral x) (q.bLo : ℝ) (q.bHi : ℝ) (value 52 s.lo) (value 52 s.hi)

theorem axis_checked {q outer : Box} {dir : Bool} {s : Interval} {n : ℕ}
    (hbox : q.domainCheck = true) (hs : Encloses outer q) (hn : 0<n)
    (hc : ProjectiveGradientIntegral.check 52 n dir (boxA 52 outer) (boxB 52 outer) = some s) :
    AxisBounds q dir s := by
  cases dir with
  | true =>
    intro y hy
    have inside (z : ℝ) (hz : z ∈ Icc (q.aLo : ℝ) (q.aHi : ℝ)) : q.Contains z y := ⟨hz.1,hz.2,hy⟩
    have outerMem (z : ℝ) (hz : z ∈ Icc (q.aLo : ℝ) (q.aHi : ℝ)) : outer.Contains z y :=
      encloses_mem hs (inside z hz)
    have bounds := ProjectiveGradientIntegral.check_secantBounds (fixed := y)
      (l := (q.aLo : ℝ)) (r := (q.aHi : ℝ)) hc hn
      (fun z hz ↦ boxA_contains (q := outer) ⟨(outerMem z hz).1,(outerMem z hz).2.1⟩)
      (fun z hz ↦ boxB_contains (q := outer) (outerMem z hz).2.2)
      (fun z hz ↦ domain_extended hbox (inside z hz))
    exact bounds
  | false =>
    intro x hx
    have inside (z : ℝ) (hz : z ∈ Icc (q.bLo : ℝ) (q.bHi : ℝ)) : q.Contains x z := ⟨hx.1,hx.2,hz⟩
    have outerMem (z : ℝ) (hz : z ∈ Icc (q.bLo : ℝ) (q.bHi : ℝ)) : outer.Contains x z :=
      encloses_mem hs (inside z hz)
    have bounds := ProjectiveGradientIntegral.check_secantBounds (fixed := x)
      (l := (q.bLo : ℝ)) (r := (q.bHi : ℝ)) hc hn
      (fun z hz ↦ boxA_contains (q := outer) ⟨(outerMem z hz).1,(outerMem z hz).2.1⟩)
      (fun z hz ↦ boxB_contains (q := outer) (outerMem z hz).2.2)
      (fun z hz ↦ domain_extended hbox (inside z hz))
    exact bounds

theorem axis_singleton {q : Box} (h : q.aLo = q.aHi) : AxisBounds q true ⟨0,0⟩ := by
  intro b _ x hx y hy _
  rw [h] at hx hy
  have he : x = y := le_antisymm (hx.2.trans hy.1) (hy.2.trans hx.1)
  simp [he]

def tilt : ℚ := -1/200

def error (q : Box) (sa sb : Interval) (cb : ℚ) : ℚ :=
  q.aHalf * max |ratValue 52 sa.lo - tilt| |ratValue 52 sa.hi - tilt| +
    q.bHalf * max |ratValue 52 sb.lo - cb| |ratValue 52 sb.hi - cb|

theorem centered_line {l r : ℚ} {n : ℕ} {v : ℤ} {sa sb : Interval}
    (hl : 0 ≤ l) (hr : r ≤ 2/25)
    (side : r ≤ pivot ∨ pivot ≤ l) (hbox : (band l r).domainCheck = true) (hn : 0<n)
    (ha : AxisBounds (band l r) true sa) (hb : AxisBounds (band l r) false sb)
    (hc : ∃ masks : Array ℕ, CenteredProjective.maskedCheck 52 n masks (rational 52 (band l r).aMid)
      (rational 52 (band l r).bMid) = some v)
    (hm : height+slope*(band l r).bMid +
      error (band l r) sa sb (if r ≤ pivot then slope+tilt else slope) < ratValue 52 v) :
    LineBound l r := by
  intro b hmem
  let q := band l r
  let cb : ℚ := if r ≤ pivot then slope+tilt else slope
  have hx := anchor_mem hmem
  have hh := (center_mem hbox)
  have hd := domain_extended hbox hh
  have hchi := Completion.obliquity_abs_lt_one_of_total_lt_one (a := (q.aMid : ℝ)) hd.2.1 (by linarith [hd.2.2])
  obtain ⟨masks, hmask⟩ := hc
  have hval := CenteredProjective.maskedCheck_sound hmask hn (rational_contains 52 _) (rational_contains 52 _) hd.1 hchi
  have hha : (0 : ℝ) ≤ (q.aHalf : ℝ) := by
    apply (Rat.cast_nonneg (K := ℝ)).2
    exact div_nonneg (sub_nonneg.mpr (of_decide_eq_true hbox).2.1) (by norm_num)
  have hhb : (0 : ℝ) ≤ (q.bHalf : ℝ) := by
    apply (Rat.cast_nonneg (K := ℝ)).2
    exact div_nonneg (sub_nonneg.mpr (of_decide_eq_true hbox).2.2.2.1) (by norm_num)
  have haa : ∀ y ∈ Icc ((q.bMid : ℝ)-(q.bHalf : ℝ)) ((q.bMid : ℝ)+(q.bHalf : ℝ)),
      SecantBounds (fun x ↦ Completion.fixedSquareIntegral x y)
        ((q.aMid : ℝ)-(q.aHalf : ℝ)) ((q.aMid : ℝ)+(q.aHalf : ℝ)) (value 52 sa.lo) (value 52 sa.hi) := by
    simpa only [Box.aMid_sub_aHalf,Box.aMid_add_aHalf,Box.bMid_sub_bHalf,Box.bMid_add_bHalf] using (show ∀ y ∈ Icc (q.bLo : ℝ) (q.bHi : ℝ), SecantBounds (fun x ↦ Completion.fixedSquareIntegral x y) (q.aLo : ℝ) (q.aHi : ℝ) _ _ from ha)
  have hbb : ∀ x ∈ Icc ((q.aMid : ℝ)-(q.aHalf : ℝ)) ((q.aMid : ℝ)+(q.aHalf : ℝ)),
      SecantBounds (Completion.fixedSquareIntegral x)
        ((q.bMid : ℝ)-(q.bHalf : ℝ)) ((q.bMid : ℝ)+(q.bHalf : ℝ)) (value 52 sb.lo) (value 52 sb.hi) := by
    simpa only [Box.aMid_sub_aHalf,Box.aMid_add_aHalf,Box.bMid_sub_bHalf,Box.bMid_add_bHalf] using (show ∀ x ∈ Icc (q.aLo : ℝ) (q.aHi : ℝ), SecantBounds (Completion.fixedSquareIntegral x) (q.bLo : ℝ) (q.bHi : ℝ) _ _ from hb)
  have hxa : anchor b ∈ Icc ((q.aMid : ℝ)-(q.aHalf : ℝ)) ((q.aMid : ℝ)+(q.aHalf : ℝ)) := by
    simpa only [Box.aMid_sub_aHalf,Box.aMid_add_aHalf] using (show anchor b ∈ Icc (q.aLo : ℝ) (q.aHi : ℝ) from ⟨hx.1,hx.2.1⟩)
  have hxb : b ∈ Icc ((q.bMid : ℝ)-(q.bHalf : ℝ)) ((q.bMid : ℝ)+(q.bHalf : ℝ)) := by
    simpa only [Box.bMid_sub_bHalf,Box.bMid_add_bHalf] using (show b ∈ Icc (q.bLo : ℝ) (q.bHi : ℝ) from hmem)
  have herr := box_affine_residual_bound (ca := (tilt : ℝ)) (cb := (cb : ℝ))
    hha hhb haa hbb hxa hxb
  have hnum := (Rat.cast_lt (K := ℝ)).2 hm
  change ((height+slope*q.bMid+error q sa sb cb : ℚ) : ℝ) < (ratValue 52 v : ℝ) at hnum
  simp only [error,Rat.cast_add,Rat.cast_mul,Rat.cast_max,Rat.cast_abs,Rat.cast_sub,ratValue_cast] at hnum
  have hb0 := ((Rat.cast_nonneg (K := ℝ)).2 hl).trans hmem.1
  have hbi : b ≤ 2/25 := hmem.2.trans (by simpa only [Rat.cast_div, Rat.cast_ofNat] using (Rat.cast_le (K := ℝ)).2 hr)
  have hdom := anchor_domain hbi
  rw [Completion.F_eq_fixedSquareIntegral hdom.1 hb0 hdom.2]
  have halign : (tilt : ℝ) * (anchor b - q.aMid) + (cb : ℝ) * (b-q.bMid) =
      (slope : ℝ) * (b-q.bMid) := by
    by_cases h : r ≤ pivot
    · have hu : b ≤ (pivot : ℝ) := hmem.2.trans ((Rat.cast_le (K := ℝ)).2 h)
      have he : q.aMid = pivot-q.bMid := by
        have hlr : l ≤ r := (Rat.cast_le (K := ℝ)).1 (hmem.1.trans hmem.2)
        dsimp [q, band, Box.aMid, Box.bMid]
        rw [max_eq_right (sub_nonneg.mpr h), max_eq_right (sub_nonneg.mpr (hlr.trans h))]
        ring
      rw [show anchor b = (pivot : ℝ)-b from max_eq_right (sub_nonneg.mpr hu), he]
      simp only [cb,ite_eq_left h,Rat.cast_add,Rat.cast_sub]
      ring
    · have hp := side.resolve_left h
      have hu := ((Rat.cast_le (K := ℝ)).2 hp).trans hmem.1
      have he : q.aMid = 0 := by
        dsimp [q,band,Box.aMid]
        rw [max_eq_left (sub_nonpos.mpr (le_of_not_ge h)), max_eq_left (sub_nonpos.mpr hp)]
        norm_num
      rw [show anchor b = 0 from max_eq_left (sub_nonpos.mpr hu), he]
      simp [cb,h]
  linarith only [(abs_le.mp herr).1,hval,hnum,halign]

end BlaschkeLebesgue.Certificates.DiagonalCompletion
