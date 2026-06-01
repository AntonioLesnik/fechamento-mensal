
if [ -z "$1" ]; then
    echo "Erro: Uso: $0 <total_consolidado>"
    exit 1
fi

TOTAL="$1"
MES=$(date +%B | tr '[:upper:]' '[:lower:]')
ANO=$(date +%Y)
DATA_HORA=$(date '+%d/%m/%Y as %H:%M')

RELATORIO="/dados/relatorios/fechamento_${MES}_${ANO}.txt"
TEMP_DETALHES="/tmp/filiais_detalhes.txt"

cat > "$RELATORIO" << EOF
========================================
       RELATORIO DE FECHAMENTO MENSAL
========================================

Data de geracao: $DATA_HORA
Mes/Ano: ${MES^}/${ANO}

FILIAIS PROCESSADAS:
----------------------------------------
EOF

while IFS='|' read -r filial valor; do
    echo "• $filial → R$ $valor" >> "$RELATORIO"
done < "$TEMP_DETALHES"

cat >> "$RELATORIO" << EOF

----------------------------------------
TOTAL GERAL CONSOLIDADO: R$ $(echo $TOTAL | sed 's/\./,/g')
----------------------------------------

Relatorio gerado automaticamente em $DATA_HORA
Sistema de Automacao - Distribuidora de Alimentos
EOF

echo "Relatorio gerado com sucesso em $RELATORIO"
exit 0