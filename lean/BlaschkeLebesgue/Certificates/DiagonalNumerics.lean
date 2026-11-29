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


theorem appendPointBlock {f : ℕ → Option ℤ} {n k : ℕ} {s v : ℤ}
    (left : ProjectivePointIntegral.sumRange n f = some s)
    (right : ProjectivePointIntegral.sumRange k (fun j ↦ f (n+j)) = some v) :
    ProjectivePointIntegral.sumRange (n+k) f = some (s+v) := by
  induction k generalizing v with
  | zero =>
    simp only [ProjectivePointIntegral.sumRange, Option.some.injEq] at right
    subst v
    simpa using left
  | succ k ih =>
    simp only [ProjectivePointIntegral.sumRange, Option.bind_eq_some_iff, Option.map_eq_some_iff] at right
    obtain ⟨u, hu, w, hw, rfl⟩ := right
    simpa only [Nat.add_succ, Int.add_assoc] using addPointRow (ih hu) hw

theorem appendGradientBlock {f : ℕ → Option Interval} {n k : ℕ} {s v : Interval}
    (left : ProjectiveGradientIntegral.sumRange n f = some s)
    (right : ProjectiveGradientIntegral.sumRange k (fun j ↦ f (n+j)) = some v) :
    ProjectiveGradientIntegral.sumRange (n+k) f = some (s.add v) := by
  induction k generalizing v with
  | zero =>
    simp only [ProjectiveGradientIntegral.sumRange, Option.some.injEq] at right
    subst v
    cases s
    simpa [Interval.add] using left
  | succ k ih =>
    simp only [ProjectiveGradientIntegral.sumRange, Option.bind_eq_some_iff, Option.map_eq_some_iff] at right
    obtain ⟨u, hu, w, hw, rfl⟩ := right
    simpa only [Nat.add_succ, Interval.add, Int.add_assoc] using addGradientRow (ih hu) hw

end BlaschkeLebesgue.Certificates.DiagonalNumerics
