
clear
echo "========================================"
echo "   FECHAMENTO MENSAL — $(date +%B/%Y)"
echo "========================================"

LOG="/var/log/fechamento.log"
echo "$(date '+%Y-%m-%d %H:%M:%S') - INICIO DO FECHAMENTO MENSAL" | sudo tee -a $LOG

echo -e "\n[1/3] Processando arquivos das filiais..."
./processar_filiais.sh
if [ $? -ne 0 ]; then
    echo "Erro na etapa 1"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERRO: Falha no processamento das filiais" | sudo tee -a $LOG
    exit 1
fi

TOTAL=$(cat /tmp/total_consolidado.txt 2>/dev/null)

echo -e "\n[2/3] Gerando relatorio"
./gerar_relatorio.sh "$TOTAL"
if [ $? -ne 0 ]; then
    echo "Erro na etapa 2"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERRO: Falha na geracao do relatorio" | sudo tee -a $LOG
    exit 1
fi

echo -e "\n[3/3] Arquivando e limpando..."
./arquivar_e_limpar.sh
if [ $? -ne 0 ]; then
    echo "Erro na etapa 3"
    echo "$(date '+%Y-%m-%d %H:%M:%S') - ERRO: Falha no arquivamento" | sudo tee -a $LOG
    exit 1
fi

echo -e "\n========================================"
echo "  FECHAMENTO CONCLUIDO COM SUCESSO!"
echo "  Tempo: $(date +%H:%M:%S)"
echo "  Log salvo em $LOG"
echo "========================================"

echo "$(date '+%Y-%m-%d %H:%M:%S') - SUCESSO: Fechamento mensal concluido" | sudo tee -a $LOG

rm -f /tmp/total_consolidado.txt /tmp/filiais_detalhes.txt
