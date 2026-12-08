# Script para Indexar CVE's 

⚠️ Importante: O script foi desenvolvido para uso pessoal e pouco testado estando sujeito a falhas inesperadas.

## Resultado esperado
![Resultado esperado](./resultado_esperado.png)

Baixe o repositório com o script

```sh
git clone https://github.com/jv-ramos/index_cves.git # Https

git clone git@github.com:jv-ramos/index_cves.git # Ssh
```

Navegue até o diretório e altere as permissões do script para execução
```sh
cd index_cves # Depende do local onde você baixou o repositório

chmod u+x indexar_cves.sh # Adciona permissão de execução para o usuário dono do arquivo

ls -la

drwxr-xr-x user user 4.0 KB Tue Dec  8 15:54:58 2026  .
drwxr-xr-x user user 4.0 KB Tue Dec  8 15:54:43 2026  ..
drwxr-xr-x user user 4.0 KB Tue Dec  8 16:02:51 2026  .git
.rwxr--r-- user user 1.4 KB Tue Dec  8 15:53:05 2026  indexar_cves.sh
# A linha acima deve conter um "x" ao em vez de um "-" na posição do quarto caractere
# indicando que o script tem permissão de execução.
```

Como usar
```sh
# Estando no diretório do script
# execute-o chamando seu nome no terminal
# seguido da(s) CVE(s) que desejar
# seguido do nome do arquivo de saída (opcional)
# ./index_cve_table.sh "<CVE(s)>" <nome_do_arquivo.csv>

./index_cve_table.sh "CVE-2011-2523,CVE-2010-2075" cve_epss_table.csv
```
Note que o uso de aspas só é necessário quando se busca multiplas CVEs
