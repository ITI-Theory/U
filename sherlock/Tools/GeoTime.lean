/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import GeoTimeQueries

/-!
# The geological time scale for the app (ISS-155)

`lake exe geotime [OUT_DIR]` (default `../bld/sherlock`): `geotime.json`, the chart the TIME axis uses
(`GeoTime.chart`: the ICS chart with its named corrections, checked in `GeoTimeQueries`), each unit with its rank,
parent, beginning and end in millions of years ago, and colour; the corrections listed beside it.
-/

open GeoTimeData GeoTime

namespace GeoTimeTool

def jstr (s : String) : String := "\"" ++ (s.replace "\\" "\\\\" |>.replace "\"" "\\\"") ++ "\""

/-- Hundreds of years → millions of years, as a decimal (`117` → `0.0117`). -/
def ma (n : Nat) : String :=
  let frac := toString (n % 10000)
  let frac := "".pushn '0' (4 - frac.length) ++ frac
  let frac := (frac.toList.reverse.dropWhile (· == '0')).reverse
  s!"{n / 10000}" ++ (if frac.isEmpty then "" else "." ++ String.ofList frac)

def rankName : Rank → String
  | .superEon => "super-eon" | .eon => "eon" | .era => "era" | .period => "period" | .subPeriod => "sub-period"
  | .epoch => "epoch" | .subEpoch => "sub-epoch" | .age => "age"

def main (args : List String) : IO UInt32 := do
  let out : System.FilePath := args.headD "../bld/sherlock"
  let row (u : GUnit) : String :=
    "{" ++ s!"\"id\": {jstr u.id}, \"name\": {jstr u.name}, \"rank\": {jstr (rankName u.rank)}, \"parent\": {jstr u.parent}, " ++
    s!"\"begin\": {ma u.begin}, \"end\": {ma u.stop}, \"approx\": {u.approx}, \"color\": {jstr u.color}" ++ "}"
  let fix (c : String × Option Nat × Option Nat) : String :=
    "{" ++ s!"\"id\": {jstr c.1}" ++ (c.2.1.map (fun b => s!", \"begin\": {ma b}")).getD "" ++ (c.2.2.map (fun e => s!", \"end\": {ma e}")).getD "" ++ "}"
  let json := "{\n\"source\": \"International Chronostratigraphic Chart, International Commission on Stratigraphy (CC BY 4.0, github.com/i-c-stratigraphy/chart); checked and corrected in sherlock/GeoTimeQueries.lean\",\n" ++
    s!"\"corrections\": [{", ".intercalate (corrections.map fix)}],\n" ++
    s!"\"units\": [\n{",\n".intercalate (chart.map row)}\n]\n" ++ "}\n"
  IO.FS.writeFile (out / "geotime.json") json
  IO.println s!"wrote {out / "geotime.json"}: {chart.length} units, {corrections.length} corrections"
  return 0

end GeoTimeTool

def main (args : List String) : IO UInt32 := GeoTimeTool.main args
