# Relatório do T3 — Paginação, carga por demanda e substituição de páginas

**Disciplina:** Sistemas Operacionais — UFSM **Autores:** João Guerra, Gustavo Ribeiro e Arthur Lorenço

## 1. O que foi implementado

**Parte I — processos isolados por paginação.** Cada programa de usuário é montado isoladamente (sem `.org`, `crt0.asm` primeiro) e começa no endereço virtual 0. O `mkdisco` grava o disco simulado: setor 0 = diretório; depois os programas (1 página = 1 setor). Em `SO_CRIA_PROC(programa, argumento)` o SO aloca a tabela de páginas (1 quadro), carrega o programa com `bios_disco_le_setor` e monta o quadro inicial (`ip=0`, `sr=0x4000` = S=0, P=1, I=0, `s4` = tabela, `sp` no topo da pilha virtual, `r0` = argumento). O mesmo binário `worker` roda como A, B, C e como filho. `SO_MATA_PROC` devolve todos os quadros. Escrever em página só de leitura gera a exceção 1; acessar página não mapeada gera a 5; nos dois casos só o processo culpado é morto.

**Parte II — carga por demanda do código.** As entradas de código nascem com tipo 0. O tratador da interrupção 5 distingue falta de código de falta de dados assim: numa falta de *busca* o ip salvo é o endereço que faltou (página do ip **ausente**); numa falta de *dados* o ip já aponta para a instrução seguinte, cuja página está **presente** (acabou de ser buscada) — então é erro e o processo morre. Se for falta de código legítima (página < tamanho do programa), o SO aloca um quadro, lê o setor e retoma com `rete`. Dados e pilha ficam alocados na criação.

**Parte III — FIFO e LRU.** Cada quadro de código tem ordem de chegada (FIFO) e um contador de 8 bits (LRU por envelhecimento: a cada tique desloca 1 bit à direita e soma o bit alto se o bit de acesso da entrada estava ligado; depois zera o bit de acesso). Sem quadro livre, a vítima é o mais antigo (FIFO) ou o de menor contador (LRU) e a entrada dela, **na tabela do processo dono**, volta a "ausente". Há contagem de faltas por processo e no total (e de substituições) no relatório final. `LIMITE_QUADROS` limita o pool de quadros dos processos.

### Detalhes do Mancha que influenciaram o projeto
1. **O Mancha não desliga o bit P ao entrar numa interrupção.** O kernel roda com P=1 usando uma tabela "identidade" (`tab_kernel`) apontada pelo campo `cs` de cada quadro do vetor.
2. **Instrução de 2 palavras atravessando a fronteira de página:** se o imediato cai numa página ausente, o ip salvo aponta para o *imediato*, e retomar ali executaria o imediato como instrução. O `mkdisco` percorre o código e grava, no diretório, uma máscara das páginas que começam com um imediato; o tratador então volta o ip 2 bytes. Isso ocorreu de fato em 5 dos 6 programas (só o `worker` escapou).
3. **O DMA do disco usa endereço de 16 bits**, então os quadros dos processos ficam abaixo de 0xD800 (pool de 63 quadros).
4. Só páginas de **código** são substituíveis: não há área de troca no disco e uma falta de dados não é recuperável. Por isso nunca é preciso gravar tipo 3 de volta (o código está em páginas tipo 1 e é descartado). Tabela, pilha e dados graváveis são quadros "fixos".
5. As páginas de dados que só espelham a região de código usam um quadro de zeros compartilhado, só de leitura (assim o teste de escrita ainda gera a exceção 1).

## 2. Metodologia
**Carga (10 processos):** init; três `worker` (A, B, C); `pai` + filho (também `worker`); `teste_escrita` e `teste_pagina` (devem morrer); dois `varre` — programa de 15 páginas de código com uma função "quente" chamada em toda volta e cinco "frias" em rodízio. Escalonador por prioridade, quantum de 2 tiques, **1 tique = 10000 instruções** (com 5000 o tratador do relógio com LRU é mais longo que o período e o relógio dispara de novo antes de o tratador terminar). Cada processo precisa de 3 quadros fixos (tabela + 2 de pilha).

**Execuções:** FIFO, LRU com envelhecimento a cada tique (LRU(1)) e LRU com envelhecimento a cada 4 tiques (LRU(4)), com limites de quadros de 63 (sem limite) até 16. Cada execução foi feita uma vez (a simulação é determinística). Rodei com o mesmo código de CPU, dispositivos e montador do simulador, sem a tela. **Tempo** = instruções executadas. **Concluiu** = terminou com os 10 processos criados, nenhuma criação recusada e só os 2 testes mortos por exceção (✗ na tabela = não concluiu).

## 3. Resultados

Referência: Parte I (carga completa) = 766234 instruções; Parte II sem limite (FIFO) = 770025 instruções, 44 faltas (≈ +0,5%).

| limite (quadros) | FIFO faltas | FIFO subst. | FIFO instr. | LRU(1) faltas | LRU(1) subst. | LRU(1) instr. | LRU(4) faltas | LRU(4) subst. | LRU(4) instr. |
|---|---|---|---|---|---|---|---|---|---|
| sem limite (63) | 44|0|770025 | 44|0|1059196 | 44|0|849528 |
| 50 | 45|1|796023 | 44|0|985809 | –|–|– |
| 46 | 52|8|835816 | 44|0|1018339 | 44|0|799751 |
| 44 | 60|16|877175 | 55|11|1157814 | –|–|– |
| 42 | 67|23|909741 | 57|13|1179012 | 56|13|918512 |
| 40 | 77|34|957073 | 72|28|1276484 | –|–|– |
| 38 | 102|59|1070977 | 90|46|1416265 | 44|0|783100 |
| 36 | 147|105|1276077 | 79|35|1274670 | –|–|– |
| 34 | 147|104|1241989 | 95|54|1387582 | 126|83|1292831 |
| 32 | 191|151|1416619 | 102|62|1378561 | –|–|– |
| 30 | 190|149|1360910 | 160|125|1709827 | 144|102|1312739 |
| 28 | 216|182|1438680 | 187|153|1784555 | –|–|– |
| 26 | 239|201|1456851 | 228|190|1847386 | 48|4|794243 |
| 24 | 260|231|1489075 | 262|228|1890722 | –|–|– |
| 22 | 284|254|1503988 | 336|309|2111125 | 245|203|1500024 |
| 20 | 380|350|1701590 | 508 ✗|483|2551950 | 261|224|1474576 |
| 18 | 516|491|1954047 | 26 ✗|24|529853 | 503|480|2128612 |
| 16 | 547 ✗|519|1855927 | 745 ✗|724|2759048 | 582|554|2170423 |

Menor limite em que a carga concluiu: **FIFO 17**, **LRU(1) 21**, **LRU(4) 16** (os valores logo abaixo falharam: FIFO 16, LRU(1) 20, LRU(4) 14).

## 4. Análise
1. **Carga por demanda custa pouco** quando há memória: 44 faltas somaram ≈ 3,8 mil instruções (+0,5%) sobre a carga completa.
2. **Menos quadros, mais faltas.** No FIFO as faltas sobem de 44 (sem limite) para 60 (44 quadros), 147 (36) e 380 (20); o tempo total passa de 770 mil para 1,70 milhão de instruções.
3. **LRU faz menos faltas que FIFO na maior parte da faixa** (por exemplo 79 contra 147 com 36 quadros, 102 contra 191 com 32). Com 24 quadros empata (262 contra 260) e com 22 quadros fica pior (336 contra 284). Pode ser a carga (muitas páginas "frias" em rodízio) ou o contador de 8 bits; não testei qual.
4. **O LRU por envelhecimento tem custo próprio:** sem nenhuma substituição, LRU(1) usa 1059196 instruções contra 770025 do FIFO (+37%, cerca de 3,4 mil instruções por tique). Por isso, em tempo, o LRU(1) perde do FIFO quase sempre, apesar de menos faltas. Envelhecer a cada 4 tiques reduz esse custo (849528 sem limite, +10%).
5. **Limite mínimo:** abaixo de ~16–21 quadros o sistema não conclui: ou uma criação de processo falha, ou uma falta de código não acha nenhuma página substituível (todos os quadros são fixos) e o processo é morto. O mínimo do LRU(1) foi maior que o do FIFO; uma explicação provável (não verificada) é que o LRU deixa os processos mais lentos e, com isso, mais processos coexistem, somando mais quadros fixos.
6. **Os números não são monótonos** em relação ao limite (ex.: FIFO 36 → 147 faltas, 34 → 147, mas tempo 1276077 contra 1241989; LRU(4) com 38 e 26 quadros quase não substitui). O número de processos vivos ao mesmo tempo muda com o escalonamento, e portanto quantos quadros fixos estão ocupados. Cada ponto é uma única execução; as diferenças pequenas não são conclusivas.

## 5. Limitações
- **Falta de dados com ip no início exato de uma página de código ausente** é confundida com falta de código (o Mancha não guarda o endereço da falta). Só ocorre em acesso ilegal de dados nessa coincidência.
- Só código é substituível (ver item 4 da seção 1); a gravação de páginas tipo 3 de volta ao disco não foi necessária e não foi implementada.
- Disco síncrono: a leitura de uma página bloqueia a máquina inteira (como no enunciado).
- Uma execução por configuração; carga única.

## 6. Como reproduzir
Edite `config.h` (política, limite de quadros, `CARGA_DEMANDA`), depois `make clean && make run` e, no simulador, `D0` e `C`. O relatório de execução aparece no final.
