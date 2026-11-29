module

public import Mathlib.Analysis.Convex.Body
public import Mathlib.Analysis.InnerProductSpace.PiL2
public import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
public import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

/-! # A lower volume bound for bodies of constant width

The three-dimensional Blaschke–Lebesgue problem asks how small the volume of a convex body
of unit width can be. Theorem 1.1 of the accompanying manuscript gives the strict lower bound
259/625. Dilation gives the cubic dependence on the width in the statement below.
-/

public noncomputable section

open scoped InnerProductSpace

namespace BlaschkeLebesgue

/-- Euclidean three-space with its usual inner product. -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The supremum of the inner product of `n` with the points of the body. -/
@[expose] def support (K : ConvexBody E) (n : E) : ℝ :=
  sSup ((fun x ↦ ⟪n, x⟫_ℝ) '' (K : Set E))

/-- The two supporting planes perpendicular to each unit direction are distance `w` apart. -/
@[expose] def HasConstantWidth (K : ConvexBody E) (w : ℝ) : Prop :=
  ∀ n : E, ‖n‖ = 1 → support K n + support K (-n) = w

/-- The three-dimensional Lebesgue measure of the compact body, as a real number. -/
@[expose] def bodyVolume (K : ConvexBody Space) : ℝ :=
  (MeasureTheory.volume (K : Set Space)).toReal

/-- A convex body in Euclidean three-space with nonempty interior and constant width
`w > 0` has volume strictly greater than `(259/625) * w^3`. -/
theorem constantWidth_volume_gt (K : ConvexBody Space)
    (hinterior : (interior (K : Set Space)).Nonempty) (w : ℝ) (hw : 0 < w)
    (hwidth : HasConstantWidth K w) : (259 / 625 : ℝ) * w ^ 3 < bodyVolume K := by
  sorry

end BlaschkeLebesgue
