"""
Atualiza as issues do jogo Virgínia para o conceito Tower Defense (alho, cruz e vampiros).
Renomeia as issues 7 a 21, troca a linha "Pronto quando" e cria 2 issues novas.

Rode dentro da pasta do repositório:
    python renomear_issues.py --dry-run     # só mostra o que vai mudar
    python renomear_issues.py               # aplica

Pode rodar mais de uma vez sem problema.
"""
import json
import re
import subprocess
import sys

DRY = "--dry-run" in sys.argv
PROJETO = "1"
if "--project" in sys.argv:
    PROJETO = sys.argv[sys.argv.index("--project") + 1]

# numero: (titulo antigo, titulo novo, pronto quando)
MUDANCAS = {
    7:  ("Criar a cena principal e o jogador com movimento top-down",
         "Criar a cena principal com a grade de fileiras e o cursor de colocar defesas",
         "A grade aparece na tela e o cursor mostra em qual casa a defesa vai ser colocada."),
    8:  ("Adicionar câmera que segue o jogador",
         "Fixar a câmera com a casa de um lado e a rua do outro",
         "A cena inteira cabe na tela, com a casa de um lado e a rua do outro."),
    9:  ("Adicionar colisão com paredes e objetos",
         "Detectar o acerto do ataque no vampiro da mesma fileira",
         "O ataque de uma defesa só atinge vampiros da própria fileira."),
    10: ("Colocar sprite provisório e animação básica do jogador",
         "Colocar sprites provisórios de alho, cruz e vampiro",
         "Alho, cruz e vampiro aparecem na tela com um visual provisório."),
    11: ("Criar o algoritmo de geração do mapa (versão 1)",
         "Gerar o layout da noite (fileiras, obstáculos e pontos de nascimento)",
         "Uma função gera um layout diferente a cada chamada, sem sobrepor elementos."),
    12: ("Desenhar o mapa gerado no TileMap",
         "Desenhar a grade e o cenário gerado no TileMap",
         "O layout gerado aparece na tela com chão, fileiras e obstáculos."),
    13: ("Ligar áreas do mapa com portas ou passagens",
         "Criar as ondas de vampiros",
         "Os vampiros aparecem em ondas e a dificuldade sobe a cada onda."),
    14: ("Posicionar jogador e itens no mapa gerado",
         "Posicionar obstáculos e recursos no mapa gerado",
         "Obstáculos e recursos aparecem só em posições livres e válidas."),
    15: ("Gerar um mapa novo a cada partida",
         "Gerar uma noite nova a cada partida",
         "Reiniciar o jogo cria outro layout, e a mesma seed repete o mesmo layout."),
    16: ("Criar sistema de itens e inventário",
         "Criar a loja de defesas e o recurso para comprá-las",
         "O jogador junta recurso e gasta para colocar alho ou cruz na grade."),
    17: ("Criar vida do jogador e dano",
         "Criar a vida da casa",
         "O vampiro que chega ao fim da fileira tira vida da casa, e a partida acaba com vida zero."),
    18: ("Criar inimigo básico que persegue o jogador",
         "Criar o vampiro básico que anda pela fileira",
         "O vampiro anda até a casa e para ao encontrar uma defesa."),
    19: ("Implementar a mecânica principal com os itens do livro",
         "Implementar os efeitos das defesas do livro (alho, cruz e estaca)",
         "Pelo menos duas defesas têm efeitos diferentes contra os vampiros."),
    20: ("Definir condição de vitória e de derrota",
         "Definir vitória (sobreviver até o amanhecer) e derrota",
         "O jogo termina ao sobreviver até o amanhecer ou ao perder a casa, e mostra o resultado."),
    21: ("Criar o HUD (vida, itens e tempo)",
         "Criar o HUD com recurso, onda e hora da noite",
         "Recurso, onda e hora da noite aparecem na tela durante o jogo."),
}

# titulo, milestone, label, inicio, fim, horas, pronto quando
NOVAS = [
    ("Criar a evolução das defesas (upgrades)", "M3 Sobrevivência", "mecanica",
     "2026-12-05", "2026-12-05", 1.5,
     "O jogador melhora uma defesa (por exemplo, alho mais forte) gastando recurso, e a melhora tem efeito visível."),
    ("Criar eventos com personagens do livro (a esposa e o cachorro)", "M4 Tema, arte e polimento", "mecanica",
     "2026-12-06", "2026-12-06", 1.5,
     "Pelo menos um personagem do livro aparece em um momento da partida e muda alguma coisa no jogo."),
]


def gh(*args, entrada=None, check=True):
    cmd = ["gh", *args]
    if DRY:
        print("   $", " ".join(cmd[:6]), "...")
        return ""
    r = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", input=entrada)
    if r.returncode != 0:
        if check:
            print("ERRO:", " ".join(cmd[:6]), "\n", r.stderr)
            sys.exit(1)
        print("   AVISO:", (r.stderr or "").strip()[:200])
    return r.stdout.strip()


def gh_json(*args):
    out = gh(*args)
    return json.loads(out) if out else {}


def main():
    if DRY:
        print("== MODO TESTE (nada será alterado) ==\n")
    print("1/2 Renomeando issues 7 a 21")
    for n, (antigo, novo, pronto) in MUDANCAS.items():
        if DRY:
            print(f"  #{n}: {antigo}\n       -> {novo}")
            continue
        atual = gh_json("issue", "view", str(n), "--json", "title,body")
        if atual["title"] not in (antigo, novo):
            print(f"  #{n}: PULADO, o título atual é diferente do esperado: {atual['title']}")
            continue
        corpo = atual.get("body") or ""
        if re.search(r"\*\*Pronto quando:\*\*", corpo):
            corpo = re.sub(r"\*\*Pronto quando:\*\*.*", lambda m: f"**Pronto quando:** {pronto}", corpo)
        else:
            corpo = corpo.rstrip() + f"\n\n**Pronto quando:** {pronto}\n"
        gh("issue", "edit", str(n), "--title", novo, "--body-file", "-", entrada=corpo)
        print(f"  #{n}: {novo}")

    print("\n2/2 Criando as issues novas")
    owner = "dono" if DRY else gh("repo", "view", "--json", "owner", "-q", ".owner.login")
    existentes = {}
    if not DRY:
        for i in json.loads(gh("issue", "list", "--state", "all", "--limit", "300",
                               "--json", "title,url") or "[]"):
            existentes[i["title"]] = i["url"]
        proj_id = gh_json("project", "view", PROJETO, "--owner", owner, "--format", "json")["id"]
        campos = gh_json("project", "field-list", PROJETO, "--owner", owner, "--format", "json")["fields"]
        ids = {c["name"]: c["id"] for c in campos}
        if "Start date" not in ids or "Target date" not in ids:
            print("ERRO: o Project não tem os campos Start date e Target date.")
            sys.exit(1)
    else:
        proj_id, ids = "PROJ", {"Start date": "F1", "Target date": "F2"}

    for titulo, mile, label, ini, fim, horas, pronto in NOVAS:
        corpo = (f"**Estimativa:** {horas}h  \n**Período:** {ini[8:]}/{ini[5:7]} a {fim[8:]}/{fim[5:7]}\n\n"
                 f"**Pronto quando:** {pronto}\n")
        if titulo in existentes:
            print("  já existe:", titulo)
            url = existentes[titulo]
        else:
            print("  criando:", titulo)
            url = gh("issue", "create", "--title", titulo, "--body", corpo,
                     "--label", label, "--milestone", mile)
        item = "ITEM" if DRY else gh_json("project", "item-add", PROJETO, "--owner", owner,
                                          "--url", url, "--format", "json")["id"]
        gh("project", "item-edit", "--id", item, "--project-id", proj_id,
           "--field-id", ids["Start date"], "--date", ini)
        gh("project", "item-edit", "--id", item, "--project-id", proj_id,
           "--field-id", ids["Target date"], "--date", fim)

    print("\nPronto! Recarregue o Project para ver as mudanças.")


if __name__ == "__main__":
    main()
