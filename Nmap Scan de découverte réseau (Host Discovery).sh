#!/bin/bash

# SCRIPT NMAP - AUDIT DE SECURITE INTERNE
#  UTILISER UNIQUEMENT AVEC AUTORISATION
############################################

TARGET="192.168.1.0/24"
WEB_TARGET="192.168.1.10"
OUTPUT_DIR="rapport_nmap"
DATE=$(date +%Y-%m-%d)

mkdir -p $OUTPUT_DIR

echo "======================================="
echo " 1) Découverte des machines actives"
echo "======================================="
nmap -sn $TARGET -oA $OUTPUT_DIR/discovery_$DATE

echo "======================================="
echo " 2) Scan complet (ports + services + OS + vulnérabilités)"
echo "======================================="
nmap -sS -sV -O -T4 -p- --script=vuln \
$TARGET \
-oA $OUTPUT_DIR/full_scan_$DATE

echo "======================================="
echo " 3) Scan serveur Web"
echo "======================================="
nmap -sS -sV -p 80,443,8080 \
--script=http-enum,http-vuln* \
$WEB_TARGET \
-oA $OUTPUT_DIR/web_scan_$DATE

echo "======================================="
echo " 4) Scan imprimantes réseau"
echo "======================================="
nmap -p 9100,515,631 --script=printer-info \
$TARGET \
-oA $OUTPUT_DIR/printer_scan_$DATE

echo "======================================="
echo " 5) Scan discret (simulation red team)"
echo "======================================="
nmap -sS -Pn -T2 -f --data-length 200 \
$TARGET \
-oA $OUTPUT_DIR/stealth_scan_$DATE

echo "======================================="
echo " Génération des rapports HTML"
echo "======================================="
for file in $OUTPUT_DIR/*.xml; do
    xsltproc $file -o ${file%.xml}.html
done

echo "======================================="
echo " AUDIT TERMINÉ"
echo " Les rapports sont dans le dossier: $OUTPUT_DIR"
echo "======================================="
