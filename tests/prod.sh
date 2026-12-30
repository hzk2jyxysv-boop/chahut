#!/bin/sh
# Vérifie que l'API de production répond et que les tables restent fermées
U=https://stmsnzmxfzoeyixfvews.supabase.co; K=sb_publishable_Lqx7rRVvINGySxtIsO8E2g_1OkjWP_g
c(){ curl -s -m 20 -w ' [%{http_code}]\n' "$U$1" -H "apikey: $K" -H 'Content-Type: application/json' ${2:+-d "$2"} | cut -c1-170; }
c /rest/v1/rpc/ch_state '{"p_token":"faux"}'; c /rest/v1/rpc/ch_admin '{"p_key":"faux"}'; c /rest/v1/events; c /rest/v1/rpc/etat '{}'
c /functions/v1/commande '{"id":1}'; c '/functions/v1/commande?k=0000000000000000000000000000000000000000000000' '{"id":1,"financial_status":"paid","line_items":[{"sku":"CHAHUT-PASS"}]}'
c /functions/v1/voyage '{"token":"faux"}'; c /rest/v1/rpc/ch_trajet '{"p_token":"faux","p_gens":5}'
