(* ::Package:: *)

(* ::Title:: *)
(*Clapping Music -- specification*)

(* ::Text:: *)
(*Lab 2. Steve Reich, Clapping Music (1972). AQA 8300 Foundation links: HCF/LCM (when does the pattern return), averages and range (claps together).*)
(*The tap-to-sync follower is NOT rebuilt here: it is generated from Lean in fairflow/AI (Music/clapping, branch music) and copied in at build time.*)
(*This spec covers the maths tabs (src/labs/clapping/Clapping.svelte).*)


(* ::Section:: *)
(*1. The bar and the shift*)


bar = Characters["XXX.XX.X.XX."] /. {"X" -> 1, "." -> 0};
section[bar_, shift_, k_] := RotateLeft[bar, k shift];          (* clapper 2 in section k (from 0) *)


(* ::Section:: *)
(*2. When are they back in unison? (live, one section per tap)*)


(* The app steps a section at a time and stops when clapper 2 matches clapper 1 again. *)
returnAfter[bar_, shift_] := Module[{k = 1}, While[RotateLeft[bar, k shift] =!= bar, k++]; k];

returnAfter[bar, 1]    (* 12 *)
Table[{s, returnAfter[bar, s]}, {s, 1, 11}]   (* = 12 / GCD[12, s] for Reich's bar *)

(* For a bar with no rotational symmetry: returnAfter = n / GCD[n, shift] = LCM[n, shift] / shift *)
And @@ Table[returnAfter[bar, s] == 12/GCD[12, s] == LCM[12, s]/s, {s, 1, 11}]

(* A bar WITH symmetry returns early even with shift 1 -- why Reich avoided it *)
returnAfter[{1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0}, 1]   (* 2 *)
returnAfter[{1, 1, 0, 1, 1, 0, 1, 1, 0, 1, 1, 0}, 1]   (* 3 *)


(* ::Section:: *)
(*3. Claps together in each section*)


together[bar_, shift_, k_] := Total[bar section[bar, shift, k]];
counts = Table[together[bar, 1, k], {k, 0, returnAfter[bar, 1] - 1}]
{Mean[counts], Median[counts], Commonest[counts], Max[counts] - Min[counts]}

(* With shift 1 over a full cycle, mean = c^2 / n (each clap of player 1 meets each clap of player 2 once) *)
Mean[counts] == Total[bar]^2/Length[bar]

BarChart[counts, ChartLabels -> Range[Length[counts]], ChartStyle -> Orange]


(* ::Section:: *)
(*4. Controls*)


(* ::Text:: *)
(*Tap a beat to toggle it; beats 2 to 24; shift 1 to n-1; "Reich's bar" resets. Next section / Auto / Back to unison.*)
(*Tabs: Listen (the follower, embedded), Shift (return questions), Stats (bar chart, mean, median, mode, range so far).*)
