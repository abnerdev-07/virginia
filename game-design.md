# Virgínia: Game Design

Jogo de defesa por fileiras (estilo Plantas vs Zumbis) inspirado no livro *Eu Sou a Lenda*, de Richard Matheson. Feito em Godot, trabalho individual da Atividade Final.

## 1. Conceito

O jogador controla a defesa da casa de Robert Neville, o último homem vivo entre vampiros. Cada partida é uma sequência de noites. Durante a noite, os vampiros avançam pelas fileiras do terreno em direção à casa, e o jogador usa o que o livro mostra que funciona contra eles: alho, cruz e estaca. Sobreviver até o amanhecer vence a noite. Se um vampiro chegar à casa, a casa perde vida, e com vida zero a partida acaba.

O nome do jogo, Virgínia, é o da esposa de Neville no livro, e ela é a lembrança que move o personagem.

## 2. Mecânica principal

- O terreno é uma grade com várias fileiras. O jogador escolhe uma casa da grade com o cursor e coloca uma defesa nela.
- Cada defesa custa **Suprimentos** (a moeda do jogo, ver seção 4).
- Os vampiros nascem do lado da rua e andam pela fileira até encontrar uma defesa ou chegar à casa.
- Uma defesa só ataca vampiros da própria fileira.
- Defesas podem ser melhoradas gastando Suprimentos (upgrades).
- A noite termina quando o amanhecer chega com a casa de pé (vitória) ou quando a casa perde toda a vida (derrota).

## 3. Defesas e inimigos

**Defesas** (baseadas no livro):

| Defesa | Efeito | Ideia |
|---|---|---|
| Alho | Ataque contínuo de dano baixo na fileira | Defesa básica e barata |
| Cruz | Segura e afasta o vampiro por um tempo | Defesa de controle |
| Estaca | Dano alto em um vampiro por vez | Defesa forte e cara |

Cada defesa tem um upgrade que melhora o efeito (por exemplo, alho mais forte). Os valores exatos ficam para o balanceamento durante o desenvolvimento.

**Inimigos:**

- Vampiro básico: anda devagar pela fileira.
- Vampiro rápido ou resistente: aparece nas noites mais avançadas (a definir conforme o tempo).

## 4. Economia: Suprimentos

A moeda é **Suprimentos**, o que Neville junta para sobreviver (mantimentos, madeira, alho). É o equivalente ao sol de Plantas vs Zumbis.

- **Início da noite:** o jogador começa com uma quantia fixa para montar as primeiras defesas.
- **Suprimentos no terreno:** caixas de suprimentos aparecem em pontos do mapa durante a noite e somem depois de alguns segundos. O jogador clica para coletar. Os pontos onde elas aparecem fazem parte do mapa gerado proceduralmente.
- **Bônus por vampiro derrotado:** cada vampiro derrotado pode largar uma pequena quantia.
- **Defesa de apoio (opcional):** uma defesa que produz Suprimentos com o tempo, como o girassol do jogo original. Só entra se sobrar tempo.

Isso cria a decisão central do jogo: gastar agora em uma defesa ou guardar para uma melhor.

## 5. Geração procedural do mapa

A cada noite o jogo gera um layout novo. O algoritmo não desenha nada: ele só produz os dados do mapa (uma grade com o que existe em cada casa). Depois, outra parte do jogo desenha esses dados no TileMap.

### Seed

A geração começa por uma **seed**, um número que inicia o sorteio. A mesma seed gera sempre o mesmo mapa, e seeds diferentes geram mapas diferentes. Isso permite repetir um mapa para testar um bug. Em cada partida o jogo sorteia uma seed nova, e a seed pode ser mostrada na tela.

### O que muda de uma noite para outra

- número de fileiras usadas;
- posição dos obstáculos (carros abandonados, entulho), que bloqueiam casas da grade;
- fileiras em que os vampiros nascem;
- pontos onde as caixas de Suprimentos podem aparecer.

### Algoritmo

1. Receber uma seed (ou sortear uma) e iniciar o gerador de números aleatórios com ela.
2. Sortear o número de fileiras da noite, entre 3 e 5, sobre uma grade de 9 colunas.
3. Preencher a grade inteira com "vazio".
4. **Obstáculos:** em cada fileira, sortear de 0 a 2 obstáculos em colunas livres. Nunca na primeira coluna (a da casa) e nunca na última (a de nascimento), para o jogo não ficar impossível.
5. **Nascimento:** os vampiros nascem na última coluna. Em algumas noites, nem toda fileira recebe vampiros.
6. **Suprimentos:** sortear de 4 a 6 casas livres como pontos onde as caixas podem aparecer.
7. **Validação:** conferir que nenhuma fileira ficou totalmente bloqueada e que existem casas livres suficientes para colocar defesas. Se a conferência falhar, refazer o sorteio.
8. Devolver a grade.

### Regras que garantem que o mapa é jogável

- a coluna da casa e a coluna de nascimento nunca recebem obstáculos;
- toda fileira usada tem casas livres para defesas;
- a mesma seed sempre produz o mesmo mapa.

### Dificuldade

O mesmo algoritmo serve para todas as noites. O que muda é a dificuldade: mais fileiras, mais vampiros e menos tempo de preparação. A noite 4 (relógio parado) usa o nível mais alto.

## 6. Estrutura: as noites

O jogo não é infinito. Ele é dividido em noites, que funcionam como capítulos. Não é uma cópia dos capítulos do livro, mas segue a ideia de passagem de tempo e de perda de esperança do personagem.

| Noite | Ideia | Observações |
|---|---|---|
| 1 | Tutorial. Poucos vampiros, só alho disponível. | Ensina a grade e a economia. |
| 2 | Cruz liberada. Mais vampiros. | |
| 3 | Estaca liberada. A esposa aparece (ver seção 7). | |
| 4 | **Noite do relógio parado.** Uma horda enorme chega e o jogador tem pouco tempo para montar a defesa. | Inspirada no momento do livro em que o relógio de Neville para. |
| 5 | Última noite. O cachorro aparece (ver seção 7). Sobreviver até o amanhecer encerra o jogo. | |

O número e o conteúdo das noites podem mudar durante o desenvolvimento.

## 7. Personagens do livro

- **Virgínia (a esposa):** aparece em algum momento ao longo das noites, como um evento curto que muda algo na partida (a definir: um bônus, uma interrupção ou apenas uma cena).
- **O cachorro:** aparece em uma das noites finais e ajuda o jogador de alguma forma (a definir).

## 8. História

Robert Neville é o último homem vivo. Durante o dia ele junta suprimentos e prepara a casa. Durante a noite, os vampiros cercam tudo. Cada noite é uma chance de chegar ao amanhecer, e cada amanhecer custa um pouco mais de esperança. Em meio ao medo, restam as lembranças de Virgínia e a companhia improvável de um cachorro.

## 9. Escopo mínimo

O jogo é considerado entregável quando tem:

- grade com cursor e colocação de defesas;
- 3 defesas com efeitos diferentes;
- vampiro básico andando pela fileira e ondas de vampiros;
- economia de Suprimentos;
- vida da casa, vitória e derrota;
- HUD com Suprimentos, onda e hora da noite;
- geração de um layout novo a cada noite;
- ao menos 3 noites jogáveis.

## 10. Fora do escopo

- Mundo aberto e exploração livre.
- Multiplayer.
- Salvamento de progresso entre sessões.

## 11. Assets

Desenhados pelo autor ou baixados exclusivamente do itch.io, com a licença registrada na issue #6.

okkk