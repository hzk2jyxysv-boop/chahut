# Chahut

Organiser un EVG, un EVJF ou une surprise : 50 destinations comparées selon le budget, vote du groupe, recherche de logement, programme, comptes. Jeux en bonus.

Site : https://hzk2jyxysv-boop.github.io/chahut/

- `src/` et `build.mjs` : sources. `npm run build` génère `docs/`, servi par GitHub Pages.
- `supabase/migrations` : base Postgres. Tout passe par des fonctions `ch_*`, aucune table n'est exposée.
- `supabase/functions/commande` : active le Pass Fête à la réception d'une commande Shopify.
- `npm test` : tests de la base et des calculs. `node tests/e2e.mjs` et `node tests/pages.mjs` : parcours dans Chrome.

Prix de `src/villes.js` : Post Office City Costs Barometer 2026 pour 28 villes, estimation Chahut pour les 22 autres.

La clé Supabase présente dans `src/lib.js` est publique par conception.
