module

public import BlaschkeLebesgue.Certificates.CenteredComputation

/-! Assemble checked quadrature rows without reducing their cells a second time. -/

public section

namespace BlaschkeLebesgue.Certificates.DiagonalNumerics

open FixedPoint

theorem addPointRow {f : ℕ → Option ℤ} {n : ℕ} {s v : ℤ}
    (prefixSum : ProjectivePointIntegral.sumRange n f = some s) (row : f n = some v) :
    ProjectivePointIntegral.sumRange (n+1) f = some (s+v) := by
  simp [ProjectivePointIntegral.sumRange, prefixSum, row]

theorem addGradientRow {f : ℕ → Option Interval} {n : ℕ} {s v : Interval}
    (prefixSum : ProjectiveGradientIntegral.sumRange n f = some s) (row : f n = some v) :
    ProjectiveGradientIntegral.sumRange (n+1) f = some (s.add v) := by
  simp [ProjectiveGradientIntegral.sumRange, prefixSum, row]

end BlaschkeLebesgue.Certificates.DiagonalNumerics
