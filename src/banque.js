// Huit, quatorze, onze, dix et cinq questions : l'ordre suit les rubriques de la page publique.
const M=`Qui a fait le premier pas, et comment ?
Qu’as-tu pensé {deH} dans les dix premières minutes ?
Où s’est terminé votre premier vrai rendez-vous ?
Qu’as-tu caché à {H} au début, et avoué plus tard ?
Qui a écrit en premier le lendemain ?
À quel moment as-tu compris que c’était sérieux ?
Quel détail a failli te faire fuir ?
Qui a dit « je t’aime » en premier ?
Que fait {H} dans les cinq minutes qui suivent le réveil ?
Quelle excuse {H} utilise pour ne pas sortir le soir ?
Que commande {H} au restaurant sans lire la carte ?
Quel est le plat que {H} surestime dans sa propre cuisine ?
Qui gère l’argent chez vous, et est-ce une bonne idée ?
Quelle corvée {H} fait semblant de ne pas voir ?
À quoi {H} passe trop de temps sur son téléphone ?
Quel est le prix du dernier achat que {H} a minimisé ?
Quelle série {H} a regardée sans t’attendre ?
Que trouve-t-on toujours dans la voiture ou le sac {deH} ?
Qui prend toute la place dans le lit ?
Quel compliment touche vraiment {H} ?
Quelle phrase {H} répète sans s’en rendre compte ?
Que fait {H} quand tu n’es pas à la maison ?
Quel est le sujet de dispute qui revient toujours ?
Qui s’excuse en premier ?
Quel vêtement {deH} voudrais-tu voir disparaître ?
Dans quelle situation {H} devient de mauvaise foi ?
Quel sujet faut-il éviter avec {H} à table ?
Sur quoi {H} se croit bien meilleur qu’en réalité ?
Quel est le pire cadeau que {H} t’a fait ?
Quelle manie {deH} as-tu fini par adopter ?
Après combien de verres {H} commence à refaire le monde ?
Quel ami {deH} t’a demandé le plus de patience ?
Quel message {H} n’aurait jamais dû envoyer ?
Quel est votre meilleur souvenir de voyage à deux ?
Quelle a été votre plus belle galère ?
Quelle soirée {H} préférerait que tu ne racontes pas ?
Qu’est-ce que {H} a changé dans ta vie ?
Quel surnom {deH} est resté secret jusqu’ici ?
De quoi {H} est fier sans oser le dire ?
Quelle célébrité {H} trouve un peu trop bien ?
Quel choix {deH} as-tu soutenu sans y croire ?
Quand as-tu vu {H} pleurer pour la dernière fois ?
Quel secret gardes-tu pour {H} depuis longtemps ?
Qu’est-ce qui te fait dire oui sans hésiter ?
Qui va craquer en premier pendant la cérémonie ?
Quel détail du mariage {H} trouve inutile ?
Où vous voyez-vous dans dix ans ?
Quel conseil donnerais-tu à quelqu’un qui doit vivre avec {H} ?`;
const A=`Dans quelles circonstances as-tu rencontré {H} ?
Quelle a été ta première impression {deH} ?
Quelle phrase {H} répète sans s’en rendre compte ?
Quelle excuse {H} donne toujours pour un retard ?
Que commande {H} au restaurant sans lire la carte ?
Sur quoi {H} se croit bien meilleur qu’en réalité ?
Dans quelle situation {H} devient de mauvaise foi ?
Quelle soirée {H} préférerait que tu ne racontes pas ?
Quel message {H} n’aurait jamais dû envoyer ?
Quel achat {deH} n’a jamais servi ?
Quel métier {H} aurait pu faire dans une autre vie ?
Quel est ton meilleur souvenir avec {H} ?
De quoi {H} est fier sans oser le dire ?
Quel sujet faut-il éviter avec {H} à table ?
Que fait {H} pour se remettre d’une mauvaise journée ?
Quelle décision {deH} t’a le plus surpris ?
Quel compliment touche vraiment {H} ?
À quoi {H} passe trop de temps ?
Quel rêve {H} repousse depuis des années ?
Où sera {H} dans dix ans ?`;
export const questionsMariage=M.split('\n'),questionsAnniv=A.split('\n');
export const questions=k=>k==='anniv'||k==='autre'?questionsAnniv:questionsMariage;
export const missions=`Amène {H} à donner son avis sur l’immobilier.
Fais dire à {H} : « de toute façon, j’avais raison ».
Obtiens de {H} une anecdote que personne ici ne connaît.
Fais raconter à {H} sa pire soirée, sans le demander directement.
Convaincs une autre personne que tu as déjà vécu dans cette ville.
Prends une photo {deH} assez belle pour finir encadrée.
Fais porter un toast à quelqu’un qui n’en avait pas l’intention.
Glisse une fausse citation dans la conversation et fais-la approuver.
Fais changer {H} de place à table sans le lui demander.
Obtiens du bar ou du restaurant l’histoire de l’endroit.
Fais débattre le groupe dix minutes sur un sujet sans enjeu.
Fais avouer à {H} un achat regretté.
Obtiens de {H} un conseil de couple, et prends-le au sérieux.
Fais choisir ta commande par {H}, sans expliquer pourquoi.
Fais parler {H} dans une langue étrangère, une phrase complète.
Rapproche deux personnes du groupe qui se connaissent mal.
Obtiens que {H} ajoute une chanson à la playlist et la défende.
Fais reconnaître un tort à quelqu’un d’autre que {H}.
Raconte une histoire vraie que tout le monde croira fausse.
Place un mot rare trois fois dans la soirée sans être repéré.
Fais dire à {H} ce qui l’a décidé à se lancer.
Obtiens une recommandation d’adresse d’une personne du coin.
Fais ranger tous les téléphones pendant un repas entier.
Récupère un objet souvenir de la soirée pour {H}, avec accord.
Fais dire à trois personnes ce qu’elles admirent chez {H}.
Garde ton sérieux pendant toute une histoire racontée par {H}.
Trouve qui, dans le groupe, a rencontré {H} en premier.
Laisse {H} gagner un débat, puis dis-le à la fin de la soirée.
Obtiens de {H} une promesse à tenir dans l’année.
Fais raconter la rencontre {deH} avec chaque personne présente.`.split('\n');
// « Qui de nous » : au compte de trois, tout le monde désigne quelqu'un.
export const quiDeNous=`Qui de nous a le plus changé en dix ans ?
Qui de nous répond encore aux messages de son ex ?
Qui de nous quittera son travail en premier ?
Qui de nous gagne plus que ce qu’on imagine ?
Qui de nous a annulé à la dernière minute avec la pire excuse ?
Qui de nous finira à la campagne avec un potager ?
Qui de nous serait le plus dur à vivre en colocation ?
Qui de nous regarde son compte en banque les yeux fermés ?
Qui de nous sait un secret sur chacun ici ?
Qui de nous est le plus romantique, sans l’admettre ?
Qui de nous appellerait-on à trois heures du matin ?
Qui de nous a la vie amoureuse la plus romanesque ?
Qui de nous part toujours sans dire au revoir ?
Qui de nous négocierait le mieux une garde à vue ?
Qui de nous juge en silence les choix de vin ?
Qui de nous a déjà menti sur son âge ou son salaire ?
Qui de nous se remet le plus mal d’une nuit courte ?
Qui de nous pourrait tout plaquer pour un coup de foudre ?
Qui de nous surveille discrètement les réseaux des autres ?
Qui de nous est meilleur ami que conjoint ?
Qui de nous aura la crise de la quarantaine la plus spectaculaire ?
Qui de nous dit « on se fait un truc bientôt » sans jamais rappeler ?
Qui de nous a le plus de mal à dire pardon ?
Qui de nous survivrait le mieux sans téléphone ?
Qui de nous ferait le meilleur discours de mariage ?
Qui de nous a refusé la plus belle occasion ?
Qui de nous paierait l’addition sans rien dire ?
Qui de nous a l’avis le plus tranché sur l’éducation des enfants des autres ?
Qui de nous est le plus différent au travail ?
Qui de nous a le plus d’histoires qu’il ne racontera pas ce soir ?`.split('\n');
export const idees={evjf:['Spa ou hammam','Dégustation de vin','Table de chef','Balade en bateau','Cours de cuisine','Atelier céramique','Atelier parfum','Séance photo','Cours de surf','Karaoké en salle privée','Concert','Yoga et brunch','Randonnée','Villa avec piscine'],
evg:['Karting','Tournoi de padel','Match au stade','Rafting ou canyoning','Stage de pilotage','Dégustation de whisky','Brasserie artisanale','Via ferrata','Cours de surf','Grillades et poker','Sortie en bateau','Restaurant de viande','Randonnée et refuge','Spa'],
anniv:['Restaurant privatisé','Dîner à la maison','Table de chef','Dégustation de vin','Concert','Week-end à la campagne','Balade en bateau','Cours de cuisine','Karaoké en salle privée','Spa','Brunch','Soirée poker']};
idees.mixte=[...idees.evjf.slice(0,7),...idees.evg.slice(0,6)];idees.autre=idees.anniv;
export const remplir=(t,h)=>t.replaceAll('{deH}',/^[aeiouyhàâéèêëîïôöùûü]/i.test(h)?`d’${h}`:`de ${h}`).replaceAll('{H}',h).replace(/ ([?!:;»])/g,'\u00a0$1').replace(/« /g,'«\u00a0');
export const TYPES={evjf:'EVJF',evg:'EVG',mixte:'EVJF et EVG communs',anniv:'Anniversaire surprise',autre:'Fête surprise'};
