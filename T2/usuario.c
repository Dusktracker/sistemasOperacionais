/* usuario.c - programas que rodam em modo usuario (sem in/out/halt) */
#include "so.h"

int so_chama(int num, int a1, int a2);   

void escreve(int c)
{
    so_chama(SO_ESCREVE, c, 0);
}

int le(void)
{
    return so_chama(SO_LE, 0, 0);
}

int cria_proc(int endereco)
{
    return so_chama(SO_CRIA_PROC, endereco, 0);
}

int mata_proc(int pid)
{
    return so_chama(SO_MATA_PROC, pid, 0);     
}

int espera_proc(int pid)
{
    return so_chama(SO_ESPERA_PROC, pid, 0);
}

void fim_processo(void)
{
    mata_proc(0);
}

void calcula(int n)
{
    int i;
    int x;
    x = 0;
    for (i = 0; i < n; i++) {
        x = x + i;
    }
}

void trabalha(int c, int rodadas)
{
    int i;
    for (i = 0; i < rodadas; i++) {
        calcula(400);
        escreve(c);
    }
}

void proc_a(void)
{
    trabalha('A', 6);
}

void proc_b(void)
{
    trabalha('B', 6);
}

void proc_c(void)
{
    trabalha('C', 2);
}

void proc_filho(void)
{
    trabalha('f', 3);
}

void proc_pai(void)
{
    int p;
    p = cria_proc((int) proc_filho);
    trabalha('P', 1);
    espera_proc(p);
    escreve('p');
}

void proc_init(void)
{
    int pa;
    int pb;
    int pc;
    int pp;
    pa = cria_proc((int) proc_a);
    pb = cria_proc((int) proc_b);
    pc = cria_proc((int) proc_c);
    pp = cria_proc((int) proc_pai);
    espera_proc(pa);
    espera_proc(pb);
    espera_proc(pc);
    espera_proc(pp);
    escreve('\n');
}
