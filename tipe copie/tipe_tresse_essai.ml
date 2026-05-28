(*------------------------------preliminaires------------------------------*)
(*codex resume 019e3b9a-310d-7cb1-bfde-493a0927af5c*)
let rec print_list l = match l with
  |[] -> print_newline();
  |((a,b)::q) -> print_int(a); print_string(","); print_int(b);
  print_string("|"); print_list q;;
let inv l =
  let rec inv0 l = match l with
  |[] -> []
  | ((a,b)::suite) -> (a,-b)::(inv0 suite) in
  List.rev (inv0 l);;
let rec max_indice l = match l with
  | [] -> 0
  | (i, _) :: q -> max i (max_indice q);;
let latex_mot l =
  let rec aux l = match l with
    | [] -> ""
    | [(i, s)] ->
        if s = 1 then Printf.sprintf "s_%d" i
        else Printf.sprintf "s_%d^{-1}" i
    | (i, s) :: q ->
        let tete =
          if s = 1 then Printf.sprintf "s_%d" i
          else Printf.sprintf "s_%d^{-1}" i
        in
        tete ^ " " ^ aux q
  in
  aux l;;
let print_latex l =
  print_string (latex_mot l);
  print_newline();;

let rec nettoi_bis l = match l with
    |[(a,b)] -> [(a,b)]
    |[]-> []
    |(a,b) :: (c,d)::q -> if (a=c)&&(b=(-d)) then nettoi_bis q else (a,b):: nettoi_bis ((c,d)::q)

let rec nettoi l = 
    if l = nettoi_bis l then l else nettoi (nettoi_bis l )

let rec commute_bis l = match l with
  | [] -> []
  | [x] -> [x]
  | (a, b) :: (c, d) :: q ->
      if (a = c) && (b = (-d)) then
        commute_bis q
      else if abs (a - c) >= 2 && a > c then
        (c, d) :: commute_bis ((a, b) :: q)
      else
        (a, b) :: commute_bis ((c, d) :: q)

let rec simplifie_crypto l =
  let l1 = commute_bis (nettoi l) in
  if l1 = l then l else simplifie_crypto l1
    

(*------------------------------reduction des poignees------------------------------*)
let poignee l =
  let rec aux rest avant poi i j =
    match rest with
    | [] -> (l, [], [])
    | (a, b) :: q ->
        if a = i then
          if j = 0 || b = j then
            aux q (poi @ avant) [(a, b)] i b
          else
            (List.rev avant, List.rev ((a, b) :: poi), q)
        else (* a > i *)
          if j = 0 then
            aux q ((a, b) :: avant) [] i 0
          else
            aux q avant ((a, b) :: poi) i j
  in
  match l with
  | [] -> ([], [], [])
  | _ ->
      let mintr = List.fold_left (fun acc (a, _) -> min acc a) max_int l in
      aux l [] [] mintr 0

let reduit_poignee l =
  match l with
  | [] -> []
  | (i, j) :: _ ->
      let rec reduc0 l =
        match l with
        | [] -> []
        | (a, b) :: suite when a = i -> reduc0 suite
        | (a, b) :: suite when a = i + 1 ->
            (i + 1, -j) :: (i, b) :: (i + 1, j) :: reduc0 suite
        | (a, b) :: suite -> (a, b) :: reduc0 suite
      in
      reduc0 l;;
let decoupe l =
  match l with
  | [] | [_] -> failwith "decoupe: liste trop courte"
  | (a, b) :: suite ->
      match List.rev suite with
      | [] -> failwith "decoupe: cas impossible"
      | (c, d) :: suite2 -> ((a, b), List.rev suite2, (c, d));;
let rec reduit l =
  let l = nettoi l in
  match l with
  | [] -> []
  | [_] -> l
  | _ ->
      let (av, poig, ap) = poignee l in
      if poig = [] then l else aux (av, poig, ap)

and aux (av, poig, ap) =
  match poig with
  | [] -> []
  | [e] -> [e]
  | _ ->
      let (e1, l, e2) = decoupe poig in
      let (av2, poig2, ap2) = poignee l in
      if poig2 = [] then
        reduit (av @ reduit_poignee poig @ ap)
      else
        reduit (av @ [e1] @ av2 @ reduit poig2 @ ap2 @ [e2] @ ap);;

(*------------------------------cryptage a trois passes------------------------------*)
let signe_aleatoire () =
  if Random.int 100 mod 2 = 0 then 1 else -1

let compose a b = a @ b;;
let conjugue cle message = simplifie_crypto (cle @ message);;
let deconjugue cle message = simplifie_crypto (inv cle @ message);;
let egales a b = simplifie_crypto a = simplifie_crypto b;;

let rand_braid_intervalle longueur imin imax =
  let rec aux n acc =
    if n = 0 then acc
    else
      aux (n - 1) ((imin + Random.int (imax - imin + 1), signe_aleatoire ()) :: acc)
  in
  if imin > imax then failwith "rand_braid_intervalle: intervalle vide" else aux longueur [];;

let trois_passes cle_a cle_b message =
  let p1 = conjugue cle_a message in
  let p2 = conjugue cle_b p1 in
  let p3 = deconjugue cle_a p2 in
  let p4 = deconjugue cle_b p3 in
  (p1, p2, p3, p4);;
(*------------------------------phrases vers tresses------------------------------*)
let lettre_vers_croisement c =
  let code = Char.code (Char.lowercase_ascii c) in
  if code >= Char.code 'a' && code <= Char.code 'z' then
    let rang = code - Char.code 'a' in
    Some ((rang mod 5) + 1, if rang mod 2 = 0 then 1 else -1)
  else
    None;;

let phrase_vers_tresse s =
  let rec aux i acc =
    if i < 0 then acc
    else
      match lettre_vers_croisement s.[i] with
      | None -> aux (i - 1) acc
      | Some x -> aux (i - 1) (x :: acc)
  in
  aux (String.length s - 1) [];;

let banque_mots = [|
  "algorithme"; "tresse"; "cryptage"; "message"; "poignee"; "reduction";
  "braid"; "dehornoy"; "groupe"; "conjugaison"; "canal"; "secret";
  "alice"; "bob"; "protocole"; "complexite"; "temps"; "calcul";
  "lettre"; "phrase"; "simulation"; "mathematique"; "preuve"; "securite"
|];;

let phrase_aleatoire nb_mots =
  let rec aux n acc =
    if n = 0 then acc
    else
      let mot = banque_mots.(Random.int (Array.length banque_mots)) in
      aux (n - 1) (mot :: acc)
  in
  String.concat " " (aux nb_mots []);;

let benchmark_phrases nb_phrases nb_mots =
  let debut = Sys.time () in
  let total_longueur = ref 0 in
  for _ = 1 to nb_phrases do
    let phrase = phrase_aleatoire nb_mots in
    let tresse = phrase_vers_tresse phrase in
    total_longueur := !total_longueur + List.length tresse
  done;
  let duree = Sys.time () -. debut in
  let moyenne =
    if nb_phrases = 0 then 0. else duree /. float_of_int nb_phrases
  in
  let longueur_moyenne =
    if nb_phrases = 0 then 0. else float_of_int !total_longueur /. float_of_int nb_phrases
  in
  (duree, moyenne, longueur_moyenne);;

(*------------------------------tests------------------------------*)
let rand_braid n =
    let rec aux n l =
      if n = 0 then l
      else aux (n - 1) ((Random.int 6,signe_aleatoire ()) :: l)
    in
    aux n []


let message = [(1,1); (2,1); (3,1); (2,-1); (1,-1)];;
let cle_a = rand_braid_intervalle 4 1 2;;
let cle_b = rand_braid_intervalle 4 4 5;;
let (p1, p2, p3, recu) = trois_passes cle_a cle_b message;;
let exemple_phrase = "Le protocole de tresses chiffre un message secret";;
let exemple_tresse = phrase_vers_tresse exemple_phrase;;
let (temps_total, temps_moyen, longueur_moyenne) = benchmark_phrases 10000 12;;

print_endline "message :";;
print_latex message;;
print_endline "cle alice :";;
print_latex cle_a;;
print_endline "cle bob :";;
print_latex cle_b;;
print_endline "passe 1 :";;
print_latex p1;;
print_endline "passe 2 :";;
print_latex p2;;
print_endline "passe 3 :";;
print_latex p3;;
print_endline "message recu :";;
print_latex recu;;
print_endline (if egales message recu then "succes" else "echec");;
print_endline "phrase exemple :";;
print_endline exemple_phrase;;
print_endline "tresse associee :";;
print_latex exemple_tresse;;
Printf.printf "benchmark: %d phrases, temps total = %.6f s, temps moyen = %.9f s, longueur moyenne = %.2f\n"
  10000 temps_total temps_moyen longueur_moyenne;;
