
PENDENTES="/dados/filiais/pendentes"
LOG="/var/log/fechamento.log"
TEMP_DETALHES="/tmp/filiais_detalhes.txt"

echo "=== Processando arquivos das filiais ==="

if [ ! -d "$PENDENTES" ] || [ -z "$(ls -A $PENDENTES 2>/dev/null)" ]; then
    echo "Erro: Nenhum arquivo encontrado em $PENDENTES"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERRO: Nenhum arquivo para processar" | sudo tee -a $LOG
    exit 1
fi

total_geral=0
> "$TEMP_DETALHES" 

echo "----------------------------------------"
for arquivo in "$PENDENTES"/vendas_*.txt; do
    if [ -f "$arquivo" ]; then
        filial=$(grep -oP 'FILIAL:\s*\K.*' "$arquivo" | tr -d '\r')
        total_linha=$(grep "TOTAL:" "$arquivo" | head -1)
        
        valor=$(echo "$total_linha" | grep -oP 'R\$\s*\K[0-9.,]+')
        valor_limpo=$(echo "$valor" | sed 's/\.//g' | sed 's/,/./g')
        
        total_geral=$(echo "$total_geral + $valor_limpo" | bc)
        
        echo "$filial → R$ $valor"
        echo "$filial|$valor" >> "$TEMP_DETALHES"
    fi
done

echo "----------------------------------------"
echo "Total consolidado: R$ $(echo $total_geral | sed 's/\./,/g')"

echo "$total_geral" > /tmp/total_consolidado.txt

exit 0