# Ficha técnica: Arena Elemental

## Objetivo do programa

Arena Elemental é um jogo de luta por turnos para dois jogadores locais, feito em Assembly MIPS para o MARS 4.5.
No início, cada jogador recebe por sorteio um ser de um dos quatro elementos (Fogo, Água, Terra ou Natureza).
Na sua vez, o jogador escolhe atacar, defender ou concentrar energia.
O dano de cada ataque depende da combinação de elementos, consultada numa matriz de vantagens.
A partida termina quando a vida de um jogador chega a zero ou quando alguém desiste.

Arquivo principal: `src/mips1.asm`.

---

## Organização dos dados

Todos os dados ficam na seção `.data`.

### Vetores dos jogadores (`jog1` e `jog2`, linhas 15–16)

Cada jogador é um vetor de 4 palavras (`.word`, 4 bytes cada). O endereço do vetor é passado aos procedimentos, e cada campo é acessado por deslocamento:

| Deslocamento | Campo | Valor inicial | Significado |
| --- | --- | --- | --- |
| 0 | elemento | sorteado | 0 = Fogo, 1 = Água, 2 = Terra, 3 = Natureza |
| 4 | vida | 100 | Chega a 0 ou menos: derrota |
| 8 | energia | 50 | O ataque gasta 15; concentrar recupera 20 (máximo 100) |
| 12 | defesa | 0 | 1 = está defendendo (o próximo ataque recebido causa metade do dano) |

### Matriz de vantagens (`vantagem`, linhas 34–37)

Matriz 4×4 de palavras, guardada linha após linha. A linha é o elemento de quem ataca e a coluna, o elemento de quem defende. O valor é o dano:

| Ataca ↓ / Defende → | Fogo | Água | Terra | Natureza |
| --- | --- | --- | --- | --- |
| **Fogo** | 20 | 10 | 20 | 30 |
| **Água** | 30 | 20 | 10 | 20 |
| **Terra** | 20 | 30 | 20 | 10 |
| **Natureza** | 10 | 20 | 30 | 20 |

O endereço de uma casa é calculado em `calcular_dano`:

```
deslocamento = (linha × 4 + coluna) × 4
endereço     = vantagem + deslocamento
```

### Vetor de endereços dos nomes (`nomes_elem`, linha 28)

Vetor com os endereços das strings `"Fogo"`, `"Agua"`, `"Terra"` e `"Natureza"` (linhas 24–27), na ordem dos códigos dos elementos. Em `mostrar_jogador`, o elemento × 4 dá o deslocamento, e o `lw` traz o endereço do nome para `$a0`, que é impresso com o syscall 4.

### Strings (linhas 4–42)

Mensagens do jogo em `.asciiz`: título, menu, resultado de cada ação, erros de entrada, rodada, vitória e modo de jogo.

---

## Procedimentos

| Procedimento | Linhas | Parâmetros | Retorno | Função | Tipo |
| --- | --- | --- | --- | --- | --- |
| `mostrar_jogador` | 220–276 | `$a0` = endereço do jogador, `$a1` = número (1 ou 2) | — | Mostra elemento, vida e energia | Folha |
| `mostrar_status` | 278–297 | — | — | Chama `mostrar_jogador` para os dois jogadores | Não-folha (usa a pilha) |
| `validar_acao` | 299–333 | `$a0` = endereço de quem age, `$a1` = ação | `$v0` = 1 (válida) ou 0 (inválida) | Confere se a ação está entre 0 e 3 e se há energia para atacar; mostra a mensagem de erro | Folha |
| `calcular_dano` | 335–358 | `$a0` = endereço de quem ataca, `$a1` = endereço de quem defende | `$v0` = dano | Consulta a matriz e divide o dano por 2 se o defensor estiver defendendo | Folha |
| `escolher_modo` | 360–392 | — | — | Pergunta o modo (1 normal, 2 teste) e, no modo teste, fixa a semente do sorteio | Folha |
| `sortear_elementos` | 395–416 | — | — | Sorteia o elemento de cada jogador (syscall 42) e grava no deslocamento 0 | Folha |

---

## Registradores preservados e uso da pilha

### Registradores do programa principal

| Registrador | Uso | Duração |
| --- | --- | --- |
| `$s0` | Contador de rodadas | Toda a partida |
| `$s1` | Jogador da vez (0 = Jogador 1, 1 = Jogador 2) | Toda a partida |
| `$s2` | Endereço de quem age na vez | Uma vez |
| `$s3` | Endereço do alvo | Uma vez |
| `$t0` | Ação escolhida | Uma vez |

Os valores que precisam durar ficam em registradores `$s`. Nenhum procedimento altera `$s0`–`$s3`: todos usam apenas `$t`, `$a` e `$v`, então os valores do programa principal são preservados sem precisar salvá-los.

### Pilha

O `jal` grava o endereço de volta em `$ra`. Quando um procedimento chama outro, o segundo `jal` sobrescreve esse endereço. Por isso o `mostrar_status`, que chama o `mostrar_jogador` duas vezes, salva o `$ra` na pilha:

```
addi $sp, $sp, -4     # abre espaço (linha 280)
sw   $ra, 0($sp)      # guarda o endereço de volta (linha 281)
...                   # jal mostrar_jogador (duas vezes)
lw   $ra, 0($sp)      # recupera (linha 295)
addi $sp, $sp, 4      # devolve o espaço (linha 296)
jr   $ra              # volta para o menu_loop (linha 297)
```

---

## Onde estão os requisitos técnicos

| Requisito | Onde aparece |
| --- | --- |
| Entradas do usuário | Leitura da ação com syscall 5 (linhas 103–105); leitura do modo em `escolher_modo` |
| Saídas na tela | Syscalls 4 e 1 em `mostrar_jogador` (220–276), mensagens das ações e da rodada (114–126, 152–154, 165–167, 183–185) |
| Decisões | Vez do jogador (71); sair (107); ação inválida (112); desvio para cada ação (128–134); vitória (156); limite de energia (177); testes do `validar_acao` (307–315); defesa no `calcular_dano` (354) |
| Repetições | Laço principal `menu_loop` (64), que volta pelo `trocar_vez` (192) ou pelo `beqz` (112); laço do modo em `escolher_modo` (`j modo_de_novo`) |
| Vetor, matriz e string | Vetores `jog1`/`jog2` (15–16), vetor `nomes_elem` (28), matriz `vantagem` (34–37), strings (4–42) |
| Pelo menos três procedimentos | Seis procedimentos (tabela acima) |
| Parâmetros e retorno | Chamada do `validar_acao` (109–112) e do `calcular_dano` (144–146), com retorno em `$v0` |
| Uso justificado da pilha | `mostrar_status` (280–281 e 295–297) |
| Tratamento de entradas inválidas | `validar_acao` (307–333): opção fora de 0 a 3 e ataque sem energia; `escolher_modo`: modo diferente de 1 e 2 |
| Encerramento claro | Opção 0 → `sair` (212–218); vida do alvo ≤ 0 → `vitoria` (194–209) |
| Ações relacionadas | O dano depende do elemento de quem ataca e de quem defende, e da defesa do alvo; o ataque depende da energia |
| Estado que muda | Vida, energia e defesa de cada jogador, contador de rodadas e vez |
| Testes repetíveis com aleatoriedade | Modo Teste: syscall 40 com semente 42 antes do sorteio |

---

## Contagem de instruções úteis

**219 instruções úteis**, contando cada linha de instrução da seção `.text` e excluindo comentários, linhas em branco, rótulos sozinhos e diretivas. Pseudo-instruções do MARS (como `li`, `la`, `move`, `blt`, `bgt`, `ble`) contam como uma linha cada.

---

## Limitações conhecidas

- **Arenas não implementadas:** a proposta original tinha arenas elementais que mudariam as vantagens ao longo da partida. Ficaram como próximo passo.
- **Defender não tem custo de energia:** só o ataque gasta energia.
- **Mesmo elemento para os dois jogadores:** o sorteio pode repetir o elemento; nesse caso, todos os ataques causam 20.
- **Sem limite de rodadas:** a partida só termina por vitória ou desistência.
- **Desistência sem vencedor declarado:** a opção 0 encerra o jogo sem anunciar quem venceu.
- **Ação em `$t0` depois de uma chamada:** funciona, mas não segue a convenção (ver "Registradores preservados").

---
