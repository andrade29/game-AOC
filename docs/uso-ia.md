# Uso de inteligência artificial

Neste projeto, a inteligência artificial foi usada apenas como ferramenta de apoio.

## Como a IA foi usada

- **Validação de testes:** conferir se os resultados obtidos no MARS batiam com os resultados esperados (por exemplo, o dano pela matriz de vantagens e a defesa reduzindo o dano pela metade) e ajudar a organizar os três casos de teste.
- **Auxílio com procedimentos:** tirar dúvidas sobre como estruturar os procedimentos em MIPS (passagem de parâmetros em `$a0`/`$a1`, retorno em `$v0`, uso de `jal` e `jr $ra`) e sobre quando salvar o `$ra` na pilha.
- **Sugestões de melhoria:** apontar erros e possíveis melhorias no código, como a contagem de rodadas antes da validação da ação e um procedimento colado no meio de outro.

## Exemplo de uso

Ao implementar o `calcular_dano`, o MARS mostrou o erro *"fetch address not aligned on word boundary 0x00000001"*. Pedimos ajuda para entender a mensagem. A IA explicou que o procedimento tinha sido colado no meio do `validar_acao`, então o programa "caía" dentro dele sem `jal`, com a ação (o número 1) em `$a1` no lugar de um endereço. Movemos o procedimento para depois do `jr $ra` do `validar_acao` e o erro foi corrigido.

![alt text](image.png)

## Como verificamos

Toda sugestão foi testada no MARS antes de entrar no repositório:

- montagem (F3) e execução (F5) depois de cada alteração;
- execução passo a passo (F7), acompanhando os registradores e o Data Segment;
- repetição dos testes de `docs/testes.md` no modo Teste, que sempre sorteia os mesmos elementos.

