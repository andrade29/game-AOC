# arena elemental - CRIATON MIPS

.data 
titulo: .asciiz "=== ARENA ELEMENTAL ===\n" 
subtitulo: .asciiz "Fogo, Água, Terra e Natureza em batalha\n"
menu: .asciiz "\n[1] Atacar [2] Defender [3] Concentrar [0] Desistir\n"
msg_ataque: .asciiz " >>>>> Você atacou!\n"
msg_defesa: .asciiz ">>>>> Você defendeu!\n" 
msg_concentrar: .asciiz ">>>>> Você concentrou!\n"
msg_invalida: .asciiz ">>>>> Opção inválida! Tente novamente!\n"
msg_sair: .asciiz ">>>>> Fim de Jogo!\n" 
msg_rodada: .asciiz ">>>>> Rodada "
msg_rodada_fim: .asciiz " <<<<< \n"
msg_sem_energia: .asciiz ">>>>> Energia insuficiente! O ataque precisa de 15.\n"
jog1: .word 0, 100, 50, 0	# [elemnto, vida, energia, defesa]
jog2: .word 3, 100, 50, 0	# 0 fogo, 1 água, 2 terra, 3 natureza
txt_energia:  .asciiz "  Energia: "
txt_vez: .asciiz "\nVez do Jogador "
msg_vitoria: .asciiz "\n***** VITORIA DO JOGADOR "
msg_fim_vit: .asciiz " *****\n"
quebra_linha: .asciiz "\n"
txt_jogador: .asciiz "Jogador "
txt_vida: .asciiz " Vida: "
nome_fogo:     .asciiz "Fogo"
nome_agua:     .asciiz "Agua"
nome_terra:    .asciiz "Terra"
nome_natureza: .asciiz "Natureza"
nomes_elem:    .word nome_fogo, nome_agua, nome_terra, nome_natureza	# vetor de enderecos
txt_abre:      .asciiz " ("
txt_fecha:     .asciiz ")"

# matriz de dano e vantagens linha -> elemento que ataca / coluna -> elemento que defende

vantagem: .word   20,  10,  20,   30	# Fogo ataca
          .word   30,  20,  10,   20	# Agua ataca
          .word   20,  30,  20,   10	# Terra ataca
          .word   10,  20,  30,   20	# Natureza ataca

# ------------------------- SORTEIO (NOVO) -------------------------
txt_modo:       .asciiz "\nModo de jogo: [1] Normal (sorteio)  [2] Teste (sorteio sempre igual)\nModo: "
msg_modo_inv:   .asciiz ">>>>> Modo invalido! Digite 1 ou 2.\n"
msg_sorteio:    .asciiz "\nOs elementos foram sorteados!\n"

.text
.globl main

main: 

	li $v0, 4    		# O 4 é a função de imprimir STRING
	la $a0, titulo 		# $a0 é um registrador de argumento para o SYSCALL 
	syscall 
	
	li $v0, 4
	la $a0, subtitulo
	syscall 
	
	jal escolher_modo	# [1] normal ou [2] teste (semente fixa)
	jal sortear_elementos	# sorteia o elemento de cada jogador
	
	li $s0, 0 		# contador de rodadas comeca em 0 (so uma vez, fora do laco)
	li $s1, 0 		# registrador $s são usados para guardar valores a longo prazo e que não podem se perder // carregando o jogador 1
	
	
menu_loop: 
	
	jal mostrar_status 

#===============================================================================================================================#
				# decide a vez do jogador
				
	beq $s1, $zero, vez_j1 #condicional if do jogador 1
	
	la $s2, jog2		#vez do jogador 2
	la $s3, jog1		
	j vez_atual 
	
vez_j1:
	
	la $s2, jog1		#vez do jogador 1 agir
	la $s3, jog2

vez_atual:
	
	sw $zero, 12($s2) 	#o atributo de defesa acaba aqui
	li $v0, 4
	la $a0, txt_vez
	syscall
	addi $a0, $s1, 1	#reutilizamos $s1 para mostrar a vez de x jogador
	
	li $v0, 1
	syscall 
	
#===============================================================================================================================#


				#menu e desvios (jumps) 
				
				
	li $v0, 4 		#mostrar menu
	la $a0, menu 		#carregando o endereço de memória de menu no registrador de argumento a0 
	syscall 
	
	li $v0, 5 		# A função 5 lê um inteiro no registrador de função %v
	syscall 
	move $t0, $v0 		# A entrada do usuário passa para o registrador temporário t0 
	
	beq $t0, $zero, sair	# se o t0 for igual a zero, pulo para a flag de saída do programa
	
	move $a0, $s2		# parametro 1: endereco de quem age
	move $a1, $t0		# parametro 2: acao escolhida
	jal validar_acao	# $v0 = 1 valida, 0 invalida
	beqz $v0, menu_loop	# invalida: volta ao menu sem contar rodada e sem passar a vez
	
	addi $s0, $s0, 1  	#contador de rodadas
	
	li $v0, 4
	la $a0, msg_rodada	#primeira parte da mensagem de rodada
	syscall 
	
	li $v0, 1 
	move $a0, $s0 		#passa o número da rodada para que seja iterativo 
	syscall 
	
	li $v0, 4
	la $a0, msg_rodada_fim
	syscall  
	
	li $t1, 1
	beq $t0, $t1, atacar 	#se o t1 for igual a um, pulo para a flag de atacar...
	
	li $t1, 2 
	beq $t0, $t1, defender 	# " " " " 
	
	j concentrar		# se nao e 1 nem 2, so pode ser 3 (validar_acao ja descartou o resto)
	

atacar: 
	
	lw $t2, 8($s2)		# lendo da memória a energia do ATUAL JOGADOR e carregando no registrador
	
	addi $t2, $t2, -15 	# aqui o jogador perde energia por ataque
	sw $t2, 8($s2) 		# faz a gravação/atualização na memória
	
	move $a0, $s2		# parametro 1: quem ataca
	move $a1, $s3		# parametro 2: quem defende
	jal calcular_dano	# $v0 = dano pela matriz

	lw $t3, 4($s3)		# lendo da memória a vida do ALVO
	sub $t3, $t3, $v0	# alvo perde o dano calculado
	sw $t3, 4($s3)	
	
	li $v0, 4 
	la $a0, msg_ataque 	# a0 recebe o endereço de memória da string ' msg_ataque ' 
	syscall 
	
	blez $t3, vitoria 	# aqui verifica se a vida do alvo é <= 0, se for fim de jogo e VITÓRIA // BLEZ -> Branch if Less Than or equal to zero
	
	j trocar_vez
	
defender:

	li $t1, 1
	sw $t1, 12($s2)		# marca: quem age esta defendendo

	li $v0, 4
	la $a0, msg_defesa
	syscall

	j trocar_vez

concentrar: 

	lw $t2, 8($s2)		# carrega a energia da memória
	addi $t2, $t2, 20	#soma 20 de energia no JOGADOR ATUAL
	
	li $t1, 100
	ble $t2, $t1, conc_ok	# se energia carregada em $t2 for menor ou igual a $t1 ( <= 100 ) OK
	li $t2, 100		# senão, limito em 100
conc_ok:
	
	sw $t2, 8($s2)		#gravo a nova energia na memória
	
	li $v0, 4
	la $a0, msg_concentrar
	syscall
	
	j trocar_vez
	
trocar_vez:
	
	xori $s1, $s1, 1 	# 0 vira 1 e 1 vira 0
	j menu_loop
	
vitoria:
	
	li $v0, 4 
	la $a0, msg_vitoria 	#mensagem de vitória do jogador
	syscall
	
	addi $a0, $s1, 1 	# mostra quem estava na vez e venceu, mostra 1 ou 2 
	li $v0 , 1
	syscall
	
	li $v0, 4 
	la $a0, msg_fim_vit
	syscall
	
	li $v0, 10
	syscall
	
	
sair:

	li $v0, 4
	la $a0, msg_sair 
	syscall
	li $v0, 10 		# Função 10 para encerrar o programa
	syscall 
	
mostrar_jogador: 
	
	# $a0 -> endereço do jog1 ou jog2
	# $a1 -> número do jogador 1 ou 2 
	
	move $t3, $a0		# guarda o endereço do jogador
	move $t4, $a1		# guarda o número do jogador
	
	li $v0, 4
	la $a0, txt_jogador 
	syscall 
	
	li $v0, 1
	move $a0, $t4		# 1 ou 2 
	syscall 
	
#==========================================================================================#
		#mostrar elemento 
		
	li $v0, 4
	la $a0, txt_abre	
	syscall

	lw $t5, 0($t3)		# elemento do jogador (offset 0): 0 a 3
	li $t6, 4
	mul $t5, $t5, $t6	# elemento x 4 = deslocamento em bytes
	la $t6, nomes_elem	# inicio do vetor de enderecos
	add $t6, $t6, $t5	# anda ate a posicao do elemento
	lw $a0, 0($t6)		# $a0 = endereco da string com o nome
	li $v0, 4
	syscall			
#==========================================================================================#

	li $v0, 4
	la $a0, txt_fecha	
	syscall
	li $v0, 4
	la $a0, txt_vida 
	syscall
	
	lw $a0, 4($t3) 		# vida (endereço+4)
	li $v0, 1 
	syscall 
	
	li $v0, 4
	la $a0, txt_energia 
	syscall
	 
	lw $a0, 8($t3)		#enregia (endereço+8)
	li $v0, 1 
	syscall 
	
	li $v0, 4
	la $a0, quebra_linha
	syscall
	
	jr $ra 			#jump register ( volto para o endereço que está guardado em $RA ) 

mostrar_status: 
	
	addi $sp, $sp, -4 	#abrindo espaço na pilha 
	sw $ra, 0($sp) 		#guardando o endereço 
	
	li $v0, 4 
	la $a0, quebra_linha
	syscall
	
	la $a0, jog1
	li $a1, 1
	jal mostrar_jogador 	#mudo o $RA
	
	la $a0, jog2
	li $a1, 2 
	jal mostrar_jogador 
	
	lw $ra, 0 ($sp) 
	addi $sp, $sp, 4 	#devolve o espaço no vetor 
	jr $ra 			#menu loop
	
validar_acao:
	
	# $a0 -> endereço de quem age
	# $a1 -> ação escolhida 
	# $v0 = 1 válida, 0 inválida 
	
	move $t3, $a0 		# guarda o endereco: o $a0 vai ser usado no syscall
	
	blt $a1, $zero, opcao_ruim	# acao < 0: invalida
	li $t1, 3
	bgt $a1, $t1, opcao_ruim	# acao > 3: invalida
	
	li $t1, 1
	bne $a1, $t1, valida		# nao e ataque: nao precisa checar energia
	lw $t2, 8($t3)			# e ataque: le a energia de quem age
	li $t1, 15
	blt $t2, $t1, sem_energia_v	# energia < 15: invalida
	
valida:
	li $v0, 1			# retorno: valida
	jr $ra
	
opcao_ruim:
	li $v0, 4
	la $a0, msg_invalida
	syscall
	li $v0, 0			# retorno: invalida (depois do syscall, que tambem usa o $v0)
	jr $ra
	
sem_energia_v:
	li $v0, 4
	la $a0, msg_sem_energia
	syscall
	li $v0, 0			# retorno: invalida
	jr $ra

calcular_dano:
	
	# cálculo de dano da matriz 
	# $a0 -> quem ataca $a1 -> quem defende
	# $v0 = dano ( 10 , 20 , 30 )
	
	lw $t5, 0($a0) 			#elemento de quem ataca -> linha (offset 0 do vetor)
	lw $t6, 0($a1)			#quem defende = coluna
	
	li $t7, 4 
	mul $t8, $t5, $t7		# linha x 4
	add $t8, $t8, $t6		# Adiciona na coluna para ver o número da ' caixa no vetor ' ( 4 bytes )
	mul $t8, $t8, $t7		# caixa do vetor x 4 = deslocamento em bytes
	
	la $t9, vantagem		# endereço onde a matriz começa
	add $t9, $t9, $t8		# anda até a caixinha certa
	lw $v0, 0($t9) 			#lê o dano e devolve em $v0
	
	lw $t7, 12($a1)			# quem defende esta defendendo?
	beqz $t7, dano_pronto		# se nao (0), o dano fica como esta
	srl $v0, $v0, 1			# se sim, divide o dano por 2 // SRL -> Shift right logical ( empurra os bits para direita e divide por 2) 

dano_pronto:
	jr $ra
	
escolher_modo:


modo_de_novo:
	li $v0, 4
	la $a0, txt_modo
	syscall
	li $v0, 5		# le o modo
	syscall
	move $t0, $v0

	li $t1, 1
	beq $t0, $t1, modo_pronto	# 1: normal, nao precisa fazer nada
	li $t1, 2
	beq $t0, $t1, modo_teste	# 2: teste

	li $v0, 4		# qualquer outro numero: invalido
	la $a0, msg_modo_inv
	syscall
	j modo_de_novo

modo_teste:
	li $v0, 40		# syscall 40: define a semente do gerador
	li $a0, 0		# gerador numero 0
	li $a1, 42		# semente fixa
	syscall

modo_pronto:
	jr $ra


sortear_elementos:

	# sorteia o elemento (0 a 3) de cada jogador e grava no offset 0 do vetor

	li $v0, 42		# syscall 42: inteiro aleatorio em [0, $a1)
	li $a0, 0		# gerador numero 0
	li $a1, 4		# de 0 a 3
	syscall			# resultado volta em $a0
	la $t0, jog1
	sw $a0, 0($t0)		# elemento do jogador 1

	li $v0, 42
	li $a0, 0
	li $a1, 4
	syscall
	la $t0, jog2
	sw $a0, 0($t0)		# elemento do jogador 2

	li $v0, 4
	la $a0, msg_sorteio
	syscall
	jr $ra
