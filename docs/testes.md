# Testes: Arena Elemental

## Como reproduzir

O jogo sorteia o elemento de cada jogador. Para que os testes saiam sempre iguais, todos usam o **modo Teste**:

1. Abra `src/mips1.asm` no MARS 4.5, monte com **F3** e execute com **F5**.
2. No painel Run I/O, na pergunta `Modo:`, digite **2** (Teste).

No modo Teste, o programa chama o syscall 40 com a semente fixa **42** antes do sorteio. O resultado é sempre:

- **Jogador 1:** Terra (elemento 2)
- **Jogador 2:** Fogo (elemento 0)
- Os dois começam com 100 de vida e 50 de energia.

Pela matriz de vantagens, Terra contra Fogo é um confronto neutro: **20 de dano** em cada ataque.

Em cada teste, as entradas são digitadas uma por linha, apertando Enter depois de cada uma.

---

## Teste 1: uso normal (ataque)

**Objetivo:** verificar que um ataque gasta energia de quem ataca e tira a vida do alvo de acordo com a matriz.

**Entradas:** `2` (modo Teste), `1` (Jogador 1 ataca), `0` (sair)

**Resultado esperado:**
- A rodada 1 é contada.
- Jogador 1 (Terra): energia de 50 para **35** (custo de 15).
- Jogador 2 (Fogo): vida de 100 para **80** (Terra contra Fogo = 20).
- Na opção 0, o programa mostra "Fim de Jogo!" e encerra.

---

## Teste 2: entrada inválida

**Objetivo:** verificar que uma opção fora do menu é recusada, sem passar a vez e sem contar rodada.

**Entradas:** `2` (modo Teste), `1` (Jogador 1 ataca), `7` (inválida), `-1` (inválida), `0` (sair)

**Resultado esperado:**
- Depois do ataque da rodada 1, é a vez do Jogador 2.
- Para `7` e para `-1`, aparece "Opção inválida! Tente novamente!".
- A vez **continua com o Jogador 2** nas duas tentativas.
- **Nenhuma rodada nova** é contada.
- Os valores de vida e energia não mudam.

---

## Teste 3: situação limite (energia insuficiente)

**Objetivo:** verificar o limite de energia: um ataque com menos de 15 de energia deve ser recusado, sem passar a vez e sem contar rodada.

**Entradas:** `2` (modo Teste), depois `1`, `3`, `1`, `3`, `1`, `3` (o Jogador 1 ataca três vezes e o Jogador 2 concentra), `1` (quarto ataque do Jogador 1), `0` (sair)

**Resultado esperado:**
- A energia do Jogador 1 cai de 50 para 35, 20 e **5**.
- No quarto ataque, com 5 de energia, aparece "Energia insuficiente! O ataque precisa de 15."
- A vez **continua com o Jogador 1** e a rodada **não** é contada (continua em 6).
- A energia continua em 5.

---

## Testes complementares

| Caso | Entradas | Esperado | Obtido |
| --- | --- | --- | --- |
| Defesa reduz o dano pela metade | `2`, `1`, `2`, `1`, `0` | O Jogador 2 defende; o segundo ataque causa 10 (metade de 20); vida do Jogador 2 = 100 − 20 − 10 = **70** | Vida do Jogador 2: 70 ✅ |
| Modo inválido | `9`, `2`, `0` | "Modo invalido! Digite 1 ou 2." e a pergunta se repete; com `2`, o sorteio acontece | Mensagem exibida e sorteio realizado ✅ |
| Sorteio repetível | `2`, `0` executado duas vezes | Os mesmos elementos nas duas execuções | Jogador 1 Terra e Jogador 2 Fogo nas duas ✅ |

---