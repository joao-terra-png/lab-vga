.text
.globl _start
_start:
    li   s0, 0x200          # inicio da tela
    li   s1, 0              # x = coluna (0 a 19)
    li   s2, 0              # y = linha  (0 a 14)
    li   s3, 1              # dx: +1 vai para a direita, -1 para a esquerda
    li   s4, 1              # dy: +1 desce, -1 sobe
    li   s5, 0x30           # cor (comeca vermelho)
    li   s6, 19             # ultima coluna
    li   s7, 14             # ultima linha

loop:
    # endereco = 0x200 + y*20 + x   (y*20 = y*16 + y*4, sem usar mul)
    slli t1, s2, 4
    slli t2, s2, 2
    add  t0, t1, t2
    add  t0, t0, s1
    add  t0, t0, s0
    sb   s5, 0(t0)          # pinta o quadrado
    jal  ra, espera
    sb   zero, 0(t0)        # apaga

    add  s1, s1, s3         # anda na horizontal
    add  s2, s2, s4         # anda na vertical

    beqz s1, bate_x         # chegou na borda esquerda?
    bne  s1, s6, testa_y    # nao chegou na direita? entao nao bateu
bate_x:
    sub  s3, zero, s3       # inverte a direcao horizontal
    jal  ra, troca_cor

testa_y:
    beqz s2, bate_y         # chegou no topo?
    bne  s2, s7, loop       # nao chegou no fundo? continua
bate_y:
    sub  s4, zero, s4       # inverte a direcao vertical
    jal  ra, troca_cor
    j    loop

troca_cor:                  # vermelho -> verde -> azul -> vermelho
    srli s5, s5, 2
    bnez s5, fim_cor
    li   s5, 0x30
fim_cor:
    ret

espera:
    li   t1, 300000         # menor = mais rapido
laco:
    addi t1, t1, -1
    bnez t1, laco
    ret

.data
tela: .space 300            # a tela comeca toda preta
