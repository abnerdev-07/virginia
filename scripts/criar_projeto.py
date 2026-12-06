"""
Cria labels, milestones, issues e o GitHub Project (com datas) do jogo Virgínia.

Como usar (dentro da pasta do repositório clonado, com o gh logado):
    gh auth refresh -s project          # só na primeira vez
    python criar_projeto.py --dry-run   # só mostra o que vai criar
    python criar_projeto.py             # cria de verdade

Se rodar de novo, ele não repete as issues (mesmo título), mas liga ao Project e põe as datas nas que já existem.
"""
import json
import subprocess
import sys

DRY = "--dry-run" in sys.argv
PROJETO_EXISTENTE = None
if "--project" in sys.argv:
    PROJETO_EXISTENTE = sys.argv[sys.argv.index("--project") + 1]

# ----------------------------------------------------------------------------
# Dados do plano. Datas: AAAA-MM-DD.  feito=True -> a issue já nasce fechada.
# ----------------------------------------------------------------------------
LABELS = [
    ("setup",    "1D76DB", "Preparação do projeto e ferramentas"),
    ("docs",     "0075CA", "Documentação e game design"),
    ("mapa",     "5319E7", "Geração e desenho do mapa"),
    ("mecanica", "D93F0B", "Mecânicas e jogabilidade"),
    ("arte-som", "FBCA04", "Assets, sons e visual"),
    ("entrega",  "0E8A16", "Build, site e entrega"),
    ("bug",      "B60205", "Algo não funciona como deveria"),
]

MILESTONES = [
    ("M0 Preparação e game design", "2026-11-29", "2026-11-30",
     "Repositório, Project, conceito do jogo e plano do mapa."),
    ("M1 Protótipo jogável",        "2026-12-01", "2026-12-01",
     "Jogador se movendo no cenário, com câmera e colisão."),
    ("M2 Geração de mapas",         "2026-12-02", "2026-12-03",
     "Mapa gerado automaticamente a cada partida."),
    ("M3 Sobrevivência",            "2026-12-04", "2026-12-05",
     "Itens, vida, inimigos, mecânica principal e HUD."),
    ("M4 Tema, arte e polimento",   "2026-12-06", "2026-12-06",
     "Assets, sons, menus, bugs e site do jogo."),
    ("M5 Entrega",                  "2026-12-07", "2026-12-07",
     "Build, README, conferência final e entrega até 23:59."),
]

# (título, milestone, label, início, fim, horas, "pronto quando", feito)
ISSUES = [
    # --- M0 -----------------------------------------------------------------
    ("Criar repositório e projeto Godot", "M0 Preparação e game design", "setup",
     "2026-11-24", "2026-11-24", 1,
     "O repositório virginia existe e o projeto Godot foi criado e enviado.", True),
    ("Criar estrutura de pastas e README inicial", "M0 Preparação e game design", "setup",
     "2026-11-29", "2026-11-29", 0.5,
     "Pastas scenes/, scripts/, assets/ e docs/ no repositório e README com o nome e o tema do jogo.", False),
    ("Criar o GitHub Project com visão Roadmap e campos de data", "M0 Preparação e game design", "setup",
     "2026-11-29", "2026-11-29", 1,
     "O Project está ligado ao repositório e a visão Roadmap mostra as issues com barras de data.", False),
    ("Definir o conceito do jogo e o escopo mínimo", "M0 Preparação e game design", "docs",
     "2026-11-29", "2026-11-30", 1.5,
     "docs/game-design.md com a mecânica principal, o que entra no jogo e o que fica de fora.", False),
    ("Definir como o mapa será gerado", "M0 Preparação e game design", "docs",
     "2026-11-30", "2026-11-30", 1,
     "docs/game-design.md descreve o tipo de mapa (casas, quarteirões ou salas) e o algoritmo escolhido.", False),
    ("Listar os assets necessários e onde achar no itch.io", "M0 Preparação e game design", "arte-som",
     "2026-11-30", "2026-11-30", 0.5,
     "Lista com o que o jogo precisa (jogador, inimigo, itens, tiles, sons) e links do itch.io com licença.", False),

    # --- M1 -----------------------------------------------------------------
    ("Criar a cena principal e o jogador com movimento top-down", "M1 Protótipo jogável", "mecanica",
     "2026-12-01", "2026-12-01", 1,
     "O jogador anda nas 8 direções com o teclado numa cena de teste.", False),
    ("Adicionar câmera que segue o jogador", "M1 Protótipo jogável", "mecanica",
     "2026-12-01", "2026-12-01", 0.5,
     "A câmera acompanha o jogador sem tremer nem sair do cenário.", False),
    ("Adicionar colisão com paredes e objetos", "M1 Protótipo jogável", "mecanica",
     "2026-12-01", "2026-12-01", 1,
     "O jogador não atravessa paredes nem obstáculos.", False),
    ("Colocar sprite provisório e animação básica do jogador", "M1 Protótipo jogável", "arte-som",
     "2026-12-01", "2026-12-01", 0.5,
     "O jogador tem um visual provisório e muda de animação ao andar e ao parar.", False),

    # --- M2 -----------------------------------------------------------------
    ("Criar o algoritmo de geração do mapa (versão 1)", "M2 Geração de mapas", "mapa",
     "2026-12-02", "2026-12-02", 2,
     "Uma função gera um mapa diferente a cada chamada, sem sobrepor áreas.", False),
    ("Desenhar o mapa gerado no TileMap", "M2 Geração de mapas", "mapa",
     "2026-12-02", "2026-12-02", 1,
     "O mapa gerado aparece na tela com chão e paredes.", False),
    ("Ligar áreas do mapa com portas ou passagens", "M2 Geração de mapas", "mapa",
     "2026-12-03", "2026-12-03", 1.5,
     "Todas as áreas geradas são alcançáveis pelo jogador.", False),
    ("Posicionar jogador e itens no mapa gerado", "M2 Geração de mapas", "mapa",
     "2026-12-03", "2026-12-03", 1,
     "O jogador nasce em um lugar válido e os itens aparecem em posições livres.", False),
    ("Gerar um mapa novo a cada partida", "M2 Geração de mapas", "mapa",
     "2026-12-03", "2026-12-03", 0.5,
     "Reiniciar o jogo cria outro mapa, e o mapa pode ser repetido com a mesma seed.", False),

    # --- M3 -----------------------------------------------------------------
    ("Criar sistema de itens e inventário", "M3 Sobrevivência", "mecanica",
     "2026-12-04", "2026-12-04", 1.5,
     "O jogador coleta itens do mapa e vê o que carrega.", False),
    ("Criar vida do jogador e dano", "M3 Sobrevivência", "mecanica",
     "2026-12-04", "2026-12-04", 0.5,
     "O jogador perde vida ao ser atacado e a partida acaba quando a vida chega a zero.", False),
    ("Criar inimigo básico que persegue o jogador", "M3 Sobrevivência", "mecanica",
     "2026-12-04", "2026-12-05", 1.5,
     "Um inimigo aparece, persegue o jogador e causa dano ao encostar.", False),
    ("Implementar a mecânica principal com os itens do livro", "M3 Sobrevivência", "mecanica",
     "2026-12-05", "2026-12-05", 2,
     "Pelo menos um item do livro tem efeito real no jogo contra os inimigos.", False),
    ("Definir condição de vitória e de derrota", "M3 Sobrevivência", "mecanica",
     "2026-12-05", "2026-12-05", 0.5,
     "O jogo termina ao vencer ou perder, e mostra o resultado.", False),
    ("Criar o HUD (vida, itens e tempo)", "M3 Sobrevivência", "mecanica",
     "2026-12-05", "2026-12-05", 0.5,
     "Vida, itens e tempo aparecem na tela durante o jogo.", False),

    # --- M4 -----------------------------------------------------------------
    ("Importar os assets do itch.io e anotar os créditos", "M4 Tema, arte e polimento", "arte-som",
     "2026-12-06", "2026-12-06", 1,
     "Os assets finais estão no jogo e o arquivo de créditos cita autor e link de cada um.", False),
    ("Adicionar sons e música", "M4 Tema, arte e polimento", "arte-som",
     "2026-12-06", "2026-12-06", 0.5,
     "O jogo tem música e sons de ação, com os créditos anotados.", False),
    ("Criar menu inicial e tela de fim de jogo", "M4 Tema, arte e polimento", "mecanica",
     "2026-12-06", "2026-12-06", 0.5,
     "O jogo abre num menu com Jogar e Sair, e mostra uma tela ao terminar.", False),
    ("Testar do início ao fim e corrigir bugs", "M4 Tema, arte e polimento", "bug",
     "2026-12-06", "2026-12-06", 1,
     "Uma partida completa roda sem travar e os bugs achados viraram issues ou foram corrigidos.", False),
    ("Criar o site do jogo", "M4 Tema, arte e polimento", "entrega",
     "2026-12-06", "2026-12-06", 1,
     "O site (GitHub Pages ou Google Sites) tem descrição, imagens e o link do jogo.", False),

    # --- M5 -----------------------------------------------------------------
    ("Exportar o jogo (build)", "M5 Entrega", "entrega",
     "2026-12-07", "2026-12-07", 1,
     "Existe um build que abre fora do Godot e está disponível para download no repositório ou no site.", False),
    ("Escrever o README final", "M5 Entrega", "docs",
     "2026-12-07", "2026-12-07", 0.5,
     "README com como jogar, controles, como rodar o projeto e os créditos dos assets.", False),
    ("Conferir commits, Project e entregar", "M5 Entrega", "entrega",
     "2026-12-07", "2026-12-07", 0.5,
     "O Project mostra tudo concluído, os commits estão no GitHub e o link foi entregue antes das 23:59.", False),
]


# ----------------------------------------------------------------------------
def gh(*args, check=True):
    cmd = ["gh", *args]
    if DRY:
        print("   $", " ".join(cmd))
        return ""
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
    if not check and r.returncode != 0:
        print("   AVISO (continuando):", " ".join(cmd[:4]), "->", (r.stderr or "").strip()[:200])
    if check and r.returncode != 0:
        print("ERRO:", " ".join(cmd), "\n", r.stderr)
        sys.exit(1)
    return r.stdout.strip()


def gh_json(*args):
    out = gh(*args)
    return json.loads(out) if out else {}


def main():
    if DRY:
        print("== MODO TESTE (nada será criado) ==\n")
        repo = "dono/virginia"
        owner, nome = repo.split("/")
    else:
        repo = gh("repo", "view", "--json", "nameWithOwner", "-q", ".nameWithOwner")
        owner, nome = repo.split("/")
    print(f"Repositório: {repo}")
    total_h = sum(i[5] for i in ISSUES if not i[7])
    print(f"{len(ISSUES)} issues, {total_h}h de trabalho pela frente\n")

    print("1/5 Labels")
    for nome_l, cor, desc in LABELS:
        gh("label", "create", nome_l, "--color", cor, "--description", desc, "--force")

    print("2/5 Milestones")
    existentes = set()
    if not DRY:
        for m in json.loads(gh("api", f"repos/{repo}/milestones?state=all&per_page=100") or "[]"):
            existentes.add(m["title"])
    for titulo, _ini, fim, desc in MILESTONES:
        if titulo in existentes:
            print("   já existe:", titulo)
            continue
        gh("api", f"repos/{repo}/milestones", "-f", f"title={titulo}",
           "-f", f"description={desc}", "-f", f"due_on={fim}T12:00:00Z")

    print("3/5 GitHub Project")
    if PROJETO_EXISTENTE:
        numero = PROJETO_EXISTENTE
    elif DRY:
        numero = "1"
        gh("project", "create", "--owner", owner, "--title", "Virgínia", "--format", "json")
    else:
        numero = str(gh_json("project", "create", "--owner", owner,
                             "--title", "Virgínia", "--format", "json")["number"])
    gh("project", "link", numero, "--owner", owner, "--repo", nome, check=False)
    for campo in ("Start date", "Target date"):
        gh("project", "field-create", numero, "--owner", owner,
           "--name", campo, "--data-type", "DATE", check=False)
    if DRY:
        proj_id, f_ini, f_fim = "PROJ", "F1", "F2"
    else:
        proj_id = gh_json("project", "view", numero, "--owner", owner, "--format", "json")["id"]
        campos = gh_json("project", "field-list", numero, "--owner", owner,
                         "--format", "json")["fields"]
        ids = {c["name"]: c["id"] for c in campos}
        faltam = [n for n in ("Start date", "Target date") if n not in ids]
        if faltam:
            print("ERRO: o Project não tem o(s) campo(s):", ", ".join(faltam))
            print("Crie à mão: no Project, clique no + ao lado das colunas, escolha Date e dê o nome exato.")
            print("Depois rode o script de novo com --project", numero)
            sys.exit(1)
        f_ini, f_fim = ids["Start date"], ids["Target date"]

    print("4/5 Issues e datas no Project")
    ja = {}
    if not DRY:
        for i in json.loads(gh("issue", "list", "--state", "all", "--limit", "300",
                               "--json", "title,url") or "[]"):
            ja[i["title"]] = i["url"]

    print("   (cada issue já recebe as datas no Project)")
    for titulo, mile, label, ini, fim, horas, pronto, feito in ISSUES:
        existe = titulo in ja
        print(f"  - {titulo}  [{ini} -> {fim}]" + ("  (já existia, só ligando ao Project)" if existe else ""))
        if existe:
            url = ja[titulo]
        else:
            corpo = (f"**Estimativa:** {horas}h  \n**Período:** {ini[8:]}/{ini[5:7]} a {fim[8:]}/{fim[5:7]}\n\n"
                     f"**Pronto quando:** {pronto}\n")
            url = gh("issue", "create", "--title", titulo, "--body", corpo,
                     "--label", label, "--milestone", mile)
        if DRY:
            item = "ITEM"
        else:
            item = gh_json("project", "item-add", numero, "--owner", owner,
                           "--url", url, "--format", "json")["id"]
        gh("project", "item-edit", "--id", item, "--project-id", proj_id,
           "--field-id", f_ini, "--date", ini)
        gh("project", "item-edit", "--id", item, "--project-id", proj_id,
           "--field-id", f_fim, "--date", fim)
        if feito and not existe:
            gh("issue", "close", url or "URL", "--reason", "completed")

    print("\nPronto! No Project, crie a visão Roadmap (veja o passo a passo).")


if __name__ == "__main__":
    main()
