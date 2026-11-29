module

meta import BlaschkeLebesgue.Certificates.PairChordComputation
public import BlaschkeLebesgue.Certificates.PairChordComputation
public import Lean.Data.Json

/-! Propose masks and corner integers for the four-corner certificate generator. -/

@[expose] public section

open Lean BlaschkeLebesgue.Certificates FixedPoint ProjectiveExpressions PairChord

namespace PairChordProposer

def intv (v : Interval) : Json := toJson #[v.lo,v.hi]
def jetv (j : Jet) : Json := Json.arr #[intv j.v,intv j.d,intv j.dd]
def pars {α} (f : α → Json) (x : Params α) : Json := Json.arr #[f x.ra, f x.w, f x.c, f x.T]
def cv {α} (f : α → Json) (x : Corners α) : Json := Json.arr #[f x.ll,f x.lh,f x.hl,f x.hh]

def propose (line : String) : IO Unit := do
  let xs : List ℕ := (line.splitOn " ").map fun s ↦ s.toNat!
  let [id,k0,d0,k1,d1,l0,e0,l1,e1,n] := xs | throw (IO.userError line)
  let a₀ := Interval.rational 52 k0 d0
  let a₁ := Interval.rational 52 k1 d1
  let t₀ := Interval.rational 52 l0 e0
  let t₁ := Interval.rational 52 l1 e1
  let some prep := prepare 52 a₀ a₁ t₀ t₁ | throw (IO.userError s!"bad parameters {id}")
  let par := Json.arr #[pars jetv prep.alongTotal, pars jetv prep.alongFraction,
    cv (pars intv) prep.corners, intv prep.totalFactor, intv prep.fractionFactor]
  let mut rows := #[]
  let mut masks : Array ℕ := #[]
  for i in [:n] do
    let mut vals := #[]
    let mut mask : ℕ := 0
    for j in [:n] do
      let value := lower 52 prep (ProjectivePointIntegral.span 52 n i) (ProjectivePointIntegral.span 52 n j)
        (ProjectivePointIntegral.midpoint 52 n i) (ProjectivePointIntegral.midpoint 52 n j)
        (ProjectivePointIntegral.halfWidth 52 n) (ProjectivePointIntegral.area 52 n)
      match value with
      | some v =>
        if v.ll+v.lh+v.hl+v.hh ≥ 0 then
          mask := mask + 2^j
          vals := vals.push (cv toJson v)
        else vals := vals.push (cv toJson zeros)
      | none => vals := vals.push (cv toJson zeros)
    rows := rows.push (Json.arr vals)
    masks := masks.push mask
  IO.println (Json.mkObj [("id",toJson id),("setup",par),("masks",toJson masks),("cells",Json.arr rows)]).compress

end PairChordProposer

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line := (← input.getLine).trimAscii.toString
    if line.isEmpty then break
    PairChordProposer.propose line
