(* Simulation de cryptographie a trois passes dans B5.

   Une tresse est une liste de couples (i,s) :
   - i est l'indice du generateur sigma_i, avec 1 <= i <= 4 dans B5 ;
   - s vaut 1 pour sigma_i et -1 pour sigma_i^{-1}.

   Alice utilise le sous-groupe engendre par sigma_1 et sigma_2.
   Bob utilise le sous-groupe engendre par sigma_4.
   Ces generateurs commutent avec ceux d'Alice, car |i-j| >= 2.
*)

type croisement = int * int
type tresse = croisement list

let n = 5

(* Entree : deux positions i et i+1, puis une permutation.
   Sortie : la permutation apres echange adjacent. *)
let echange_adjacent i p =
  let rec aux k p =
    match p with
      |[] -> []
      |a :: b :: q when k = i -> b :: a :: q
      |x :: q -> x :: aux (k + 1) q
  in
  aux 1 p

(* Entree : un mot positif, liste d'indices.
   Sortie :  où finissent les brins après avoir appliqué une tresse *)
let permutation mot =
  let rec aux p mot =
    match mot with
    | [] -> p
    | i :: q -> aux (echange_adjacent i p) q
  in
  aux [1; 2; 3; 4; 5] mot

let delta = [1; 2; 3; 4; 1; 2; 3; 1; 2; 1]
let permutation_delta = permutation delta

let rec elem_lst l i =
    match l with
      |[] -> failwith "indcice trop grand"
      |e::q when i =0-> e
      |e::q -> elem_lst q (i-1) 

let rec position x p =
    match p with
    | [] -> failwith "element absent"
    | y :: _ when x = y -> 1
    | _ :: q -> 1 + position x q      
(* Entree : une permutation de depart et une permutation cible.
Sortie : un mot positif qui transforme depart en cible. *)
let mot_vers_permutation depart cible =
  let rec place k courant mot =
    if k > n then List.rev mot
    else
      let voulu = elem_lst cible (k - 1) in
      let pos = position voulu courant in
      let rec remonte pos courant mot =
        if pos = k then (courant, mot)
        else remonte (pos - 1) (echange_adjacent (pos - 1) courant) ((pos - 1) :: mot)
      in
      let (courant2, mot2) = remonte pos courant mot in
      place (k + 1) courant2 mot2
  in
  place 1 depart []

(* Entree : indice i.
   Sortie : complement positif c tel que sigma_i^-1 = Delta^-1 c. *)
let complement_delta i =
  mot_vers_permutation (permutation [i]) permutation_delta

(* Entree : mot positif.
   Sortie : son image par conjugaison avec Delta.
   Dans B5, sigma_i devient sigma_(5-i). *)
let tau_delta mot =
  List.map (fun i -> n - i) mot

(* Entree : tresse quelconque.
   Sortie : (p,u) avec tresse = Delta^p * u et u positif. *)
let delta_positif t =
  let rec aux p u t =
    match t with
    | [] -> (p, u)
    | (i, 1) :: q -> aux p (u @ [i]) q
    | (i, -1) :: q -> aux (p - 1) (tau_delta u @ complement_delta i) q
    | _ -> failwith "signe invalide"
  in
  aux 0 [] t

let rec prefixe p u =
  match p, u with
  | [], _ -> true
  | _ :: _, [] -> false
  | a :: p, b :: u -> a = b && prefixe p u

let rec enleve_prefixe p u =
  match p, u with
  | [], _ -> u
  | _ :: p, _ :: u -> enleve_prefixe p u
  | _ -> failwith "prefixe absent"

(* Entree : une liste.
   Sortie : toutes ses permutations. *)
let rec permutations l =
  let rec insere x l =
    match l with
    | [] -> [[x]]
    | y :: q -> (x :: l) :: List.map (fun r -> y :: r) (insere x q)
  in
  match l with
  | [] -> [[]]
  | x :: q -> List.concat (List.map (insere x) (permutations q))

(* Les simples de B5 sont les 5! permutations, representees ici par
   un mot positif canonique. *)
let simples =
  let mots = List.map (mot_vers_permutation [1; 2; 3; 4; 5]) (permutations [1; 2; 3; 4; 5]) in
  let mots_non_vides = List.filter (fun m -> m <> []) mots in
  List.sort (fun a b -> compare (List.length b) (List.length a)) mots_non_vides

(* Entree : tresse quelconque.
   Sortie : forme normale de travail (p, facteurs simples).
   Les facteurs sont des mots positifs simples. *)
let forme_normale t =
  let rec extrait_facteurs p facteurs u =
    match u with
    | [] -> (p, List.rev facteurs)
    | _ ->
        let rec cherche candidats =
          match candidats with
          | [] -> failwith "aucun facteur simple trouve"
          | s :: q ->
              if prefixe s u then extrait_facteurs p (s :: facteurs) (enleve_prefixe s u)
              else cherche q
        in
        if prefixe delta u then
          extrait_facteurs (p + 1) facteurs (enleve_prefixe delta u)
        else
          cherche simples
  in
  let (p, u) = delta_positif t in
  extrait_facteurs p [] u

(* Entree : une tresse.
   Sortie : la tresse inverse. *)
let inverse t =
  List.rev (List.map (fun (i, s) -> (i, -s)) t)

(* Entree : une tresse.
   Sortie : une simplification par annulations immediates :
   sigma_i sigma_i^{-1} -> 1 et sigma_i^{-1} sigma_i -> 1. *)
let rec nettoie t =
  match t with
  | (i, s) :: (j, r) :: q when i = j && s = -r -> nettoie q
  | x :: q -> x :: nettoie q
  | [] -> []

(* Entree : une tresse.
   Sortie : une tresse ou les generateurs qui commutent ont ete remis
   dans un ordre plus canonique. On utilise sigma_i sigma_j = sigma_j sigma_i
   lorsque |i-j| >= 2. *)
let rec commute t =
  match t with
  | (i, s) :: (j, r) :: q when abs (i - j) >= 2 && i > j ->
      (j, r) :: commute ((i, s) :: q)
  | x :: q -> x :: commute q
  | [] -> []

(* Entree : une tresse.
   Sortie : la tresse simplifiee jusqu'a stabilisation. *)
let rec simplifie t =
  let t2 = commute (nettoie t) in
  if t = t2 then t else simplifie t2

(* Entree : une cle et un message.
   Sortie : le message chiffre par multiplication a gauche : cle * message. *)
let chiffre cle message =
  simplifie (cle @ message)

(* Entree : une cle et un message chiffre.
   Sortie : le message dechiffre : cle^{-1} * message. *)
let dechiffre cle message =
  simplifie (inverse cle @ message)

(* Entree : deux cles qui commutent et un message.
   Sortie : les trois passes transmises, puis le message final. *)
let trois_passes cle_a cle_b message =
  let p1 = chiffre cle_a message in
  let p2 = chiffre cle_b p1 in
  let p3 = dechiffre cle_a p2 in
  let p4 = dechiffre cle_b p3 in
  (p1, p2, p3, p4)

(* Entree : deux tresses.
   Sortie : true si elles sont egales apres simplification. *)
let egales t1 t2 =
  simplifie t1 = simplifie t2

let rec repete_s4 k =
  if k <= 0 then [] else (4, 1) :: repete_s4 (k - 1)

(* Entree : un caractere.
   Sortie : un bloc deterministe par division euclidienne du rang par 4.
   Convention : a a le rang 1, donc rang 21 donne s4s4s4s4s4s1. *)
let lettre_vers_tresse c =
  let code = Char.code (Char.lowercase_ascii c) in
  if code < Char.code 'a' || code > Char.code 'z' then []
  else
    let rang = code - Char.code 'a' + 1 in
    let q = (rang - 1) / 4 in
    let r = (rang - 1) mod 4 in
    repete_s4 q @ [(r + 1, 1)]

(* Entree : une phrase.
   Sortie : une tresse deterministe representant cette phrase. *)
let phrase_vers_tresse phrase =
  let rec aux k acc =
    if k = String.length phrase then acc
    else aux (k + 1) (acc @ lettre_vers_tresse phrase.[k])
  in
  aux 0 []

let mots =
  [|
    "alice"; "bob"; "tresse"; "message"; "secret"; "groupe";
    "garside"; "delta"; "forme"; "normale"; "crypto"; "preuve"
  |]

(* Entree : un nombre de mots.
   Sortie : une phrase aleatoire construite dans un petit dictionnaire. *)
let phrase_aleatoire nb_mots =
  let rec aux k acc =
    if k = nb_mots then String.concat " " (List.rev acc)
    else aux (k + 1) (mots.(Random.int (Array.length mots)) :: acc)
  in
  aux 0 []

(* Entree : nombre de phrases et nombre de mots par phrase.
   Sortie : (temps total, temps moyen, longueur moyenne des tresses). *)
let benchmark nb_phrases nb_mots =
  let debut = Sys.time () in
  let total_longueur = ref 0 in
  for _ = 1 to nb_phrases do
    let phrase = phrase_aleatoire nb_mots in
    let t = phrase_vers_tresse phrase in
    ignore (forme_normale t);
    total_longueur := !total_longueur + List.length t
  done;
  let temps = Sys.time () -. debut in
  let moyenne = temps /. float_of_int nb_phrases in
  let longueur = float_of_int !total_longueur /. float_of_int nb_phrases in
  (temps, moyenne, longueur)

(* Entree : mot positif.
   Sortie : affichage sous forme s1 s2 ... *)
let print_mot mot =
  match mot with
  | [] -> print_string "1"
  | _ -> List.iter (Printf.printf "s%d ") mot

(* Entree : forme normale (p, facteurs).
   Sortie : affichage lisible. *)
let print_forme_normale (p, facteurs) =
  Printf.printf "Delta^%d" p;
  List.iter (fun f ->
    print_string " . (";
    print_mot f;
    print_string ")"
  ) facteurs;
  print_newline ()

(* Entree : une tresse.
   Sortie : affichage texte du mot de tresse. *)
let print_tresse t =
  let affiche (i, s) =
    if s = 1 then Printf.printf "s%d " i
    else Printf.printf "s%d^-1 " i
  in
  match t with
  | [] -> print_endline "1"
  | _ -> List.iter affiche t; print_newline ()

(* Entree : une etiquette et une tresse.
   Sortie : affichage de l'etiquette puis de la tresse. *)
let affiche nom t =
  print_string nom;
  print_string " : ";
  print_tresse t

let () =
  let message = [(2, 1); (3, 1); (2, -1)] in
  let cle_alice = [(1, 1); (2, -1); (1, 1)] in
  let cle_bob = [(4, 1); (4, 1); (4, -1)] in

  let (p1, p2, p3, final) = trois_passes cle_alice cle_bob message in

  print_endline "Cryptographie a trois passes dans B5";
  affiche "message" message;
  affiche "cle Alice" cle_alice;
  affiche "cle Bob" cle_bob;
  affiche "passe 1 : Alice chiffre" p1;
  affiche "passe 2 : Bob chiffre" p2;
  affiche "passe 3 : Alice retire sa cle" p3;
  affiche "final : Bob retire sa cle" final;
  print_endline (if egales message final then "succes" else "echec");

  print_endline "\nForme normale de Garside lisible :";
  print_string "message : ";
  print_forme_normale (forme_normale message);
  print_string "final : ";
  print_forme_normale (forme_normale final);

  let exemple_phrase = "alice message secret" in
  let exemple_tresse = phrase_vers_tresse exemple_phrase in
  print_endline "\nPhrase transformee aleatoirement en tresse :";
  print_endline exemple_phrase;
  affiche "tresse" exemple_tresse;

  let (temps, moyenne, longueur) = benchmark 1000 4 in
  Printf.printf "\nBenchmark forme normale :\n";
  Printf.printf "phrases = 1000, mots par phrase = 4\n";
  Printf.printf "temps total = %.6f s\n" temps;
  Printf.printf "temps moyen = %.9f s\n" moyenne;
  Printf.printf "longueur moyenne = %.2f croisements\n" longueur
