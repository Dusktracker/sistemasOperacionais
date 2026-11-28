; ===== código gerado por mcc =====
.text
_f_so_imprime:
	push bp
	ld bp, sp
_L67cea91_4:
	ld r0, (bp+4)
	ld r1, r0
	ldb r0, (r1)
	and r0, 255
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_6
	ld r0, 0
	jmp _L67cea91_7
_L67cea91_6:
	ld r0, 1
_L67cea91_7:
	cmp r0, 0
	jmpc eq, _L67cea91_5
	ld r0, (bp+4)
	ld r1, r0
	ldb r0, (r1)
	and r0, 255
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld r0, (bp+4)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (bp+4)
	jmp _L67cea91_4
_L67cea91_5:
	ld sp, bp
	pop bp
	ret
_f_so_imprime_int:
	push bp
	ld bp, sp
	ld r0, (bp+4)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_14
	ld r0, 0
	jmp _L67cea91_15
_L67cea91_14:
	ld r0, 1
_L67cea91_15:
	cmp r0, 0
	jmpc eq, _L67cea91_16
	ld r0, 45
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld r0, 0
	push r0
	ld r0, (bp+4)
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (bp+4)
_L67cea91_16:
	ld r0, (bp+4)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ge, _L67cea91_17
	ld r0, 0
	jmp _L67cea91_18
_L67cea91_17:
	ld r0, 1
_L67cea91_18:
	cmp r0, 0
	jmpc eq, _L67cea91_19
	ld r0, (bp+4)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	div r0, r1
	push r0
	call _f_so_imprime_int
	add sp, 2
_L67cea91_19:
	ld r0, 48
	push r0
	ld r0, (bp+4)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	ld r2, r0
	div r0, r1
	mul r0, r1
	sub r2, r0
	ld r0, r2
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld sp, bp
	pop bp
	ret
_f_linha:
	push bp
	ld bp, sp
	ld r0, (bp+4)
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, (bp+6)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, 10
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld sp, bp
	pop bp
	ret
_f_muda_estado:
	push bp
	ld bp, sp
	sub sp, 6
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (bp+-2)
	call _f_le_tiques
	st r0, (bp+-4)
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	st r0, (bp+-6)
	ld r0, (bp+-6)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_48
	ld r0, 0
	jmp _L67cea91_49
_L67cea91_48:
	ld r0, 1
_L67cea91_49:
	cmp r0, 0
	jmpc eq, _L67cea91_50
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+12)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+18)
	ld r1, r0
	pop r0
	sub r0, r1
	pop r1
	st r0, (r1+12)
_L67cea91_50:
	ld r0, (bp+-6)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_51
	ld r0, 0
	jmp _L67cea91_52
_L67cea91_51:
	ld r0, 1
_L67cea91_52:
	cmp r0, 0
	jmpc eq, _L67cea91_53
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+16)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+18)
	ld r1, r0
	pop r0
	sub r0, r1
	pop r1
	st r0, (r1+16)
_L67cea91_53:
	ld r0, (bp+-6)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_54
	ld r0, 0
	jmp _L67cea91_55
_L67cea91_54:
	ld r0, 1
_L67cea91_55:
	cmp r0, 0
	jmpc eq, _L67cea91_56
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+14)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+18)
	ld r1, r0
	pop r0
	sub r0, r1
	pop r1
	st r0, (r1+14)
_L67cea91_56:
	ld r0, (bp+6)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_59
	ld r0, 0
	jmp _L67cea91_60
_L67cea91_59:
	ld r0, 1
_L67cea91_60:
	cmp r0, 0
	jmpc eq, _L67cea91_58
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+24)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_61
	ld r0, 0
	jmp _L67cea91_62
_L67cea91_61:
	ld r0, 1
_L67cea91_62:
	cmp r0, 0
	jmpc eq, _L67cea91_58
	ld r0, 1
	jmp _L67cea91_57
_L67cea91_58:
	ld r0, 0
_L67cea91_57:
	cmp r0, 0
	jmpc eq, _L67cea91_63
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+20)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+18)
	ld r1, r0
	pop r0
	sub r0, r1
	pop r1
	st r0, (r1+20)
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+22)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1+22)
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1+24)
_L67cea91_63:
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+-4)
	pop r1
	st r0, (r1+18)
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+6)
	pop r1
	st r0, (r1)
	ld r0, (bp+6)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_64
	ld r0, 0
	jmp _L67cea91_65
_L67cea91_64:
	ld r0, 1
_L67cea91_65:
	cmp r0, 0
	jmpc eq, _L67cea91_66
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+6)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1+6)
_L67cea91_66:
	ld r0, (bp+6)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_67
	ld r0, 0
	jmp _L67cea91_68
_L67cea91_67:
	ld r0, 1
_L67cea91_68:
	cmp r0, 0
	jmpc eq, _L67cea91_69
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+8)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1+8)
_L67cea91_69:
	ld r0, (bp+6)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_70
	ld r0, 0
	jmp _L67cea91_71
_L67cea91_70:
	ld r0, 1
_L67cea91_71:
	cmp r0, 0
	jmpc eq, _L67cea91_72
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+10)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1+10)
_L67cea91_72:
	ld r0, (bp+6)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_73
	ld r0, 0
	jmp _L67cea91_74
_L67cea91_73:
	ld r0, 1
_L67cea91_74:
	cmp r0, 0
	jmpc eq, _L67cea91_75
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+-4)
	pop r1
	st r0, (r1+2)
_L67cea91_75:
	ld sp, bp
	pop bp
	ret
_f_atualiza_prio:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (bp+-2)
	ld r0, 4
	push r0
	ld r0, (_g_quantum_restante)
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (bp+-4)
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+26)
	push r0
	ld r0, (bp+-4)
	push r0
	ld r0, 1000
	ld r1, r0
	pop r0
	mul r0, r1
	push r0
	ld r0, 4
	ld r1, r0
	pop r0
	div r0, r1
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	div r0, r1
	pop r1
	st r0, (r1+26)
	ld sp, bp
	pop bp
	ret
_f_imprime_media:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, (bp+6)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_79
	ld r0, 0
	jmp _L67cea91_80
_L67cea91_79:
	ld r0, 1
_L67cea91_80:
	cmp r0, 0
	jmpc eq, _L67cea91_81
	ld r0, 0
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld sp, bp
	pop bp
	ret
_L67cea91_81:
	ld r0, (bp+4)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	mul r0, r1
	push r0
	ld r0, (bp+6)
	ld r1, r0
	pop r0
	div r0, r1
	st r0, (bp+-2)
	ld r0, (bp+-2)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	div r0, r1
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, 46
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld r0, (bp+-2)
	push r0
	ld r0, 10
	ld r1, r0
	pop r0
	ld r2, r0
	div r0, r1
	mul r0, r1
	sub r2, r0
	ld r0, r2
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld sp, bp
	pop bp
	ret
_f_so_relatorio:
	push bp
	ld bp, sp
	sub sp, 4
	call _f_le_tiques
	st r0, (bp+-4)
	ld r0, (_g_ocioso_ativo)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_90
	ld r0, 0
	jmp _L67cea91_91
_L67cea91_90:
	ld r0, 1
_L67cea91_91:
	cmp r0, 0
	jmpc eq, _L67cea91_92
	ld r0, (_g_ocioso_total)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, (_g_ocioso_desde)
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (_g_ocioso_total)
	ld r0, 0
	st r0, (_g_ocioso_ativo)
_L67cea91_92:
	ld r0, _str67cea91_21
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, 2
	push r0
	ld r0, _str67cea91_22
	push r0
	call _f_linha
	add sp, 4
	ld r0, 4
	push r0
	ld r0, _str67cea91_23
	push r0
	call _f_linha
	add sp, 4
	ld r0, (_g_ticks_por_fatia)
	push r0
	ld r0, _str67cea91_24
	push r0
	call _f_linha
	add sp, 4
	ld r0, (_g_proximo_pid)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	push r0
	ld r0, _str67cea91_25
	push r0
	call _f_linha
	add sp, 4
	ld r0, (bp+-4)
	push r0
	ld r0, _str67cea91_26
	push r0
	call _f_linha
	add sp, 4
	ld r0, (_g_ocioso_total)
	push r0
	ld r0, _str67cea91_27
	push r0
	call _f_linha
	add sp, 4
	ld r0, _g_ints
	push r0
	ld r0, 10
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, _str67cea91_28
	push r0
	call _f_linha
	add sp, 4
	call _f_le_cnt_console
	push r0
	ld r0, _str67cea91_29
	push r0
	call _f_linha
	add sp, 4
	ld r0, _g_ints
	push r0
	ld r0, 7
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, _str67cea91_30
	push r0
	call _f_linha
	add sp, 4
	ld r0, (_g_n_preempcoes)
	push r0
	ld r0, _str67cea91_31
	push r0
	call _f_linha
	add sp, 4
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_93:
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_proximo_pid)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_96
	ld r0, 0
	jmp _L67cea91_97
_L67cea91_96:
	ld r0, 1
_L67cea91_97:
	cmp r0, 0
	jmpc eq, _L67cea91_95
	ld r0, _str67cea91_32
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, (bp+-2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_33
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1)
	ld r1, r0
	pop r0
	sub r0, r1
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_34
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+4)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_35
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+22)
	push r0
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+20)
	push r0
	call _f_imprime_media
	add sp, 4
	ld r0, _str67cea91_36
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+6)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_37
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+12)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_38
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+8)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_39
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+14)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_40
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+10)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, _str67cea91_41
	push r0
	call _f_so_imprime
	add sp, 2
	ld r0, _g_est
	push r0
	ld r0, (bp+-2)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+16)
	push r0
	call _f_so_imprime_int
	add sp, 2
	ld r0, 10
	push r0
	call _f_escreve_caractere
	add sp, 2
_L67cea91_94:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_93
_L67cea91_95:
	ld sp, bp
	pop bp
	ret
_f_so_fim:
	push bp
	ld bp, sp
	call _f_so_relatorio
	call _f_so_halt
	ld sp, bp
	pop bp
	ret
_f_ocioso:
	push bp
	ld bp, sp
_L67cea91_101:
_L67cea91_102:
	jmp _L67cea91_101
_L67cea91_103:
	ld sp, bp
	pop bp
	ret
_f_instala_ocioso:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_109:
	ld r0, (bp+-2)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_112
	ld r0, 0
	jmp _L67cea91_113
_L67cea91_112:
	ld r0, 1
_L67cea91_113:
	cmp r0, 0
	jmpc eq, _L67cea91_111
	ld r0, (bp+4)
	push r0
	ld r0, (bp+-2)
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1)
_L67cea91_110:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_109
_L67cea91_111:
	ld r0, (bp+4)
	push r0
	ld r0, 6
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_pilha_ocioso
	push r0
	ld r0, 31
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, r1
	pop r1
	st r0, (r1)
	ld r0, (bp+4)
	push r0
	ld r0, 7
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _f_ocioso
	pop r1
	st r0, (r1)
	ld r0, (bp+4)
	push r0
	ld r0, 8
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1)
	ld sp, bp
	pop bp
	ret
_f_monta_processo:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, (bp+4)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	mul r0, r1
	st r0, (bp+-2)
	ld r0, 0
	st r0, (bp+-4)
_L67cea91_119:
	ld r0, (bp+-4)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_122
	ld r0, 0
	jmp _L67cea91_123
_L67cea91_122:
	ld r0, 1
_L67cea91_123:
	cmp r0, 0
	jmpc eq, _L67cea91_121
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1)
_L67cea91_120:
	ld r0, (bp+-4)
	push r0
	add r0, 1
	st r0, (bp+-4)
	pop r0
	jmp _L67cea91_119
_L67cea91_121:
	ld r0, _g_pilhas
	push r0
	ld r0, (bp+4)
	mul r0, 128
	pop r1
	add r1, r0
	ld r0, r1
	push r0
	ld r0, 63
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _f_fim_processo
	pop r1
	st r0, (r1)
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, 6
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_pilhas
	push r0
	ld r0, (bp+4)
	mul r0, 128
	pop r1
	add r1, r0
	ld r0, r1
	push r0
	ld r0, 63
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, r1
	pop r1
	st r0, (r1)
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, 7
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+6)
	pop r1
	st r0, (r1)
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1)
	ld sp, bp
	pop bp
	ret
_f_fila_entra:
	push bp
	ld bp, sp
	ld r0, _g_fila
	push r0
	ld r0, (_g_nf)
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+4)
	pop r1
	st r0, (r1)
	ld r0, (_g_nf)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (_g_nf)
	ld sp, bp
	pop bp
	ret
_f_fila_remove:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_137:
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_nf)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_140
	ld r0, 0
	jmp _L67cea91_141
_L67cea91_140:
	ld r0, 1
_L67cea91_141:
	cmp r0, 0
	jmpc eq, _L67cea91_139
	ld r0, _g_fila
	push r0
	ld r0, (bp+-2)
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, (bp+4)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_142
	ld r0, 0
	jmp _L67cea91_143
_L67cea91_142:
	ld r0, 1
_L67cea91_143:
	cmp r0, 0
	jmpc eq, _L67cea91_144
	ld r0, (bp+-2)
	st r0, (bp+-4)
_L67cea91_145:
	ld r0, (bp+-4)
	push r0
	ld r0, (_g_nf)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_148
	ld r0, 0
	jmp _L67cea91_149
_L67cea91_148:
	ld r0, 1
_L67cea91_149:
	cmp r0, 0
	jmpc eq, _L67cea91_147
	ld r0, _g_fila
	push r0
	ld r0, (bp+-4)
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_fila
	push r0
	ld r0, (bp+-4)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	pop r1
	st r0, (r1)
_L67cea91_146:
	ld r0, (bp+-4)
	push r0
	add r0, 1
	st r0, (bp+-4)
	pop r0
	jmp _L67cea91_145
_L67cea91_147:
	ld r0, (_g_nf)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (_g_nf)
	ld sp, bp
	pop bp
	ret
_L67cea91_144:
_L67cea91_138:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_137
_L67cea91_139:
	ld sp, bp
	pop bp
	ret
_f_so_cria:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, (_g_proximo_pid)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc gt, _L67cea91_161
	ld r0, 0
	jmp _L67cea91_162
_L67cea91_161:
	ld r0, 1
_L67cea91_162:
	cmp r0, 0
	jmpc eq, _L67cea91_163
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
_L67cea91_163:
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_164:
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_167
	ld r0, 0
	jmp _L67cea91_168
_L67cea91_167:
	ld r0, 1
_L67cea91_168:
	cmp r0, 0
	jmpc eq, _L67cea91_166
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_169
	ld r0, 0
	jmp _L67cea91_170
_L67cea91_169:
	ld r0, 1
_L67cea91_170:
	cmp r0, 0
	jmpc eq, _L67cea91_171
	ld r0, (bp+4)
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_monta_processo
	add sp, 4
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, (_g_proximo_pid)
	pop r1
	st r0, (r1+2)
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1+4)
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, 0
	pop r1
	st r0, (r1+6)
	ld r0, (_g_proximo_pid)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (bp+-4)
	ld r0, _g_est
	push r0
	ld r0, (bp+-4)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	call _f_le_tiques
	pop r1
	st r0, (r1)
	ld r0, _g_est
	push r0
	ld r0, (bp+-4)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, (bp+-4)
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1)
	pop r1
	st r0, (r1+18)
	ld r0, _g_est
	push r0
	ld r0, (bp+-4)
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, 500
	pop r1
	st r0, (r1+26)
	ld r0, (_g_proximo_pid)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (_g_proximo_pid)
	ld r0, 1
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_muda_estado
	add sp, 4
	ld r0, (bp+-2)
	push r0
	call _f_fila_entra
	add sp, 2
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	ld sp, bp
	pop bp
	ret
_L67cea91_171:
_L67cea91_165:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_164
_L67cea91_166:
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_busca_pid:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_184:
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_187
	ld r0, 0
	jmp _L67cea91_188
_L67cea91_187:
	ld r0, 1
_L67cea91_188:
	cmp r0, 0
	jmpc eq, _L67cea91_186
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_191
	ld r0, 0
	jmp _L67cea91_192
_L67cea91_191:
	ld r0, 1
_L67cea91_192:
	cmp r0, 0
	jmpc eq, _L67cea91_190
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, (bp+4)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_193
	ld r0, 0
	jmp _L67cea91_194
_L67cea91_193:
	ld r0, 1
_L67cea91_194:
	cmp r0, 0
	jmpc eq, _L67cea91_190
	ld r0, 1
	jmp _L67cea91_189
_L67cea91_190:
	ld r0, 0
_L67cea91_189:
	cmp r0, 0
	jmpc eq, _L67cea91_195
	ld r0, (bp+-2)
	ld sp, bp
	pop bp
	ret
_L67cea91_195:
_L67cea91_185:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_184
_L67cea91_186:
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_ha_vivos:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_204:
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_207
	ld r0, 0
	jmp _L67cea91_208
_L67cea91_207:
	ld r0, 1
_L67cea91_208:
	cmp r0, 0
	jmpc eq, _L67cea91_206
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_209
	ld r0, 0
	jmp _L67cea91_210
_L67cea91_209:
	ld r0, 1
_L67cea91_210:
	cmp r0, 0
	jmpc eq, _L67cea91_211
	ld r0, 1
	ld sp, bp
	pop bp
	ret
_L67cea91_211:
_L67cea91_205:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_204
_L67cea91_206:
	ld r0, 0
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_salva_quadro:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_220
	ld r0, 0
	jmp _L67cea91_221
_L67cea91_220:
	ld r0, 1
_L67cea91_221:
	cmp r0, 0
	jmpc eq, _L67cea91_222
	ld sp, bp
	pop bp
	ret
_L67cea91_222:
	ld r0, (_g_atual)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	mul r0, r1
	st r0, (bp+-2)
	ld r0, 0
	st r0, (bp+-4)
_L67cea91_223:
	ld r0, (bp+-4)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_226
	ld r0, 0
	jmp _L67cea91_227
_L67cea91_226:
	ld r0, 1
_L67cea91_227:
	cmp r0, 0
	jmpc eq, _L67cea91_225
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+4)
	push r0
	ld r0, (bp+-4)
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	pop r1
	st r0, (r1)
_L67cea91_224:
	ld r0, (bp+-4)
	push r0
	add r0, 1
	st r0, (bp+-4)
	pop r0
	jmp _L67cea91_223
_L67cea91_225:
	ld sp, bp
	pop bp
	ret
_f_restaura_quadro:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_236
	ld r0, 0
	jmp _L67cea91_237
_L67cea91_236:
	ld r0, 1
_L67cea91_237:
	cmp r0, 0
	jmpc eq, _L67cea91_238
	ld sp, bp
	pop bp
	ret
_L67cea91_238:
	ld r0, (_g_atual)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	mul r0, r1
	st r0, (bp+-2)
	ld r0, 0
	st r0, (bp+-4)
_L67cea91_239:
	ld r0, (bp+-4)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_242
	ld r0, 0
	jmp _L67cea91_243
_L67cea91_242:
	ld r0, 1
_L67cea91_243:
	cmp r0, 0
	jmpc eq, _L67cea91_241
	ld r0, (bp+4)
	push r0
	ld r0, (bp+-4)
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_quadros
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, (bp+-4)
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	pop r1
	st r0, (r1)
_L67cea91_240:
	ld r0, (bp+-4)
	push r0
	add r0, 1
	st r0, (bp+-4)
	pop r0
	jmp _L67cea91_239
_L67cea91_241:
	ld sp, bp
	pop bp
	ret
_f_prio_de:
	push bp
	ld bp, sp
	ld r0, _g_est
	push r0
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+26)
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_so_escalona:
	push bp
	ld bp, sp
	sub sp, 8
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ge, _L67cea91_275
	ld r0, 0
	jmp _L67cea91_276
_L67cea91_275:
	ld r0, 1
_L67cea91_276:
	cmp r0, 0
	jmpc eq, _L67cea91_274
	ld r0, _g_tabela
	push r0
	ld r0, (_g_atual)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_277
	ld r0, 0
	jmp _L67cea91_278
_L67cea91_277:
	ld r0, 1
_L67cea91_278:
	cmp r0, 0
	jmpc eq, _L67cea91_274
	ld r0, 1
	jmp _L67cea91_273
_L67cea91_274:
	ld r0, 0
_L67cea91_273:
	cmp r0, 0
	jmpc eq, _L67cea91_279
	ld sp, bp
	pop bp
	ret
_L67cea91_279:
	ld r0, 1
	xor r0, -1
	add r0, 1
	st r0, (_g_atual)
	ld r0, (_g_nf)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_280
	ld r0, 0
	jmp _L67cea91_281
_L67cea91_280:
	ld r0, 1
_L67cea91_281:
	cmp r0, 0
	jmpc eq, _L67cea91_282
	ld sp, bp
	pop bp
	ret
_L67cea91_282:
	ld r0, 0
	st r0, (bp+-4)
	ld r0, 2
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_283
	ld r0, 0
	jmp _L67cea91_284
_L67cea91_283:
	ld r0, 1
_L67cea91_284:
	cmp r0, 0
	jmpc eq, _L67cea91_285
	ld r0, 1
	st r0, (bp+-2)
_L67cea91_286:
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_nf)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_289
	ld r0, 0
	jmp _L67cea91_290
_L67cea91_289:
	ld r0, 1
_L67cea91_290:
	cmp r0, 0
	jmpc eq, _L67cea91_288
	ld r0, _g_fila
	push r0
	ld r0, (bp+-2)
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	call _f_prio_de
	add sp, 2
	push r0
	ld r0, _g_fila
	push r0
	ld r0, (bp+-4)
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	call _f_prio_de
	add sp, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_291
	ld r0, 0
	jmp _L67cea91_292
_L67cea91_291:
	ld r0, 1
_L67cea91_292:
	cmp r0, 0
	jmpc eq, _L67cea91_293
	ld r0, (bp+-2)
	st r0, (bp+-4)
_L67cea91_293:
_L67cea91_287:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_286
_L67cea91_288:
_L67cea91_285:
	ld r0, _g_fila
	push r0
	ld r0, (bp+-4)
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	st r0, (bp+-6)
	ld r0, (bp+-4)
	st r0, (bp+-2)
_L67cea91_294:
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_nf)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_297
	ld r0, 0
	jmp _L67cea91_298
_L67cea91_297:
	ld r0, 1
_L67cea91_298:
	cmp r0, 0
	jmpc eq, _L67cea91_296
	ld r0, _g_fila
	push r0
	ld r0, (bp+-2)
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_fila
	push r0
	ld r0, (bp+-2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	pop r1
	st r0, (r1)
_L67cea91_295:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_294
_L67cea91_296:
	ld r0, (_g_nf)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (_g_nf)
	ld r0, (_g_ocioso_ativo)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_299
	ld r0, 0
	jmp _L67cea91_300
_L67cea91_299:
	ld r0, 1
_L67cea91_300:
	cmp r0, 0
	jmpc eq, _L67cea91_301
	call _f_le_tiques
	st r0, (bp+-8)
	ld r0, (_g_ocioso_total)
	push r0
	ld r0, (bp+-8)
	ld r1, r0
	pop r0
	add r0, r1
	push r0
	ld r0, (_g_ocioso_desde)
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (_g_ocioso_total)
	ld r0, 0
	st r0, (_g_ocioso_ativo)
_L67cea91_301:
	ld r0, (bp+-6)
	st r0, (_g_atual)
	ld r0, 4
	st r0, (_g_quantum_restante)
	ld r0, 2
	push r0
	ld r0, (bp+-6)
	push r0
	call _f_muda_estado
	add sp, 4
	ld sp, bp
	pop bp
	ret
_f_desbloqueia:
	push bp
	ld bp, sp
	ld r0, _g_quadros
	push r0
	ld r0, (bp+4)
	push r0
	ld r0, 16
	ld r1, r0
	pop r0
	mul r0, r1
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+6)
	pop r1
	st r0, (r1)
	ld r0, 1
	push r0
	ld r0, (bp+4)
	push r0
	call _f_muda_estado
	add sp, 4
	ld r0, _g_est
	push r0
	ld r0, _g_tabela
	push r0
	ld r0, (bp+4)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, 1
	pop r1
	st r0, (r1+24)
	ld r0, (bp+4)
	push r0
	call _f_fila_entra
	add sp, 2
	ld sp, bp
	pop bp
	ret
_f_acorda_esperando:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_318:
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_321
	ld r0, 0
	jmp _L67cea91_322
_L67cea91_321:
	ld r0, 1
_L67cea91_322:
	cmp r0, 0
	jmpc eq, _L67cea91_320
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_327
	ld r0, 0
	jmp _L67cea91_328
_L67cea91_327:
	ld r0, 1
_L67cea91_328:
	cmp r0, 0
	jmpc eq, _L67cea91_326
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+4)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_329
	ld r0, 0
	jmp _L67cea91_330
_L67cea91_329:
	ld r0, 1
_L67cea91_330:
	cmp r0, 0
	jmpc eq, _L67cea91_326
	ld r0, 1
	jmp _L67cea91_325
_L67cea91_326:
	ld r0, 0
_L67cea91_325:
	cmp r0, 0
	jmpc eq, _L67cea91_324
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+6)
	push r0
	ld r0, (bp+4)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_331
	ld r0, 0
	jmp _L67cea91_332
_L67cea91_331:
	ld r0, 1
_L67cea91_332:
	cmp r0, 0
	jmpc eq, _L67cea91_324
	ld r0, 1
	jmp _L67cea91_323
_L67cea91_324:
	ld r0, 0
_L67cea91_323:
	cmp r0, 0
	jmpc eq, _L67cea91_333
	ld r0, 0
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_desbloqueia
	add sp, 4
_L67cea91_333:
_L67cea91_319:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_318
_L67cea91_320:
	ld sp, bp
	pop bp
	ret
_f_so_pendencias:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, 0
	st r0, (bp+-2)
_L67cea91_353:
	ld r0, (bp+-2)
	push r0
	ld r0, 8
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_356
	ld r0, 0
	jmp _L67cea91_357
_L67cea91_356:
	ld r0, 1
_L67cea91_357:
	cmp r0, 0
	jmpc eq, _L67cea91_355
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_358
	ld r0, 0
	jmp _L67cea91_359
_L67cea91_358:
	ld r0, 1
_L67cea91_359:
	cmp r0, 0
	jmpc eq, _L67cea91_360
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+4)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_361
	ld r0, 0
	jmp _L67cea91_362
_L67cea91_361:
	ld r0, 1
_L67cea91_362:
	cmp r0, 0
	jmpc eq, _L67cea91_363
	call _f_le_console
	st r0, (bp+-4)
	ld r0, (bp+-4)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ge, _L67cea91_364
	ld r0, 0
	jmp _L67cea91_365
_L67cea91_364:
	ld r0, 1
_L67cea91_365:
	cmp r0, 0
	jmpc eq, _L67cea91_366
	ld r0, (bp+-4)
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_desbloqueia
	add sp, 4
_L67cea91_366:
	jmp _L67cea91_367
_L67cea91_363:
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+4)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_368
	ld r0, 0
	jmp _L67cea91_369
_L67cea91_368:
	ld r0, 1
_L67cea91_369:
	cmp r0, 0
	jmpc eq, _L67cea91_370
	call _f_saida_pronta
	cmp r0, 0
	jmpc eq, _L67cea91_371
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+6)
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld r0, 0
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_desbloqueia
	add sp, 4
_L67cea91_371:
_L67cea91_370:
_L67cea91_367:
_L67cea91_360:
_L67cea91_354:
	ld r0, (bp+-2)
	push r0
	add r0, 1
	st r0, (bp+-2)
	pop r0
	jmp _L67cea91_353
_L67cea91_355:
	ld sp, bp
	pop bp
	ret
_f_so_troca:
	push bp
	ld bp, sp
	ld r0, (bp+6)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_382
	ld r0, 0
	jmp _L67cea91_383
_L67cea91_382:
	ld r0, 1
_L67cea91_383:
	cmp r0, 0
	jmpc eq, _L67cea91_384
	ld r0, (bp+4)
	push r0
	call _f_salva_quadro
	add sp, 2
_L67cea91_384:
	call _f_so_pendencias
	call _f_so_escalona
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_385
	ld r0, 0
	jmp _L67cea91_386
_L67cea91_385:
	ld r0, 1
_L67cea91_386:
	cmp r0, 0
	jmpc eq, _L67cea91_387
	call _f_ha_vivos
	cmp r0, 0
	jmpc eq, _L67cea91_388
	ld r0, (_g_ocioso_ativo)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_389
	ld r0, 0
	jmp _L67cea91_390
_L67cea91_389:
	ld r0, 1
_L67cea91_390:
	cmp r0, 0
	jmpc eq, _L67cea91_391
	ld r0, 1
	st r0, (_g_ocioso_ativo)
	call _f_le_tiques
	st r0, (_g_ocioso_desde)
_L67cea91_391:
	ld r0, (bp+4)
	push r0
	call _f_instala_ocioso
	add sp, 2
	ld r0, 0
	ld sp, bp
	pop bp
	ret
_L67cea91_388:
	call _f_so_fim
_L67cea91_387:
	ld r0, (bp+4)
	push r0
	call _f_restaura_quadro
	add sp, 2
	ld r0, (bp+4)
	push r0
	ld r0, 0
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_bloqueia:
	push bp
	ld bp, sp
	ld r0, (_g_atual)
	push r0
	call _f_atualiza_prio
	add sp, 2
	ld r0, 3
	push r0
	ld r0, (_g_atual)
	push r0
	call _f_muda_estado
	add sp, 4
	ld r0, _g_tabela
	push r0
	ld r0, (_g_atual)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+6)
	pop r1
	st r0, (r1+4)
	ld r0, _g_tabela
	push r0
	ld r0, (_g_atual)
	mul r0, 8
	pop r1
	add r1, r0
	push r1
	ld r0, (bp+8)
	pop r1
	st r0, (r1+6)
	ld r0, 0
	push r0
	ld r0, (bp+4)
	push r0
	call _f_so_troca
	add sp, 4
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_so_mata:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, (_g_atual)
	st r0, (bp+-2)
	ld r0, (bp+6)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_407
	ld r0, 0
	jmp _L67cea91_408
_L67cea91_407:
	ld r0, 1
_L67cea91_408:
	cmp r0, 0
	jmpc eq, _L67cea91_409
	ld r0, (bp+6)
	push r0
	call _f_busca_pid
	add sp, 2
	st r0, (bp+-2)
_L67cea91_409:
	ld r0, (bp+-2)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_410
	ld r0, 0
	jmp _L67cea91_411
_L67cea91_410:
	ld r0, 1
_L67cea91_411:
	cmp r0, 0
	jmpc eq, _L67cea91_412
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
_L67cea91_412:
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_413
	ld r0, 0
	jmp _L67cea91_414
_L67cea91_413:
	ld r0, 1
_L67cea91_414:
	cmp r0, 0
	jmpc eq, _L67cea91_415
	ld r0, (bp+-2)
	push r0
	call _f_fila_remove
	add sp, 2
_L67cea91_415:
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	call _f_acorda_esperando
	add sp, 2
	ld r0, 0
	push r0
	ld r0, (bp+-2)
	push r0
	call _f_muda_estado
	add sp, 4
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_416
	ld r0, 0
	jmp _L67cea91_417
_L67cea91_416:
	ld r0, 1
_L67cea91_417:
	cmp r0, 0
	jmpc eq, _L67cea91_418
	call _f_so_fim
_L67cea91_418:
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_atual)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_419
	ld r0, 0
	jmp _L67cea91_420
_L67cea91_419:
	ld r0, 1
_L67cea91_420:
	cmp r0, 0
	jmpc eq, _L67cea91_421
	ld r0, 0
	ld sp, bp
	pop bp
	ret
_L67cea91_421:
	ld r0, 1
	push r0
	ld r0, (bp+4)
	push r0
	call _f_so_troca
	add sp, 4
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_so_syscall:
	push bp
	ld bp, sp
	sub sp, 4
	ld r0, _g_ints
	push r0
	ld r0, 7
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_ints
	push r0
	ld r0, 7
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1)
	ld r0, (bp+6)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_448
	ld r0, 0
	jmp _L67cea91_449
_L67cea91_448:
	ld r0, 1
_L67cea91_449:
	cmp r0, 0
	jmpc eq, _L67cea91_450
	call _f_le_console
	st r0, (bp+-4)
	ld r0, (bp+-4)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ge, _L67cea91_451
	ld r0, 0
	jmp _L67cea91_452
_L67cea91_451:
	ld r0, 1
_L67cea91_452:
	cmp r0, 0
	jmpc eq, _L67cea91_453
	ld r0, (bp+-4)
	ld sp, bp
	pop bp
	ret
_L67cea91_453:
	ld r0, 0
	push r0
	ld r0, 1
	push r0
	ld r0, (bp+4)
	push r0
	call _f_bloqueia
	add sp, 6
	ld sp, bp
	pop bp
	ret
_L67cea91_450:
	ld r0, (bp+6)
	push r0
	ld r0, 2
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_454
	ld r0, 0
	jmp _L67cea91_455
_L67cea91_454:
	ld r0, 1
_L67cea91_455:
	cmp r0, 0
	jmpc eq, _L67cea91_456
	call _f_saida_pronta
	cmp r0, 0
	jmpc eq, _L67cea91_457
	ld r0, (bp+8)
	push r0
	call _f_escreve_caractere
	add sp, 2
	ld r0, 0
	ld sp, bp
	pop bp
	ret
_L67cea91_457:
	ld r0, (bp+8)
	push r0
	ld r0, 2
	push r0
	ld r0, (bp+4)
	push r0
	call _f_bloqueia
	add sp, 6
	ld sp, bp
	pop bp
	ret
_L67cea91_456:
	ld r0, (bp+6)
	push r0
	ld r0, 3
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_458
	ld r0, 0
	jmp _L67cea91_459
_L67cea91_458:
	ld r0, 1
_L67cea91_459:
	cmp r0, 0
	jmpc eq, _L67cea91_460
	ld r0, (bp+8)
	push r0
	call _f_so_cria
	add sp, 2
	ld sp, bp
	pop bp
	ret
_L67cea91_460:
	ld r0, (bp+6)
	push r0
	ld r0, 4
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_461
	ld r0, 0
	jmp _L67cea91_462
_L67cea91_461:
	ld r0, 1
_L67cea91_462:
	cmp r0, 0
	jmpc eq, _L67cea91_463
	ld r0, (bp+8)
	push r0
	ld r0, (bp+4)
	push r0
	call _f_so_mata
	add sp, 4
	ld sp, bp
	pop bp
	ret
_L67cea91_463:
	ld r0, (bp+6)
	push r0
	ld r0, 5
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_464
	ld r0, 0
	jmp _L67cea91_465
_L67cea91_464:
	ld r0, 1
_L67cea91_465:
	cmp r0, 0
	jmpc eq, _L67cea91_466
	ld r0, (bp+8)
	push r0
	call _f_busca_pid
	add sp, 2
	st r0, (bp+-2)
	ld r0, (bp+-2)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_469
	ld r0, 0
	jmp _L67cea91_470
_L67cea91_469:
	ld r0, 1
_L67cea91_470:
	cmp r0, 0
	jmpc ne, _L67cea91_468
	ld r0, (bp+-2)
	push r0
	ld r0, (_g_atual)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_471
	ld r0, 0
	jmp _L67cea91_472
_L67cea91_471:
	ld r0, 1
_L67cea91_472:
	cmp r0, 0
	jmpc ne, _L67cea91_468
	ld r0, 0
	jmp _L67cea91_467
_L67cea91_468:
	ld r0, 1
_L67cea91_467:
	cmp r0, 0
	jmpc eq, _L67cea91_473
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
_L67cea91_473:
	ld r0, (bp+8)
	push r0
	ld r0, 3
	push r0
	ld r0, (bp+4)
	push r0
	call _f_bloqueia
	add sp, 6
	ld sp, bp
	pop bp
	ret
_L67cea91_466:
	ld r0, 1
	xor r0, -1
	add r0, 1
	ld sp, bp
	pop bp
	ret
	ld sp, bp
	pop bp
	ret
_f_so_tick:
	push bp
	ld bp, sp
	sub sp, 2
	ld r0, _g_ints
	push r0
	ld r0, 10
	mul r0, 2
	pop r1
	add r1, r0
	push r1
	ld r0, _g_ints
	push r0
	ld r0, 10
	mul r0, 2
	pop r1
	add r1, r0
	ld r0, (r1)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1)
	call _f_so_pendencias
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc lt, _L67cea91_489
	ld r0, 0
	jmp _L67cea91_490
_L67cea91_489:
	ld r0, 1
_L67cea91_490:
	cmp r0, 0
	jmpc eq, _L67cea91_491
	call _f_so_escalona
	ld r0, (_g_atual)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ge, _L67cea91_492
	ld r0, 0
	jmp _L67cea91_493
_L67cea91_492:
	ld r0, 1
_L67cea91_493:
	cmp r0, 0
	jmpc eq, _L67cea91_494
	ld r0, (bp+4)
	push r0
	call _f_restaura_quadro
	add sp, 2
_L67cea91_494:
	ld sp, bp
	pop bp
	ret
_L67cea91_491:
	ld r0, (_g_quantum_restante)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	st r0, (_g_quantum_restante)
	ld r0, (_g_quantum_restante)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc gt, _L67cea91_495
	ld r0, 0
	jmp _L67cea91_496
_L67cea91_495:
	ld r0, 1
_L67cea91_496:
	cmp r0, 0
	jmpc eq, _L67cea91_497
	ld sp, bp
	pop bp
	ret
_L67cea91_497:
	ld r0, (_g_atual)
	push r0
	call _f_atualiza_prio
	add sp, 2
	ld r0, (_g_nf)
	push r0
	ld r0, 0
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc eq, _L67cea91_498
	ld r0, 0
	jmp _L67cea91_499
_L67cea91_498:
	ld r0, 1
_L67cea91_499:
	cmp r0, 0
	jmpc eq, _L67cea91_500
	ld r0, 4
	st r0, (_g_quantum_restante)
	ld sp, bp
	pop bp
	ret
_L67cea91_500:
	ld r0, (_g_atual)
	st r0, (bp+-2)
	ld r0, (bp+4)
	push r0
	call _f_salva_quadro
	add sp, 2
	ld r0, 1
	push r0
	ld r0, (_g_atual)
	push r0
	call _f_muda_estado
	add sp, 4
	ld r0, (_g_atual)
	push r0
	call _f_fila_entra
	add sp, 2
	call _f_so_escalona
	ld r0, (bp+4)
	push r0
	call _f_restaura_quadro
	add sp, 2
	ld r0, (_g_atual)
	push r0
	ld r0, (bp+-2)
	ld r1, r0
	pop r0
	cmp r0, r1
	jmpc ne, _L67cea91_501
	ld r0, 0
	jmp _L67cea91_502
_L67cea91_501:
	ld r0, 1
_L67cea91_502:
	cmp r0, 0
	jmpc eq, _L67cea91_503
	ld r0, (_g_n_preempcoes)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	st r0, (_g_n_preempcoes)
	ld r0, _g_est
	push r0
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	mul r0, 28
	pop r1
	add r1, r0
	push r1
	ld r0, _g_est
	push r0
	ld r0, _g_tabela
	push r0
	ld r0, (bp+-2)
	mul r0, 8
	pop r1
	add r1, r0
	ld r0, (r1+2)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	sub r0, r1
	mul r0, 28
	pop r1
	add r1, r0
	ld r0, (r1+4)
	push r0
	ld r0, 1
	ld r1, r0
	pop r0
	add r0, r1
	pop r1
	st r0, (r1+4)
_L67cea91_503:
	ld sp, bp
	pop bp
	ret
_f_so_inicia:
	push bp
	ld bp, sp
	ld r0, 1
	st r0, (_g_proximo_pid)
	ld r0, 1
	xor r0, -1
	add r0, 1
	st r0, (_g_atual)
	ld r0, 0
	st r0, (_g_nf)
	ld r0, _f_proc_init
	push r0
	call _f_so_cria
	add sp, 2
	call _f_so_escalona
	ld r0, (bp+4)
	push r0
	call _f_restaura_quadro
	add sp, 2
	ld sp, bp
	pop bp
	ret

.data
_g_tabela:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_est:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_quadros:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_pilhas:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_pilha_ocioso:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_atual:
	.db 0
	.db 0
_g_proximo_pid:
	.db 0
	.db 0
_g_fila:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_nf:
	.db 0
	.db 0
_g_quantum_restante:
	.db 0
	.db 0
_g_ticks_por_fatia:
	.dw 5000
_g_ints:
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
	.db 0
_g_n_preempcoes:
	.db 0
	.db 0
_g_ocioso_total:
	.db 0
	.db 0
_g_ocioso_ativo:
	.db 0
	.db 0
_g_ocioso_desde:
	.db 0
	.db 0

; ----- literais de string -----
_str67cea91_0:
	.db 10, 61, 61, 61, 61, 32, 82, 69, 76, 65, 84, 79, 82, 73, 79, 32, 61, 61, 61, 61, 10, 0
_str67cea91_1:
	.db 101, 115, 99, 97, 108, 111, 110, 97, 100, 111, 114, 32, 40, 49, 61, 82, 82, 44, 32, 50, 61, 80, 82, 73, 79, 41, 58, 32, 0
_str67cea91_2:
	.db 113, 117, 97, 110, 116, 117, 109, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_3:
	.db 105, 110, 115, 116, 114, 117, 99, 111, 101, 115, 32, 112, 111, 114, 32, 116, 105, 113, 117, 101, 58, 32, 0
_str67cea91_4:
	.db 112, 114, 111, 99, 101, 115, 115, 111, 115, 32, 99, 114, 105, 97, 100, 111, 115, 58, 32, 0
_str67cea91_5:
	.db 116, 101, 109, 112, 111, 32, 116, 111, 116, 97, 108, 32, 100, 101, 32, 101, 120, 101, 99, 117, 99, 97, 111, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_6:
	.db 116, 101, 109, 112, 111, 32, 111, 99, 105, 111, 115, 111, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_7:
	.db 105, 110, 116, 101, 114, 114, 117, 112, 99, 111, 101, 115, 32, 100, 101, 32, 114, 101, 108, 111, 103, 105, 111, 32, 40, 49, 48, 41, 58, 32, 0
_str67cea91_8:
	.db 105, 110, 116, 101, 114, 114, 117, 112, 99, 111, 101, 115, 32, 100, 101, 32, 99, 111, 110, 115, 111, 108, 101, 32, 40, 56, 41, 58, 32, 0
_str67cea91_9:
	.db 99, 104, 97, 109, 97, 100, 97, 115, 32, 100, 101, 32, 115, 105, 115, 116, 101, 109, 97, 44, 32, 116, 114, 97, 112, 32, 55, 58, 32, 0
_str67cea91_10:
	.db 112, 114, 101, 101, 109, 112, 99, 111, 101, 115, 58, 32, 0
_str67cea91_11:
	.db 45, 45, 32, 112, 105, 100, 32, 0
_str67cea91_12:
	.db 58, 32, 114, 101, 116, 111, 114, 110, 111, 61, 0
_str67cea91_13:
	.db 32, 112, 114, 101, 101, 109, 112, 99, 111, 101, 115, 61, 0
_str67cea91_14:
	.db 32, 114, 101, 115, 112, 111, 115, 116, 97, 95, 109, 101, 100, 105, 97, 61, 0
_str67cea91_15:
	.db 10, 32, 32, 32, 112, 114, 111, 110, 116, 111, 58, 32, 0
_str67cea91_16:
	.db 120, 47, 0
_str67cea91_17:
	.db 32, 32, 98, 108, 111, 113, 117, 101, 97, 100, 111, 58, 32, 0
_str67cea91_18:
	.db 120, 47, 0
_str67cea91_19:
	.db 32, 32, 101, 120, 101, 99, 117, 116, 97, 110, 100, 111, 58, 32, 0
_str67cea91_20:
	.db 120, 47, 0
_str67cea91_21:
	.db 10, 61, 61, 61, 61, 32, 82, 69, 76, 65, 84, 79, 82, 73, 79, 32, 61, 61, 61, 61, 10, 0
_str67cea91_22:
	.db 101, 115, 99, 97, 108, 111, 110, 97, 100, 111, 114, 32, 40, 49, 61, 82, 82, 44, 32, 50, 61, 80, 82, 73, 79, 41, 58, 32, 0
_str67cea91_23:
	.db 113, 117, 97, 110, 116, 117, 109, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_24:
	.db 105, 110, 115, 116, 114, 117, 99, 111, 101, 115, 32, 112, 111, 114, 32, 116, 105, 113, 117, 101, 58, 32, 0
_str67cea91_25:
	.db 112, 114, 111, 99, 101, 115, 115, 111, 115, 32, 99, 114, 105, 97, 100, 111, 115, 58, 32, 0
_str67cea91_26:
	.db 116, 101, 109, 112, 111, 32, 116, 111, 116, 97, 108, 32, 100, 101, 32, 101, 120, 101, 99, 117, 99, 97, 111, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_27:
	.db 116, 101, 109, 112, 111, 32, 111, 99, 105, 111, 115, 111, 32, 40, 116, 105, 113, 117, 101, 115, 41, 58, 32, 0
_str67cea91_28:
	.db 105, 110, 116, 101, 114, 114, 117, 112, 99, 111, 101, 115, 32, 100, 101, 32, 114, 101, 108, 111, 103, 105, 111, 32, 40, 49, 48, 41, 58, 32, 0
_str67cea91_29:
	.db 105, 110, 116, 101, 114, 114, 117, 112, 99, 111, 101, 115, 32, 100, 101, 32, 99, 111, 110, 115, 111, 108, 101, 32, 40, 56, 41, 58, 32, 0
_str67cea91_30:
	.db 99, 104, 97, 109, 97, 100, 97, 115, 32, 100, 101, 32, 115, 105, 115, 116, 101, 109, 97, 44, 32, 116, 114, 97, 112, 32, 55, 58, 32, 0
_str67cea91_31:
	.db 112, 114, 101, 101, 109, 112, 99, 111, 101, 115, 58, 32, 0
_str67cea91_32:
	.db 45, 45, 32, 112, 105, 100, 32, 0
_str67cea91_33:
	.db 58, 32, 114, 101, 116, 111, 114, 110, 111, 61, 0
_str67cea91_34:
	.db 32, 112, 114, 101, 101, 109, 112, 99, 111, 101, 115, 61, 0
_str67cea91_35:
	.db 32, 114, 101, 115, 112, 111, 115, 116, 97, 95, 109, 101, 100, 105, 97, 61, 0
_str67cea91_36:
	.db 10, 32, 32, 32, 112, 114, 111, 110, 116, 111, 58, 32, 0
_str67cea91_37:
	.db 120, 47, 0
_str67cea91_38:
	.db 32, 32, 98, 108, 111, 113, 117, 101, 97, 100, 111, 58, 32, 0
_str67cea91_39:
	.db 120, 47, 0
_str67cea91_40:
	.db 32, 32, 101, 120, 101, 99, 117, 116, 97, 110, 100, 111, 58, 32, 0
_str67cea91_41:
	.db 120, 47, 0
