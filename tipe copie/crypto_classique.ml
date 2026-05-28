(* Cryptographie a trois passes classique sur les memes mots que tipe_tresse.ml.

   Modele choisi : chiffrement additif modulo 256 caractere par caractere.
   - Alice ajoute sa cle.
   - Bob ajoute sa cle.
   - Alice retire sa cle.
   - Bob retire sa cle.

   Les deux operations commutent, donc le protocole a trois passes fonctionne.
*)

let mots =
  [|
    "alice"; "bob"; "tresse"; "message"; "secret"; "groupe";
    "garside"; "delta"; "forme"; "normale"; "crypto"; "preuve"
  |]

(* Entree : un nombre de mots.
   Sortie : une phrase aleatoire construite dans le meme dictionnaire. *)
let phrase_aleatoire nb_mots =
  let rec aux k acc =
    if k = nb_mots then String.concat " " (List.rev acc)
    else aux (k + 1) (mots.(Random.int (Array.length mots)) :: acc)
  in
  aux 0 []

(* Entree : un entier.
   Sortie : sa valeur ramenee entre 0 et 255. *)
let modulo_256 x =
  let r = x mod 256 in
  if r < 0 then r + 256 else r

(* Entree : une cle entiere et une chaine.
   Sortie : la chaine obtenue en ajoutant la cle a chaque caractere. *)
let transforme cle texte =
  String.init (String.length texte) (fun i ->
    let code = Char.code texte.[i] in
    Char.chr (modulo_256 (code + cle))
  )

let chiffre cle texte =
  transforme cle texte

let dechiffre cle texte =
  transforme (-cle) texte

(* Entree : deux cles et un message.
   Sortie : les trois passes transmises, puis le message final. *)
let trois_passes cle_a cle_b message =
  let p1 = chiffre cle_a message in
  let p2 = chiffre cle_b p1 in
  let p3 = dechiffre cle_a p2 in
  let p4 = dechiffre cle_b p3 in
  (p1, p2, p3, p4)

(* Entree : nombre de phrases et nombre de mots par phrase.
   Sortie : (temps total, temps moyen, longueur moyenne). *)
let benchmark nb_phrases nb_mots =
  let debut = Sys.time () in
  let total_longueur = ref 0 in
  for _ = 1 to nb_phrases do
    let phrase = phrase_aleatoire nb_mots in
    let (_, _, _, final) = trois_passes 37 91 phrase in
    if final <> phrase then failwith "erreur de dechiffrement";
    total_longueur := !total_longueur + String.length phrase
  done;
  let temps = Sys.time () -. debut in
  let moyenne = temps /. float_of_int nb_phrases in
  let longueur = float_of_int !total_longueur /. float_of_int nb_phrases in
  (temps, moyenne, longueur)

let () =
  let message = "alice message secret" in
  let (p1, p2, p3, final) = trois_passes 37 91 message in

  print_endline "Cryptographie classique a trois passes";
  Printf.printf "message : %s\n" message;
  Printf.printf "longueur passe 1 : %d caracteres\n" (String.length p1);
  Printf.printf "longueur passe 2 : %d caracteres\n" (String.length p2);
  Printf.printf "longueur passe 3 : %d caracteres\n" (String.length p3);
  Printf.printf "final : %s\n" final;
  print_endline (if final = message then "succes" else "echec");

  let (temps, moyenne, longueur) = benchmark 1000 4 in
  Printf.printf "\nBenchmark classique :\n";
  Printf.printf "phrases = 1000, mots par phrase = 4\n";
  Printf.printf "temps total = %.6f s\n" temps;
  Printf.printf "temps moyen = %.9f s\n" moyenne;
  Printf.printf "longueur moyenne = %.2f caracteres\n" longueur
