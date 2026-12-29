# Chahut

Préparer une fête en secret : dates, budget anonyme, idées, comptes, programme, quiz en direct.

Site : https://hzk2jyxysv-boop.github.io/chahut/

- `src/` et `build.mjs` : sources. `npm run build` génère `docs/`, servi par GitHub Pages.
- `supabase/migrations` : base Postgres. Tout passe par des fonctions `ch_*`, aucune table n'est exposée.
- `supabase/functions/commande` : active le Pass Fête à la réception d'une commande Shopify.
- `npm test` : tests de la base et des calculs. `node tests/e2e.mjs` et `node tests/pages.mjs` : parcours dans Chrome.

La clé Supabase présente dans `src/lib.js` est publique par conception.
