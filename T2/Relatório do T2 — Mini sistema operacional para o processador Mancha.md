# Relatório do T2 — Mini sistema operacional para o processador Mancha

**Disciplina:** Sistemas Operacionais — UFSM **Autores:** Gustavo Conrad e João Pedro Guerra

## 1. O sistema implementado

O SO roda sobre a BIOS fornecida (`bios_mancha`) e é escrito em C (compilado pelo `mcc`), com uma pequena ponte em assembly para o que C não expressa (portas de E/S, `halt`, instalação das chamadas de sistema e do relógio, primeiro `rete`).

| Arquivo     | Conteúdo                                                                                               |
| ----------- | ------------------------------------------------------------------------------------------------------ |
| `so.c`      | kernel: tabela de processos, escalonadores, chamadas de sistema, métricas e relatório                  |
| `so.h`      | números das chamadas de sistema e configuração (`ESCALONADOR`, `QUANTUM`, `TICKS`)                     |
| `ponte.asm` | E/S, instalação das syscalls (`trap 7`), relógio, contagem de interrupções de console, primeiro `rete` |
| `usuario.c` | processos de usuário e biblioteca de chamadas de sistema                                               |
| `ulib.asm`  | rotina `so_chama`, que executa o `trap 7`                                                              |
| `Makefile`  | compila, monta e executa                                                                               |

**Processos.** Tabela de 8 entradas (`struct Processo`), com estados PRONTO, EXECUTANDO e BLOQUEADO. O pid é um número de série que não é reaproveitado (até 16 processos por execução). Cada processo guarda um quadro de 16 palavras, copiado de e para o endereço fixo onde a CPU empilha o contexto a cada interrupção. Todos começam em modo usuário (`sr = 0`, ou seja, S=0 e I=0): qualquer `in`/`out`/`halt` direto causaria a interrupção 2.

**Chamadas de sistema** (`trap 7`, número em `r0`, argumentos em `r1`..): `SO_LE`, `SO_ESCREVE`, `SO_CRIA_PROC`, `SO_MATA_PROC` (pid 0 = o próprio processo) e `SO_ESPERA_PROC`. `SO_LE` e `SO_ESCREVE` bloqueiam o processo quando o dispositivo não está pronto; `SO_ESPERA_PROC` bloqueia até a morte do processo indicado e devolve erro se ele não existe ou é o próprio chamador.

**Bloqueio e pendências.** A função `so_pendencias` roda a cada interrupção do relógio e a cada troca de processo: verifica os dispositivos que causaram bloqueio, faz a operação pendente e desbloqueia o processo. Quando todos os processos estão bloqueados, roda um processo ocioso em modo usuário, com as interrupções ligadas.

**Escalonadores** (escolhidos em `so.h`):

- **Round-robin:** fila de prontos; quem fica pronto (criado ou desbloqueado) vai para o fim; o escalonador escolhe o primeiro. O quantum é medido em interrupções de relógio (tiques); ao zerar, o processo vai para o fim da fila se houver outro pronto.
- **Prioridade:** mesmo mecanismo de quantum, mas escolhe o pronto de menor valor de prioridade. A prioridade começa em 0,5 e, quando o processo perde a CPU (bloqueio ou fim de quantum), vira `prio = (prio + t_exec / t_quantum) / 2`, com `t_exec = quantum − quantum restante`. Implementada em ponto fixo (×1000).

**Métricas** (impressas quando o init morre): processos criados, tempo total, tempo ocioso, interrupções por tipo, preempções, e por processo: tempo de retorno, preempções, número de entradas e tempo em cada estado e tempo médio de resposta (entre desbloquear e ser escalonado).

## 2. Metodologia

**Carga de trabalho** (`usuario.c`). O init (pid 1) cria quatro processos e espera cada um morrer:

| pid | Processo | Comportamento                                                                 |
| --- | -------- | ----------------------------------------------------------------------------- |
| 2   | A        | 6 rodadas de cálculo (laço de 400 voltas) seguidas de `SO_ESCREVE`            |
| 3   | B        | idem, 6 rodadas                                                               |
| 4   | C        | idem, 2 rodadas (processo curto)                                              |
| 5   | pai      | cria o filho, faz 1 rodada, depois bloqueia em `SO_ESPERA_PROC` e escreve `p` |
| 6   | filho    | 3 rodadas de cálculo e escrita                                                |

**Configurações testadas:** round-robin e prioridade, cada um com quantum de 1, 2 e 4 tiques (6 execuções). Um tique é uma interrupção de relógio, programada a cada 5000 instruções.

**Unidade de tempo.** Todos os tempos estão em **tiques** (1 tique = 5000 instruções, medidas pelo contador de interrupções do relógio). Eventos que ocorrem entre dois tiques não são distinguidos.

**Coleta.** Cada configuração foi executada uma vez no simulador (`D0`, `C`), saindo do simulador com `F` antes da seguinte (o comando `R` do simulador reinicia a CPU mas não recarrega a memória, o que acumularia as métricas). A saída do relatório foi gravada do terminal.

## 3. Resultados

### 3.1 Totais

| Configuração          | Tempo total (tiques) | Tempo ocioso | Preempções | Interrupções de relógio |
| --------------------- | -------------------- | ------------ | ---------- | ----------------------- |
| RR, quantum 1         | 74                   | 0            | 71         | 74                      |
| RR, quantum 2         | 52                   | 0            | 22         | 52                      |
| RR, quantum 4         | 46                   | 0            | 9          | 46                      |
| Prioridade, quantum 1 | 81                   | 0            | 76         | 81                      |
| Prioridade, quantum 2 | 54                   | 0            | 23         | 54                      |
| Prioridade, quantum 4 | 47                   | 0            | 9          | 47                      |

Em todas as execuções foram criados 6 processos, houve 0 interrupções de console (ninguém digitou) e o número de chamadas de sistema (`trap 7`) ficou em torno de 362 a 364 (valor exato lido apenas em RR q1 = 364 e RR q2 = 362).

### 3.2 Tempo de retorno por processo (tiques)

| Processo     | RR q1 | RR q2 | RR q4 | Prio q1 | Prio q2 | Prio q4 |
| ------------ | ----- | ----- | ----- | ------- | ------- | ------- |
| 1 (init)     | 74    | 52    | 46    | 81      | 54      | 47      |
| 2 (A)        | 73    | 51    | 42    | 80      | 52      | 43      |
| 3 (B)        | 71    | 48    | 44    | 78      | 53      | 46      |
| 4 (C, curto) | 33    | 23    | 23    | 40      | 25      | 28      |
| 5 (pai)      | 52    | 44    | 45    | 55      | 38      | n/d     |
| 6 (filho)    | 47    | 34    | 31    | 50      | 31      | n/d     |

### 3.3 Tempo médio de resposta do pai (tiques)

O pai é o único processo que bloqueia e é desbloqueado durante a execução (além do init), então é o que tem resposta média diferente de zero.

| RR q1 | RR q2 | RR q4 | Prio q1 | Prio q2 | Prio q4 |
| ----- | ----- | ----- | ------- | ------- | ------- |
| 2.0   | 4.0   | 1.0   | 0.0     | 0.0     | n/d     |

### 3.4 Estados (executando, em tiques)

Em todas as execuções, a soma do tempo em estado executando de todos os processos é igual ao tempo total (a CPU nunca ficou ociosa). Para cada processo, pronto + bloqueado + executando é igual ao tempo de retorno, o que serve de verificação das métricas. Exemplo (Prioridade, quantum 2, pai): pronto 3 vezes/14 tiques, bloqueado 1 vez/20, executando 3 vezes/4, soma 38.

## 4. Análise

1. **Quantum maior reduz o custo de troca de contexto.** Nos dois escalonadores o tempo total cai com o quantum (RR: 74, 52, 46; prioridade: 81, 54, 47) e as preempções despencam (RR: 71, 22, 9). Cada troca copia dois quadros de 16 palavras e percorre a fila em C sem otimização, e esse tempo conta no relógio; com quantum 1 há uma troca por tique. O ganho diminui a cada passo (de 2 para 4 o total cai pouco).
2. **O escalonador por prioridade custou um pouco mais que o round-robin nesta carga:** 81 contra 74, 54 contra 52 e 47 contra 46 tiques. Parte vem das preempções a mais e parte do custo de varrer a fila atrás do menor valor de prioridade.
3. **Prioridade favorece quem bloqueia.** O pai, que passa a maior parte do tempo bloqueado, ficou com resposta média 0.0 com quantum 1 e 2 (contra 2.0 e 4.0 no round-robin) e terminou antes com quantum 2 (38 contra 44 tiques). Com quantum 1 esse ganho não aparece no retorno (55 contra 52), e a resposta média sem diferença de ordem de grandeza.
4. **Prioridade não favorece processos curtos.** O processo C (curto, só calcula) terminou depois em prioridade que em round-robin (25 contra 23 com quantum 2, 28 contra 23 com quantum 4), porque a política só olha a fração do quantum usada, e C usa o quantum inteiro, como A e B.
5. **Resposta média e granularidade.** A resposta média do pai no round-robin (2.0, 4.0, 1.0) não segue tendência com o quantum. Com tique de 5000 instruções, diferenças de um ou dois tiques estão no limite da resolução da medida, e este trabalho não tira conclusão forte desses valores.

## 5. Limitações

- **Resolução:** tempos em tiques de 5000 instruções. Quantum de 1 tique significa que `t_exec / t_quantum` só assume valores como 0 ou 1.
- **Uma execução por configuração:** a simulação é determinística, mas não foram feitas repetições com cargas diferentes.
- **Carga única:** os resultados valem para a carga descrita na seção 2.
- **Dados não capturados (n/d):** na execução Prioridade q4 os resultados dos pids 5 e 6 não foram lidos da saída; as demais linhas foram conferidas pela igualdade pronto + bloqueado + executando = retorno. Na execução RR q1 o detalhe de estados do pid 6 foi obtido por conta (35 tiques pronto e 12 executando), assumindo ocioso 0.
- **Violações:** uma exceção de CPU (violação de segmento, instrução privilegiada) cai no pânico da BIOS e para o sistema; não há tratamento que mate só o processo culpado.

## 6. Como reproduzir

Com o repositório do professor clonado e compilado (`make` na raiz), coloque os arquivos desta entrega numa pasta ao lado de `bios_mancha/` e, nessa pasta:

```
make clean
make
make run
```

No simulador: `D0`, `C`, esperar `CPU parada (halt)` e sair com `F`. Para trocar de configuração, edite `ESCALONADOR` (1 = round-robin, 2 = prioridade) e `QUANTUM` em `so.h`.
