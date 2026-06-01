
PENDENTES="/dados/filiais/pendentes"
ANO=$(date +%Y)
MES=$(date +%B | tr '[:upper:]' '[:lower:]')
DESTINO="/dados/arquivo/$ANO/$MES"
LOG="/var/log/fechamento.log"

echo "=== Arquivando e limpando ==="

mkdir -p "$DESTINO"

ARQUIVOS=$(ls "$PENDENTES"/*.txt 2>/dev/null | wc -l)

if [ "$ARQUIVOS" -gt 0 ]; then
    mv "$PENDENTES"/*.txt "$DESTINO/" 2>/dev/null
    echo "$ARQUIVOS arquivos movidos para $DESTINO"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - INFO: $ARQUIVOS arquivos arquivados em $DESTINO" | sudo tee -a $LOG
else
    echo "Aviso: Nenhum arquivo para arquivar"
fi


rm -f "$PENDENTES"/*.txt 2>/dev/null

if [ -z "$(ls -A $PENDENTES 2>/dev/null)" ]; then
    echo "Pasta de pendentes limpa com sucesso"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - INFO: Fechamento concluido com sucesso" | sudo tee -a $LOG
else
    echo "Erro: Falha ao limpar pasta de pendentes"
    exit 1
fi

exit 0