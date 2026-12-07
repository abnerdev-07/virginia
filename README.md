# Virgínia

Jogo de defesa de torres feito em **Godot 4.7** (GDScript), inspirado no romance *Eu Sou a Lenda*, de Richard Matheson. Você segura a casa de Robert Neville durante quatro noites contra vampiros que atravessam a rua em fileiras.

Atividade Final, feita individualmente por **Abner Rafael Araújo Monteiro**, aluno de Sistemas de Informação da Universidade do Estado do Amazonas (UEA).

- **Site do projeto:** https://abnerdev-07.github.io/virginia/
- **Planejamento (GitHub Projects):** https://github.com/users/abnerdev-07/projects/1

## A ideia

No livro, Neville é o último homem vivo depois de uma praga que transformou o mundo em vampiros. De dia ele busca suprimentos, de noite ele se tranca em casa. O jogo se chama Virgínia por causa da esposa dele, cujo nome é o que ele mais escuta nas piores noites.

Em vez de controlar o Neville pela cidade, o jogador planeja a defesa da casa. Os vampiros entram pela direita da tela, atravessam a rua e chegam à varanda. Cada vampiro que chega tira vida da casa, e quando a vida acaba o jogo termina. Alho, cruz e estacas seguram os vampiros, mas custam **Suprimentos**, e os Suprimentos só aparecem em caixas que caem do céu e somem se ninguém clicar nelas a tempo.

## Como rodar

1. Baixe o projeto (botão **Code, Download ZIP**) ou clone o repositório.
2. Abra o **Godot 4.7** (versão padrão, sem .NET), clique em **Importar** e escolha o arquivo `project.godot`.
3. Aperte **F5** para jogar.

O jogo usa tela fixa de 1152x648 e escala para caber na janela.

## Como jogar

Escolha uma defesa na barra de cima, clique numa casa da grade para colocar e clique nas caixas que caem para juntar Suprimentos. Sobreviva até amanhecer para passar para a próxima noite.

| Tecla | Item | Custo | O que faz |
|---|---|---|---|
| 1 | Alho | 50 | Fere todos os vampiros da fileira ao mesmo tempo |
| 2 | Cruz | 75 | Fere e deixa o vampiro mais lento |
| 3 | Estaca | 75 | Dano alto em um vampiro |
| 4 | Estacas | 125 | Dano alto em até três vampiros |
| 5 | Cachorro | 100 | Gera 25 Suprimentos a cada 8 segundos (só pode ter um) |

Outras teclas: **Espaço** começa a noite, **R** recomeça o jogo. O mouse também escolhe a defesa, clicando nos cartões da barra.

Os vampiros que encontram uma defesa param e a atacam. A casa tem 100 de vida e perde 20 para cada vampiro que chega até ela.

## As quatro noites

| Noite | Nome | Fileiras abertas | Duração | Destaque |
|---|---|---|---|---|
| 1 | Eles chegam | 3 | 60 s | Ondas leves para aprender o jogo |
| 2 | O cheiro de alho | 3 | 70 s | Mais vampiros e mais rápidos |
| 3 | A voz de Virgínia | 4 | 80 s | Três ondas seguidas |
| 4 | O relógio parou | 5 | 90 s | Horda que repete a última onda sem parar |

Cada noite começa com uma tela de história. Na primeira vez que o jogo abre, aparece também um tutorial. O Neville sai de casa no começo da partida e o cachorro, quando comprado, entra pela porta e senta ao lado dele.

## Geração procedural do mapa

O requisito de geração procedural está no arquivo `gerador.gd`. A função `Gerador.gerar(semente, colunas, linhas, qtd_fileiras)` recebe uma **semente** e devolve só **dados**, sem desenhar nada. Quem desenha é o `main.gd`. O sorteio usa um `RandomNumberGenerator` com a semente fixada, então **a mesma semente sempre gera o mesmo mapa**.

A cada noite o mapa é gerado assim:

1. **Fileiras ativas:** sorteia quais das 5 fileiras recebem vampiros. A quantidade vem da configuração da noite (3, 3, 4 e 5).
2. **Obstáculos:** em cada fileira ativa, sorteia de 0 a 2 casas ocupadas, nunca na primeira nem na última coluna. O jogador não pode colocar defesa nelas.
3. **Pontos de suprimento:** entre as casas livres das fileiras ativas, escolhe de 4 a 6 pontos onde as caixas podem cair.

A semente de cada noite é a semente da partida somada ao número da noite, por isso as noites são diferentes entre si. O valor da semente aparece na tela durante o jogo, e é possível repetir uma partida fixando `SEMENTE_FIXA` no `main.gd`.

## Estrutura do projeto

```
virginia/
  main.tscn, main.gd    cena principal: grade, economia, ondas, noites, interface
  vampiro.tscn, .gd     o vampiro: andar, lentidão, vida e dano
  gerador.gd            geração procedural do mapa a partir de uma semente
  assets/               imagens (cenário, defesas, suprimentos, Neville, cachorro, vampiros, carros)
  docs/                 site do projeto (GitHub Pages) e documentos de design
  scripts/              scripts auxiliares usados para montar o GitHub Project
  project.godot         configuração do projeto Godot
```

## Organização do trabalho

O planejamento está no quadro do [GitHub Projects](https://github.com/users/abnerdev-07/projects/1), com tarefas (issues) separadas por sprints (milestones). Cada entrega está registrada nos commits do repositório, e os commits que concluem uma tarefa citam o número da issue.

## Créditos

A arte do cenário (rua, casa com varanda e tabuleiro), das defesas (alho, cruz, estacas) e das caixas de suprimentos foi feita pelo autor. Os demais gráficos vêm exclusivamente do itch.io e foram usados conforme a licença de cada autor.

| Uso no jogo | Autor e pack | Licença |
|---|---|---|
| Neville | [Szadi art., RPG Main Character](https://szadiart.itch.io/rpg-main-character) | Uso pessoal ou comercial, edição permitida |
| Cachorro | [ToffeeCraft, Dog Mega Bundle (grátis)](https://toffeecraft.itch.io/dog-mega-bundle) | Licença do autor, uso em jogos permitido |
| Jipe e carro da rua | [MinZinn, Free topdown vehicles in pixel art](https://minzinn.itch.io/pixelvehicles) | CC BY 4.0 |
| Vampiros | Pack de vampiros do itch.io | Licença incluída no pack |
| Casa, árvores e ambientação | Packs de cenário do itch.io | Licença incluída nos packs |

Livro de origem: *Eu Sou a Lenda* (*I Am Legend*), de Richard Matheson, 1954.