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
(*3. The film strip (2D view)*)


(* ::Text:: *)
(*One cell per frame. Light A = top dot, light B = bottom dot. Sync frames are outlined.*)
(*App: the strip scrolls at 24 fps when playing; a slider sets a and b (2 to 30).*)


strip[a_, b_, n_] := Graphics[Table[{
    If[Mod[f, a] == 0 && Mod[f, b] == 0, {Thick, Orange}, GrayLevel[.6]],
    EdgeForm[Directive[If[Mod[f, a] == 0 && Mod[f, b] == 0, Orange, GrayLevel[.6]], Thickness[.004]]],
    FaceForm[GrayLevel[.12]], Rectangle[{f, 0}, {f + .9, 1.4}],
    If[Mod[f, a] == 0, {Yellow, Disk[{f + .45, 1.05}, .2]}, {}],
    If[Mod[f, b] == 0, {Cyan, Disk[{f + .45, .35}, .2]}, {}],
    Black, Text[Style[f, 7, White], {f + .45, -.3}]}, {f, 0, n}], ImageSize -> 900];

Manipulate[strip[a, b, Min[3 LCM[a, b], 120]], {{a, 12}, 2, 30, 1}, {{b, 18}, 2, 30, 1}]


(* ::Section:: *)
(*4. The reel (3D view)*)


(* ::Text:: *)
(*Wind the strip onto a reel with a frames per turn, so every light-A flash lines up in one vertical column.*)
(*Light-B flashes step round the reel. Where a B flash lands in the A column, both lights flash: that's a sync frame.*)
(*Changing "frames per turn" to b, or to LCM[a,b], is the "aha": with LCM per turn, every sync stacks in one column.*)


reel[a_, b_, perTurn_, n_] := Graphics3D[Table[
    With[{t = 2 Pi f/perTurn},
     {If[Mod[f, a] == 0 && Mod[f, b] == 0, Orange,
       If[Mod[f, a] == 0, Yellow, If[Mod[f, b] == 0, Cyan, GrayLevel[.35]]]],
      Sphere[{Cos[t], Sin[t], .9 f/perTurn}, If[Mod[f, a] == 0 || Mod[f, b] == 0, .09, .04]]}],
    {f, 0, n}], Boxed -> False, Background -> Black, ImageSize -> 500];

Manipulate[reel[a, b, perTurn, Min[4 LCM[a, b], 400]],
 {{a, 12}, 2, 30, 1}, {{b, 18}, 2, 30, 1}, {{perTurn, 12, "frames per turn"}, 2, 60, 1}]


(* ::Section:: *)
(*5. Challenge mode*)


(* ::Text:: *)
(*Pick a pair with an interesting LCM (not just a*b, not equal, LCM <= 120). He predicts the sync frame;*)
(*the strip then plays to check. Score = streak of correct predictions. Hints in order:*)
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
