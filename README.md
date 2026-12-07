# Arena Elemental

Jogo de luta por turnos para dois jogadores, escrito em **Assembly MIPS** e executado no simulador **MARS**.
Projeto do **CRIATHON MIPS**, disciplina de Arquitetura e Organização de Computadores (Profa. Denise Stringhini, ICT Unifesp).

Cada jogador recebe, por sorteio, um ser de um dos quatro elementos: **Fogo, Água, Terra ou Natureza**.
A cada vez, o jogador escolhe atacar, defender ou concentrar energia.
O dano de cada ataque depende da combinação de elementos, consultada numa matriz de vantagens guardada na memória.
Vence quem zerar a vida do adversário.

---

## Integrantes

Caio Augusto Lopes de Andrade 150068

---

## Como executar

### Requisitos

- **Java** instalado (o MARS é um programa em Java).
- **MARS 4.5** (arquivo `Mars4_5.jar`), disponível em <https://github.com/dpetersanderson/MARS/releases>.

### Passo a passo

1. Abra o MARS.
2. Abra o arquivo principal: **`src/mips1.asm`**.
3. Monte o programa com **F3** (*Run → Assemble*). Deve aparecer *"Assemble: operation completed successfully"*.
4. Execute com **F5** (*Run → Go*).
5. Jogue pelo painel **Run I/O**, na parte de baixo da janela: digite o número da opção e aperte **Enter**.

### Configurações do MARS

Nenhuma configuração especial é necessária: o programa usa as opções padrão do MARS 4.5 e apenas um arquivo `.asm`.

---

## Como jogar

### 1. Modo de jogo

No início, o programa pergunta o modo:

| Tecla | Modo | O que acontece |
| --- | --- | --- |
| `1` | Normal | Os elementos são sorteados de forma diferente a cada partida |
| `2` | Teste | O sorteio usa uma semente fixa e sai **sempre igual** (para repetir os testes) |

Qualquer outro número é recusado, e a pergunta se repete.

### 2. Sorteio dos elementos

Depois do modo, o programa sorteia o elemento de cada jogador. Os dois podem receber o mesmo elemento.
O status de cada rodada mostra o elemento, a vida e a energia dos dois jogadores:

```
Jogador 1 (Terra) Vida: 100  Energia: 50
Jogador 2 (Fogo) Vida: 100  Energia: 50
```

### 3. Ações

Os jogadores agem em turnos alternados. Na sua vez, cada um escolhe:

| Tecla | Ação | Custo | Efeito |
| --- | --- | --- | --- |
| `1` | Atacar | 15 de energia | Causa dano ao adversário, conforme a tabela de vantagens |
| `2` | Defender | — | O próximo ataque recebido causa **metade** do dano. A defesa dura até a próxima vez do jogador |
| `3` | Concentrar | — | Recupera 20 de energia (máximo de 100) |
| `0` | Desistir | — | Encerra a partida |

Cada jogador começa com **100 de vida** e **50 de energia**.

### 4. Vantagens elementais

Os elementos formam um ciclo em que cada um vence o próximo:

```
Fogo → Natureza → Terra → Água → Fogo
```

Dano do ataque (linha = quem ataca, coluna = quem defende):

| Ataca ↓ / Defende → | Fogo | Água | Terra | Natureza |
| --- | --- | --- | --- | --- |
| **Fogo** | 20 | 10 | 20 | **30** |
| **Água** | **30** | 20 | 10 | 20 |
| **Terra** | 20 | **30** | 20 | 10 |
| **Natureza** | 10 | 20 | **30** | 20 |

- **30**: o atacante vence o elemento do defensor.
- **10**: o atacante perde para o elemento do defensor.
- **20**: confronto neutro ou elementos iguais.

### 5. Entradas inválidas

- Uma opção fora do menu (por exemplo, `7` ou `-1`) mostra uma mensagem de erro.
- Atacar com menos de 15 de energia mostra *"Energia insuficiente"*.

Nos dois casos, o mesmo jogador escolhe de novo: ele **não perde a vez** e a rodada **não é contada**.

### 6. Fim de jogo

- **Vitória:** quando a vida de um jogador chega a 0 ou menos, o programa mostra *"VITORIA DO JOGADOR N"* e encerra.
- **Desistência:** a opção `0` encerra a partida com *"Fim de Jogo!"*.

---

## Testes reproduzíveis

Para repetir os testes com os mesmos elementos, escolha o **modo 2 (Teste)**.
Com a semente fixa usada no código (42), o sorteio resulta sempre em:

- **Jogador 1:** Terra
- **Jogador 2:** Fogo

Os casos de teste documentados estão em [`docs/testes.md`](docs/testes.md).

---

## Organização do repositório

```
README.md               este arquivo
src/
  mips1.asm             arquivo principal do jogo
docs/
  ficha-tecnica.md      organização da lógica, estruturas de dados e procedimentos
  testes.md             três casos de teste reproduzíveis
  uso-ia.md             registro do uso de inteligência artificial
```

---

## Limitações conhecidas

- **Arenas não implementadas:** a ideia original incluía arenas elementais que mudam ao longo da partida e dão vantagens a cada elemento. Elas ficaram como próximo passo.
- **Defender não tem custo de energia:** nesta versão, só o ataque gasta energia.
- **Mesmo elemento para os dois:** o sorteio pode dar o mesmo elemento aos dois jogadores. Nesse caso, todos os ataques causam 20 de dano.
- **Sem limite de rodadas:** a partida só termina por vitória ou desistência.
- **Desistência sem vencedor declarado:** a opção `0` encerra o jogo, mas não anuncia quem venceu.

---

## Versão

**v1.0**: duelo por turnos com sorteio dos elementos, matriz de vantagens, defesa, concentração, validação de entradas e condição de vitória.

---

## Vídeo

Link do vídeo de apresentação: https://drive.google.com/drive/folders/1MRW7w9dXQEN8Th3rXwLcjBRh18z8yh8R?usp=drive_link
