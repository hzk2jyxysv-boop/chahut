const M=`Où avez-vous échangé votre premier baiser ?
Qui a fait le premier pas ?
Qu’est-ce que {H} portait à votre premier rendez-vous ?
Quelle a été ta première impression {deH} ?
Quel est le premier film ou la première série que vous avez regardés ensemble ?
Quel cadeau {deH} t’a le plus touché ?
Quel cadeau {deH} as-tu fait semblant d’adorer ?
Quelle chanson te fait penser à {H} ?
Quel est le plat que {H} réussit le mieux ?
Quel est le plat que {H} devrait arrêter de cuisiner ?
Quelle est la première chose que {H} fait en se levant ?
Combien de temps faut-il à {H} pour se préparer, montre en main ?
Quelle phrase {H} répète tout le temps ?
Qui de vous deux ronfle ?
Qui prend le plus de place dans le lit ?
Qui a le dernier mot dans une dispute ?
Quel est le sujet de dispute le plus ridicule que vous ayez eu ?
Quelle manie {deH} te fait lever les yeux au ciel ?
Quelle manie {deH} te ferait craquer à tous les coups ?
Quel objet {deH} jetterais-tu sans prévenir ?
Quelle tâche ménagère {H} évite avec talent ?
Quel est le péché mignon {deH} ?
Quelle célébrité pourrait te voler {H} ?
Quel est le pire look {deH} que tu aies connu ?
Quelle est la plus grande peur {deH} ?
Dans quelle situation {H} perd toute patience ?
Que commande {H} au restaurant sans regarder la carte ?
Quelle appli {H} ouvre en premier le matin ?
Quel talent inutile {H} maîtrise à la perfection ?
Quel super-pouvoir irait le mieux à {H} ?
Quel animal ressemble le plus à {H} ?
Si {H} était un plat, ce serait lequel ?
Quel est ton meilleur souvenir de vacances avec {H} ?
Quel voyage {H} rêve de faire ?
Quelle a été votre plus grosse galère de voyage ?
Quel est le surnom {deH} que personne ne doit connaître ?
Qu’est-ce que {H} dit de toi quand tu n’es pas là ?
Quel est le détail physique que tu préfères chez {H} ?
Dans quelle pièce de la maison {H} passe le plus de temps ?
Qui dépense le plus ?
Quel achat {deH} n’a servi qu’une fois ?
Qui a dit « je t’aime » en premier ?
À quel moment as-tu su que c’était la bonne personne ?
Qui pleurera en premier le jour du mariage ?
Quelle chanson fera courir {H} sur la piste de danse ?
Combien d’enfants imaginez-vous ?
Où vous voyez-vous dans vingt ans ?
Quel conseil donnerais-tu à quelqu’un qui part une semaine avec {H} ?`;
const A=`Comment as-tu rencontré {H} ?
Quelle a été ta première impression {deH} ?
Quelle phrase {H} répète tout le temps ?
Quelle est la pire coupe de cheveux {deH} ?
Quelle excuse {H} utilise pour justifier un retard ?
Quel est le péché mignon {deH} ?
Que commande {H} au restaurant sans regarder la carte ?
Quel talent inutile {H} maîtrise à la perfection ?
Quelle est la plus grande peur {deH} ?
Quelle chanson fait hurler {H} en voiture ?
Quel métier {H} voulait faire enfant ?
Quel animal ressemble le plus à {H} ?
Quel est ton meilleur souvenir avec {H} ?
Quelle bêtise avez-vous faite ensemble sans jamais l’avouer ?
Dans quelle situation {H} perd toute patience ?
Quel achat {deH} n’a servi qu’une fois ?
Quel super-pouvoir irait le mieux à {H} ?
Quel voyage {H} rêve de faire ?
Quelle appli {H} ouvre en premier le matin ?
Que fera {H} le jour de ses 80 ans ?`;
export const questionsMariage=M.split('\n'),questionsAnniv=A.split('\n');
export const questions=k=>k==='anniv'||k==='autre'?questionsAnniv:questionsMariage;
export const missions=`Place le mot « courgette » dans une conversation avec {H} sans te faire repérer.
Fais dire « absolument » à {H} trois fois dans la soirée.
Prends une photo {deH} en train de rire, sans prévenir.
Fais applaudir toute la tablée sans donner de raison.
Convaincs {H} de te raconter un souvenir d’école.
Réussis à échanger un accessoire avec {H} pendant une heure.
Porte un toast à un objet posé sur la table.
Fais chanter un refrain à au moins trois personnes.
Appelle {H} par un mauvais prénom et garde ton sérieux.
Obtiens de {H} un high five toutes les heures, trois fois.
Glisse un titre de film dans chaque phrase pendant cinq minutes.
Fais poser tout le groupe comme sur une pochette d’album.
Raconte une anecdote fausse sur {H}. Quelqu’un doit y croire.
Lance une chenille d’au moins quatre personnes.
Fais goûter quelque chose à {H} les yeux fermés.
Obtiens que {H} te donne un conseil de vie très sérieux.
Fais un compliment différent à chaque personne présente.
Parle à {H} en chuchotant jusqu’à ce qu’on te le fasse remarquer.
Fais imiter {H} par deux personnes différentes.
Décroche un selfie avec {H} et une personne inconnue consentante.
Fais deviner un film à {H} en mimant, sans annoncer le jeu.
Termine trois phrases {deH} dans la même conversation.
Fais dire à {H} le nom de son premier coup de cœur.
Commence un débat passionné sur un sujet sans importance.
Offre à {H} un cadeau fabriqué avec ce que tu as sous la main.
Danse sur une musique que personne d’autre n’entend.
Fais répéter une phrase à {H} trois fois en prétextant le bruit.
Trouve un point commun improbable entre {H} et toi.
Fais signer un autographe à {H}.
Obtiens un discours improvisé d’au moins vingt secondes {deH}.`.split('\n');
export const idees={evjf:['Cours de danse avec chorégraphie','Atelier céramique','Atelier parfum','Séance photo','Spa ou hammam','Cours de cuisine','Escape game','Karaoké en salle privée','Balade en bateau','Yoga puis brunch','Cours de surf','Dégustation de vin','Gîte avec piscine','Pique-nique et olympiades'],
evg:['Karting','Escape game','Match au stade','Rafting ou canyoning','Tournoi de padel','Dégustation de bières artisanales','Barbecue et olympiades','Paintball','Cours de surf','Via ferrata','Gîte et poker','Bowling','Stage de pilotage','Randonnée et refuge'],
anniv:['Restaurant privatisé','Dîner à la maison, chacun son plat','Karaoké','Escape game','Pique-nique géant','Atelier cuisine','Soirée jeux','Week-end en gîte','Concert','Balade en bateau','Brunch','Projection de vieilles vidéos']};
idees.mixte=[...idees.evjf.slice(0,8),...idees.evg.slice(0,6)];idees.autre=idees.anniv;
export const remplir=(t,h)=>t.replaceAll('{deH}',/^[aeiouyhàâéèêëîïôöùûü]/i.test(h)?`d’${h}`:`de ${h}`).replaceAll('{H}',h).replace(/ ([?!:;»])/g,'\u00a0$1').replace(/« /g,'«\u00a0');
export const TYPES={evjf:'EVJF',evg:'EVG',mixte:'Fête commune des futurs mariés',anniv:'Anniversaire surprise',autre:'Autre fête surprise'};
