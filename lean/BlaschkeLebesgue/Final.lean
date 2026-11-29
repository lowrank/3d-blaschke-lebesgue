module

public import BlaschkeLebesgue.Certificates.Generated.ShortHullSuite
public import BlaschkeLebesgue.Certificates.Generated.DiagonalCertificate

/-! # The three-dimensional constant-width volume bound

The small-radius radial estimate and the large-radius clipped-hull estimate meet
at the same cutoff. The completion integral is controlled along a line and
extended to the parameter triangle using one-sided secant estimates.
-/

public noncomputable section

namespace BlaschkeLebesgue

/-- The full geometric target, discharged by the finite kernel certificates. -/
theorem constantWidthVolumeBound : ConstantWidthVolumeBound :=
  Certificates.CompletionBudget.volume_bound_of_hull_budget
    (Certificates.ShortHull.hull_budget Certificates.ShortHull.allEdges
      Certificates.ShortHull.allBaselines Certificates.ShortHull.allRadii)
    (fun _ _ ha hb hab ↦ Certificates.DiagonalCover.pairLower Certificates.DiagonalCover.quadratures ha hb hab)

/-- Every convex body of constant width `w>0` in Euclidean three-space has
Lebesgue volume strictly greater than `0.4144*w^3`. -/
theorem constantWidth_volume_gt (K : ConvexBody Space)
    (hinterior : (interior (K : Set Space)).Nonempty) (w : ℝ) (hw : 0 < w)
    (hwidth : HasConstantWidth K w) : (259 / 625 : ℝ) * w ^ 3 < bodyVolume K :=
  constantWidthVolumeBound K hinterior w hw hwidth

end BlaschkeLebesgue
