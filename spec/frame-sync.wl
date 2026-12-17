(* ::Package:: *)

(* ::Title:: *)
(*Frame Sync -- specification*)

(* ::Text:: *)
(*Lab 1. AQA 8300 Foundation: primes, prime factorisation, HCF and LCM.*)
(*Story: two lights on set flash every a and b frames. Both flash on frame 0. When do they flash together again?*)
(*This file is the spec. The Svelte app in src/labs/frame-sync follows it; change this first, then the app.*)


(* ::Section:: *)
(*1. Model*)


flashesA[a_, n_] := Range[0, n, a];
flashesB[b_, n_] := Range[0, n, b];
syncFrames[a_, b_, n_] := Intersection[flashesA[a, n], flashesB[b, n]];   (* = multiples of LCM[a, b] *)

(* Check: the first non-zero sync frame is the LCM *)
And @@ Table[syncFrames[a, b, a b][[2]] == LCM[a, b], {a, 2, 30}, {b, 2, 30}]


(* ::Section:: *)
(*2. Why: prime factors*)


(* ::Text:: *)
(*HCF takes each shared prime at its LOWER power; LCM takes every prime at its HIGHER power.*)
(*The app shows this as a Venn diagram: shared primes in the middle, the rest on each side.*)


factorBag[n_] := Flatten[ConstantArray @@@ FactorInteger[n]];   (* 12 -> {2, 2, 3} *)

venn[a_, b_] := Module[{fa = factorBag[a], fb = factorBag[b], shared},
  shared = Flatten[ConstantArray[#, Min[Count[fa, #], Count[fb, #]]] & /@ Union[fa, fb]];
  <|"onlyA" -> Fold[DeleteCases[#1, #2, 1, 1] &, fa, shared],
    "shared" -> shared,
    "onlyB" -> Fold[DeleteCases[#1, #2, 1, 1] &, fb, shared],
    "HCF" -> Times @@ shared,
    "LCM" -> Times @@ Join[Fold[DeleteCases[#1, #2, 1, 1] &, fa, shared], shared, Fold[DeleteCases[#1, #2, 1, 1] &, fb, shared]]|>];

venn[12, 18]   (* onlyA {2}, shared {2,3}, onlyB {3}, HCF 6, LCM 36 *)
And @@ Flatten@Table[With[{v = venn[a, b]}, v["HCF"] == GCD[a, b] && v["LCM"] == LCM[a, b]], {a, 2, 40}, {b, 2, 40}]


(* ::Section:: *)
(*3. The film strip (2D view) -- endless, worked out on the fly*)


(* ::Text:: *)
(*No upper limit and nothing precomputed: the app only draws the frames around the playhead, and notices events as each frame arrives.*)
(*It keeps: flash counts, the list of sync frames found so far, and the closest near-miss (smallest gap between an A flash and the most recent B flash, or vice versa).*)
(*Claim: the closest near-miss reaches HCF[a, b] before the first sync at LCM[a, b]. So the strip shows the LCM AND the HCF.*)


(* One frame of the live simulation. state = <|"f", "lastA", "lastB", "syncs", "near"|> *)
stepFrame[a_, b_][s_] := Module[{f = s["f"] + 1, fa, fb, t = s},
  fa = Divisible[f, a]; fb = Divisible[f, b]; t["f"] = f;
  Which[
   fa && fb, t["syncs"] = Append[s["syncs"], f]; t["lastA"] = f; t["lastB"] = f,
   fa, t["near"] = Min[s["near"], f - s["lastB"]]; t["lastA"] = f,
   fb, t["near"] = Min[s["near"], f - s["lastA"]]; t["lastB"] = f];
  t];
start = <|"f" -> 0, "lastA" -> 0, "lastB" -> 0, "syncs" -> {}, "near" -> Infinity|>;

Nest[stepFrame[8, 23], start, 200]   (* syncs {184}, near 1 *)

(* Check the claim: by frame LCM, near == HCF *)
And @@ Flatten@Table[If[a == b, True,
    With[{s = Nest[stepFrame[a, b], start, LCM[a, b]]}, s["near"] == GCD[a, b] && First[s["syncs"]] == LCM[a, b]]],
   {a, 2, 40}, {b, 2, 40}]

stripWindow[a_, b_, head_, span_] := Graphics[Table[If[f < 0, {}, {
     EdgeForm[If[Divisible[f, a] && Divisible[f, b], Directive[Orange, Thick], GrayLevel[.5]]],
     FaceForm[If[f == head, GrayLevel[.25], GrayLevel[.12]]], Rectangle[{f, 0}, {f + .9, 1.4}],
     If[Divisible[f, a], {Yellow, Disk[{f + .45, 1.05}, .2]}, {}],
     If[Divisible[f, b], {Cyan, Disk[{f + .45, .35}, .2]}, {}],
     Text[Style[f, 7, Gray], {f + .45, -.3}]}], {f, head - span, head + span}], ImageSize -> 900];

Animate[stripWindow[8, 23, head, 12], {head, 0, 400, 1}, AnimationRate -> 6, AnimationRunning -> False]


(* ::Section:: *)
(*4. The reel (3D view) -- grown frame by frame*)


(* ::Text:: *)
(*Wind the strip onto a reel with "perTurn" frames per turn. With perTurn = a every A flash lines up in one column; B flashes step round.*)
(*Any perTurn that stacks every sync in one column divides... (the app asks him to find the LCM; the "smaller one" question leads to divisors of the LCM).*)
(*App: beads appear one per frame as it plays (no precomputed length); the camera follows the top; changing perTurn re-winds what is there.*)


reel[a_, b_, perTurn_, n_] := Graphics3D[Table[
    With[{t = 2 Pi f/perTurn},
     {If[Divisible[f, a] && Divisible[f, b], Orange,
       If[Divisible[f, a], Yellow, If[Divisible[f, b], Cyan, GrayLevel[.35]]]],
      Sphere[{Cos[t], Sin[t], .45 f/perTurn}, If[Divisible[f, a] || Divisible[f, b], .09, .035]]}],
    {f, 0, n}], Boxed -> False, Background -> Black, ImageSize -> 500];

Animate[reel[8, 23, perTurn, n], {n, 1, 600, 1}, {{perTurn, 8, "frames per turn"}, 2, 200, 1}, AnimationRate -> 24]


(* ::Section:: *)
(*4b. HCF: clip cutter and Euclid's squares*)


(* ::Text:: *)
(*Clip cutter: cut reels of a and b frames into clips of length k. Waste = Mod[a, k] + Mod[b, k]. The longest k with no waste is the HCF.*)


clipWaste[a_, b_, k_] := {Mod[a, k], Mod[b, k]};
Select[Range[Min[12, 18]], clipWaste[12, 18, #] == {0, 0} &]   (* {1, 2, 3, 6}: the common factors; max 6 = HCF *)


(* ::Text:: *)
(*Euclid's squares: from an a-by-b rectangle repeatedly cut q squares of side s = shorter side. The last square that fits exactly has side HCF.*)
(*App animates one cut per tap (or Auto), and groups more than 40 equal squares into one block.*)


euclidCuts[a_, b_] := Module[{w = a, h = b, out = {}, s, q},
  While[w > 0 && h > 0, s = Min[w, h]; q = Quotient[Max[w, h], s]; AppendTo[out, {q, s}];
   If[w >= h, w -= q s, h -= q s]]; out];

euclidCuts[12, 18]    (* {{1, 12}, {2, 6}} -> HCF 6 *)
euclidCuts[8, 23]     (* ... ends with side 1 *)
And @@ Flatten@Table[Last[euclidCuts[a, b]][[2]] == GCD[a, b], {a, 1, 60}, {b, 1, 60}]

euclidPicture[a_, b_] := Module[{x = 0, y = 0, w = a, h = b, rects = {}, s, q, i = 0},
  While[w > 0 && h > 0, s = Min[w, h]; q = Quotient[Max[w, h], s]; i++;
   Do[AppendTo[rects, {If[w > 0 && h - q s == 0 || w - q s == 0, Orange, If[OddQ[i], Yellow, Cyan]],
      If[w >= h, Rectangle[{x + j s, y}, {x + (j + 1) s, y + s}], Rectangle[{x, y + j s}, {x + s, y + (j + 1) s}]]}], {j, 0, q - 1}];
   If[w >= h, x += q s; w -= q s, y += q s; h -= q s]];
  Graphics[{EdgeForm[Black], Opacity[.6], rects}, ImageSize -> 300]];

euclidPicture[12, 18]


(* ::Section:: *)
(*4c. Controls*)


(* ::Text:: *)
(*a and b: typed into number boxes that grow with the number (1 to 999), or nudged with -/+; slider covers 1 to 60.*)
(*Random button: 60% a pair with a shared factor (g x, g y with x, y coprime, g in 2..9), otherwise any pair 3..40 (often coprime, e.g. 8 and 23).*)


randomPair[] := If[RandomReal[] < .6,
   Module[{g = RandomInteger[{2, 9}], x, y}, While[True, {x, y} = RandomInteger[{1, 8}, 2]; If[x != y && CoprimeQ[x, y], Return[{g x, g y}, Module]]]],
   Module[{x, y}, While[True, {x, y} = RandomInteger[{3, 40}, 2]; If[x != y, Return[{x, y}, Module]]]]];

Table[randomPair[], 6]


(* ::Section:: *)
(*5. Challenge mode*)


(* ::Text:: *)
(*Half the questions ask for the LCM (sync frame), half for the HCF (longest clip). Pairs share a factor, differ, and have LCM <= 120.*)
(*After a right answer he can open the strip or the clip cutter to see it. Score = streak of correct predictions. Hints in order:*)
(*(1) list multiples of the bigger number, (2) show both factor bags, (3) show the Venn diagram.*)


challengePair[] := Module[{a, b},
  While[True, {a, b} = RandomInteger[{4, 30}, 2];
   If[a != b && GCD[a, b] > 1 && LCM[a, b] <= 120, Return[Sort[{a, b}]]]]];

Table[With[{p = challengePair[]}, {p, LCM @@ p}], 5]


(* ::Section:: *)
(*6. Exam link*)


(* ::Text:: *)
(*Diagnostic A6, A7. Typical AQA Foundation question: "Buses leave every 12 and 18 minutes. Both leave at 9 am. When do they next leave together?" -> LCM 36 -> 9:36 am.*)
(*The app ends with three exam-style questions like this, reworded in film terms.*)
