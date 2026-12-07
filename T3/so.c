/*
so.c: processos de usuario isolados por paginacao (carga completa)
base: o so.c do T2 (escalonadores, bloqueio, métricas)
o que foi acrescentado por causa do t3 foi:
- gerenciador de quadros fisicos livres
- cada processo tem tabela de paginas propria (1 quadro de 512 bytes)
- programas ficam no disco(diretorio no setor 0) e sao carregados em SO_CRIA_PROC
- tratador das excecoes 1..5 mata so o processo culpado.

o proprio kernel roda com P=1 usando uma tabela "identidade" (tab_kernel)
o Mancha nao desliga o bit P ao entrar numa interrupcao, entao o campo cs do
vetor de cada interrupcao aponta para essa tabela.
*/

#include "so.h"

//limites e estados dos processos

#define MAX_PROC 12 //MÁXIMO de processos simultaneamente na tabela
#define MAX_PID  24 //maximo de identificadores de processos criados

#define LIVRE  0 //posicao disponivel para criar um processo
#define PRONTO 1 //Processo aguardando sua vez de executar
#define EXECUTANDO 2 //Processi atualmente utilizando a CPU
#define BLOQUEADO 3 // Processo aguardando algum evento

//motivos pelos quais um processo pode ficar bloqueado

#define ESPERA_LE      1 //Aguardadndo receber um caractere
#define ESPERA_ESCREVE 2 //Aguardando a saida ficar disponivel
#define ESPERA_PROC    3 //Aguardando outro processo terminar

#define MAX_PROGS 16 //quantidade maxima de programas cadastrados no disco.
#define QUADRO_FIM 108 //Limite de quadros físicos reservados para o sistema

//Struct que armazena as inf de cada processo
struct Processo {
    int estado; //Estado atual do processo(livre, pronto, executando ou bloqueado)
    int pid; // Identificador unico do processo.
    int motivo; //motivo pelo qual o processo está bloqueado
    int arg; //argumento associado ao processo ou a uma operação pendente
    int pt; //Endereço fisico da tabela de páginas do processo.
    int prog; //Numero do programa executado pelo processo
};

//Estrutura que armazena as estatísticas de cada processo
struct Estat {
    int criacao;            //Tique em que o processo foic riado
    int fim;                //Tique em que o processo terminou
    int preempcoes;         //Quantidade de vezes que o processo perdeu a CPU
    int n_pronto;           //Quantidade de vezes que entrou no estado pronto
    int n_bloq;             //Quantidade de vezes que entrou no estado bloqueado
    int n_exec;             //Quantidade de vezes que entrou no estado executando
    int t_pronto;           //Tempo total que permaneceu aguardando na fila
    int t_bloq;             //tempo total que permanceceu bloqueado
    int t_exec;             //tempo total que utilizou a cpu
    int desde;              //Tique da ultima mudanca de estado
    int resp_soma;          //soma dos tempos de resposta registrados
    int resp_n;             //quantidade de tempos de resposta registrados
    int resp_pend;          //indica se existe um tempo de resposta aguardando  registro.
    int prio;               //prioridade atual utilizada pelo escalonador
    int faltas;             //quantidade de faltas de pagina de codigo atendidas
};

//tabelas e variaveis utilizadas pelo gerenciamento de processos
struct Processo tabela[MAX_PROC]; //Armazena os dados dos processos
struct Estat est[MAX_PID]; // armazena as estatisticas de cada PID

int quadros[192];       //armazena o cotnexto dos processos(16 palavras por processo).
int pilha_ocioso[32];   //Memoria utilizada como pilha pelo processo ocioso

int atual;              //indice do processo que esta sendo executado atualmente
int proximo_pid;        //identificador que sera atribuido ao proximo processo criado

int fila[MAX_PROC];             //Fila contendo os indices dos processos prontos.
int nf;                         //quantidade de processos atualmente na fila
int quantum_restante;           //Quantidade de tiques restantes para o processo atual
int ticks_por_fatia = TICKS;    //quantidade de instrucoes executadas em cada tique.

//variaveis utilizadas para contabilizar eventos do sistema

int inits[16];          //contadores de ocorrencias de cada interrupcao
int n_preempcoes;       //quantidade total de preempcoes realizadas
int n_mortos_excecao;   //quantidade de processos encerrados por excecoes.
int ocioso_total;       //tempo total em que a CPU ficou sem processos para executar
int ocioso_ativo;       //indica se o processo ocioso esta em execução
int ocioso_desde;       //tique em que o periodo atual de ociosidade começou.

//memoria fisica: metadados de cada quadro (indice = n do quadro)

int qf_estado[128];         //0 fora do pool, 1 livre, 2 em uso fixo(tabela/dados/pilha), 3 codigo(substituivel)
int qf_dono[128];           //indice do processo dono
int qf_pag[128];            //pagina virtual de codigo que ocupa(estado 3)
int qf_cont[128];           //contador de envelhecimento (LRU), 8 bits
int qf_cheg[128];           //ordem de chegada (FIFO)

int seq_cheg;
int cont_env;               //tiques desde o ultimo envelhecimento
int pool_ini;               //pool de quadros depois do kernel
int pool_fim;               //
int quadro_ini;             //primeiro quadro depois do kernel
int tab_kernel;             //endereco fisico da tabela identidade do kernel
int quadro_zero;            //quadro compartilhado so de leitura(zeros)
int n_faltas;               //faltas de pagina de codigo atendidas
int n_subst;                //substituição de quadro
int n_falha_cria;           //criacoes de processo que falharam por falta de memoria

//diretorio de programas(lido do disco)
int n_progs;
int prog_ini[MAX_PROGS];    //setor linear inicial
int prog_np[MAX_PROGS];     //paginas do programa
int prog_pd[MAX_PROGS];     //primeira pagina com dados gravaveis
int prog_sd[MAX_PROGS];     //bit p = 1: a pagina p comeca com o imediato de uma instrucao que comeca na pagina p - 1

//implementadas em ponte.asm / fim.asm

void escreve_caractere(int c);
int saida_pronta(void);
int le_console(void);
int le_tiques(void);
int le_cnt_console(void);
void so_halt(void);
void le_setor(int face, int trila, int setor, int destino);
int fim_kernel(void);

//reutilizada do t2
void so_imprime(char *s)
{
    while (*s != 0) {
        escreve_caractere(*s);
        s = s + 1;
    }
}

//reutilizada do t2
void so_imprime_int(int v)
{
    if (v < 0) {
        escreve_caractere('-');
        v = 0 - v;
    }
    if (v >= 10) {
        so_imprime_int(v / 10);
    }
    escreve_caractere('0' + v % 10);
}

//reutilizada do t2
void so_imprime_hex(int v)
{
    char *d;
    int i;
    d = "0123456789ABCDEF";
    for (i = 12; i >= 0; i = i - 4) {
        escreve_caractere(d[(v >> i) & 15]);
    }
}

//reutilizada do t2
void linha(char *rotulo, int v)
{
    so_imprime(rotulo);
    so_imprime_int(v);
    escreve_caractere('\n');
}

// métricas

//reutilizada do t2
void muda_estado(int i, int novo){
    int e;
    int agora;
    int ant;
    e = tabela[i].pid - 1;
    agora = le_tiques();
    ant = tabela[i].estado;
    if(ant == PRONTO){
        est[e].t_pronto = est[e].t_pronto + agora - est[e].desde;
    }
    if(ant == EXECUTANDO){
        est[e].t_exec = est[e].t_exec + agora - est[e].desde;
    }
    if(ant == BLOQUEADO){
        est[e].t_bloq = est[e].t_bloq+ agora - est[e].desde;
    }

    if(novo == EXECUTANDO && est[e].resp_pend == 1){
        est[e].resp_soma = est[e].resp_soma + agora - est[e].desde;
        est[e].resp_n = est[e].resp_n + 1;
        est[e].resp_pend = 0;
    }
    est[e].desde = agora;
    tabela[i].estado = novo;
    if (novo == PRONTO) {
        est[e].n_pronto = est[e].n_pronto + 1;
    }
    if (novo == BLOQUEADO) {
        est[e].n_bloq = est[e].n_bloq + 1;
    }
    if (novo == EXECUTANDO) {
        est[e].n_exec = est[e].n_exec + 1;
    }
    if (novo == LIVRE) {
        est[e].fim = agora;
    }
}

//reutilizada do t2
void atualiza_prio(int i){
    int e;
    int usado;
    e = tabela[i].pid - 1;
    usado = QUANTUM - quantum_restante;
    est[e].prio = (est[e].prio + usado * 1000 / QUANTUM) / 2;
}

//reutilizada do t2
void imprime_media(int soma, int n){
    int v;
    if (n == 0){
        so_imprime_int(0);
        return;
    }
    v = soma * 10 / n;
    so_imprime_int(v / 10);
    escreve_caractere('.');
    so_imprime_int(v % 10);
}

// reutilizada do t2
void so_fim(void)
{
    so_relatorio();
    so_halt();
}

//processos

//reutilizada do t2
void ocioso(void){
    for(;;){

    }
}


//reutilizada do t2
void fila_entra(int i){
    fila[nf] = i;
    nf = nf + 1;
}

//reutilizada do t2
void fila_remove(int i){
    for(int k = 0; k < nf; k++){
        if(fila[k] == i){
            for(int j = k; nf - 1; j++){
                fila[j] = fila[j + 1];
            }
            nf = nf - 1;
            return;
        }
    }
}

int busca_pid(int pid){
    for(int i = 0; i < MAX_PROC; i++){
        if(tabela[i].estado != LIVRE && tabela[i].pid == pid){
            return i;
        }
    }
    return -1;
}

int ha_vivos(void){
    for(int i = 0; i < MAX_PROC; i++){
        if(tabela[i].estado != LIVRE) return 1;
    }
    return 0;
}

void salva_quadro(int *quadro){
    if(atual < 0) return;
    int base = atual * 16;

    for(int k = 0; k < 16; k++){
        quadros[base + k] = quadro[k];
    }
}

void restaura_quadro(int *quadro){
    if (atual < 0) return;
    int base = atual * 16;

    for(int k = 0; k < 16; k++){
        quadro[k] = quadros[base + k];
    }
}

int prio_de(int i){
    return est[tabela[i].pid - 1].prio;
}

void so_escalona(void){
    int melhor;
    int i;
    int agora;
    if(atual >= 0 && tabela[atual].estado == EXECUTANDO){
        return;
    }
    atual = -1;
    if(nf == 0) return;
    melhor = 0;
    if(ESCALONADOR == 2){
        for(int k = 1; k < nf; k++){
            if(prio_de(fila[k]) < prio_de(fila[melhor])){
                melhor = k;
            }
        }
    }
    i = fila[melhor];
    for(int k = melhor; k < nf - 1; k++){
        fila[k] = fila[k + 1];
    }
    nf = nf - 1;
    if(ocioso_ativo == 1){
        agora = le_tiques();
        ocioso_total = ocioso_total + agora - ocioso_desde;
        ocioso_ativo = 0;
    }
    atual = i;
    quantum_restante = QUANTUM;
    muda_estado(i, EXECUTANDO);
}

void desbloqueia(int k, int ret){
    quadros[k * 16] = ret;
    muda_estado(k, PRONTO);
    est[tabela[k].pid - 1].resp_pend = 1;
    fila_entra(k);
}

void acorda_esperando(int pid){
    for(int k = 0; k < MAX_PROC; k++){
        if(tabela[k].estado == BLOQUEADO && tabela[k].motivo == ESPERA_PROC
            && tabela[k].arg == pid){
                desbloqueia(k, 0);
            }
    }
}

void so_pendencias(void){
    int c;
    for(int k = 0; k < MAX_PROC; k++){
        if(tabela[k].estado == BLOQUEADO){
            if(tabela[k].motivo == ESPERA_LE){
                c = le_console();
                if(c >= 0) desbloqueia(k, c);
            } else if (tabela[k].motivo == ESPERA_ESCREVE){
                if(saida_pronta()){
                    escreve_caractere(tabela[k].arg);
                    desbloqueia(k, 0);
                }
            }
        }
    }
}

int so_troca(int *quadro, int morto){
    if(morto == 0){
        salva_quadro(quadro);
    }
    so_pendencias();
    so_escalona();
    if(atual < 0){
        if(ha_vivos()){
           if (ocioso_ativo == 0) {
                ocioso_ativo = 1;
                ocioso_desde = le_tiques();
            }
            instala_ocioso(quadro);
            return 0; 
        }
        so_fm();
    }
    restaura_quadro(quadro);
    return quadro[0];
}


int bloqueia(int *quadro, int motivo, int arg)
{
    atualiza_prio(atual);
    muda_estado(atual, BLOQUEADO);
    tabela[atual].motivo = motivo;
    tabela[atual].arg = arg;
    return so_troca(quadro, 0);
}
