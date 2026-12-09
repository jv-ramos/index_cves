#!/bin/bash
CVES=$1
ARQUIVO="${2:-test_merge.csv}"

LISTA=$(echo "$CVES" | tr ',' '\n' | sort -u | paste -sd, -)
TOTAL=$(echo "$LISTA" | tr ',' '\n' | wc -l)

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

curl -s "https://api.first.org/data/v1/epss?cve=$LISTA" > "$TMP/epss.json"
curl -s "https://services.nvd.nist.gov/rest/json/cves/2.0?cveIds=$LISTA" > "$TMP/nvd.json"

RESULTADOS=$(jq '.totalResults' "$TMP/nvd.json")
if [ "$RESULTADOS" -gt "$TOTAL" ]; then
  echo "Erro: a NVD retornou $RESULTADOS resultados (esperado no máximo $TOTAL)." >&2
  exit 1
fi

{
  echo 'cve,epss,percentile,version,baseScore,exploitabilityScore,impactScore,vendor,product,date'
  jq -r -n --slurpfile epss "$TMP/epss.json" --slurpfile nvd "$TMP/nvd.json" '
    ( [ $nvd[0].vulnerabilities[]?.cve
    | . as $c
    | (($c.metrics.cvssMetricV31 // $c.metrics.cvssMetricV30 // $c.metrics.cvssMetricV2 // [])[0]) as $m
    | ($c.affected[0].affectedData[0] // {}) as $a
    | ([ $c.configurations[]?.nodes[]?.cpeMatch[]?
         | select(.vulnerable == true)
         | .criteria | split(":") ] | .[0]) as $cpe
    | { key: $c.id,
        value: {
          version: $m.cvssData.version,
          baseScore: $m.cvssData.baseScore,
          exploitabilityScore: $m.exploitabilityScore,
          impactScore: $m.impactScore,
          vendor:  (($a.vendor  | select(. != null and . != "" and . != "n/a")) // $cpe[3]),
          product: (($a.product | select(. != null and . != "" and . != "n/a")) // $cpe[4])
        } }
  ] | from_entries ) as $n    | $epss[0].data[]
    | . as $e
    | ($n[$e.cve] // {}) as $v
    | [ $e.cve, ($e.epss|tonumber), ($e.percentile|tonumber),
        $v.version, $v.baseScore, $v.exploitabilityScore, $v.impactScore,$v.vendor, $v.product,
        $e.date ]
    | @csv'
} > "$ARQUIVO"
