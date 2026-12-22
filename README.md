# Grimoires Hub v5 (Grimoires Era, Roblox)

Autofarm em **um único arquivo Luau** para o [Grimoires Era](https://www.roblox.com/games/120299741604934) novo, lançado em outubro de 2026 (Place ID `120299741604934`). No jogo antigo de mesmo nome (Place ID `14115013144`) o farm não liga.

> **Status:** a v4 rodou no jogo e mandou dois relatórios (22/12/2026, PlaceVersion 2762): 150 cliques, 0 acertos. A tecla do slot saca e também guarda, e a v4 apertava duas vezes, então a arma voltava para as costas. O segundo relatório trouxe a gravação do ataque manual, com o pedido de ataque do jogo e o jeito de saber se a arma está na mão. A v5 usa os dois e **ainda não foi testada dentro do jogo**, só numa simulação feita por este projeto.

![HUD](docs/hud.png)

*Imagem montada fora do Roblox, a partir da interface do script. A fonte real no jogo é a Gotham.*

## Como usar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/src/GrimoiresHub.lua"))()
```

Também dá para copiar o arquivo [`src/GrimoiresHub.lua`](src/GrimoiresHub.lua) inteiro e colar no executor.

1. Em **Início > Como se mover**, escolha **Voar** ou **Andar**.
2. Em **Início > O que fazer**, escolha **Por nível** (missões repetíveis, melhor para XP) ou **Missão atual** (a história rastreada no jogo).
3. Aperte **INICIAR FARM** ou F6. Na primeira luta voando, se a posição em cima do mob não acertar bem, o hub testa outras por uns 30 segundos; é normal ele mudar de lugar.
4. O botão **–** minimiza para uma bolinha arrastável. Toque nela para reabrir.

| Tecla | O que faz |
|---|---|
| F6 | Liga e desliga o farm |
| Ctrl direito | Minimiza e reabre |
| End | Encerra o hub |

## O que ele faz

- **Por nível:** lê nas placas dos NPCs qual missão serve para o seu nível, vai até o NPC, aceita, mata os mobs, aperta **Repeat Quest** e troca de missão quando você sobe.
- **Missão atual:** segue a missão rastreada. Se ela cita um mob conhecido, vai direto até ele, a qualquer distância. Para conversar ou coletar, acha o objeto cujo nome aparece no texto ou que está na distância da bússola.
- **Diálogo e cenas:** aceita pela função do botão e, se não der, por clique ou tecla. Pula cenas com **CUT (SPACE)**. Nunca aperta Cancelar.
- **Proteger, defender e escoltar:** vai até a posição que o jogo informa, fala com quem começa a defesa e mata todo mob que chegar perto do protegido ou de você, até a etapa mudar.
- **Revide:** com o farm ligado e sem missão para fazer, bate em quem estiver em cima de você em vez de ficar parado.
- **Só mobs:** mata os mobs marcados, sem missão.
- **Ataque:** usa o slot 2 (grimório) e manda o mesmo pedido de ataque que o jogo manda no seu clique. Se ele não acertar em posição nenhuma, passa a clicar com o mouse. Conta um acerto quando a sua maestria sobe, porque ela sobe o mesmo número do seu dano. Assim o dano de outros jogadores não engana o hub.
- **Arma na mão:** só aperta a tecla do slot quando o personagem está sem o grimório na mão, então ela nunca guarda a arma.
- **Melhor posição:** voando, começa em cima do mob, olhando para baixo. Se acertar pelo menos uma vez por segundo, fica nela; senão testa do lado, colado em cima e em pé, e escolhe a que mais acerta. O resultado fica salvo e aparece na aba **Combate**.
- **Skills:** aperta Z, X, C e V logo que recarregam, olhando a barra de skills do jogo, e pula as trancadas pela maestria. E, B e G ficam desligadas no começo.
- **Segurança:** olha a vida do personagem e a barra **VIDA** da tela e usa a menor. Abaixo de 30% foge dos mobs e espera a vida voltar; se apanhar no descanso, foge de novo. Para depois de 4 mortes em 5 minutos e nunca ataca jogadores nem moradores.
- **Extras:** marcadores (ESP), códigos, baús perto do abate, anti-AFK e limite de tempo.

## Movimento e risco de ban

O padrão é **Andar**, com **Voar quando travar** ligado: se ficar preso, o hub passa por cima do obstáculo e volta a andar. Dá para desligar em **Início > Como se mover**. **Voar** atravessa paredes e é mais rápido, mas é o que mais chama a atenção de um anticheat. O jogo parece ter anticheat próprio: as listas de códigos trazem um `AntiCheatFixSorry`, da atualização 4. O hub não tenta burlar nada disso, e o risco de ban nunca é zero. Se o servidor puxar o personagem de volta várias vezes durante o voo, o hub volta para Andar e desliga essa opção.

## Rota

Lida das placas em cima dos NPCs (`Quest 60~69 / Bandit Elite x10`), PlaceVersion 2762. O hub lê as placas de novo toda vez que abre, então quantidade ou NPC novo entra sozinho.

| Nível | NPC | Mob | Quantidade |
|---|---|---|---|
| 1 a 9 | Bandit Hunter | Bandit | 7 |
| 10 a 19 | Road Warden | Bandit Scout | 8 |
| 16 | Bandit Chief Hunter | Bandit Chief (boss) | 1 |
| 20 a 29 | Caravan Guard | Bandit Brute | 8 |
| 26 | Village Elder | Rogue Mage (boss) | 1 |
| 30 a 39 | Apprentice Knight | Bandit Mage | 9 |
| 40 a 49 | Kikawa Guard | Bandit Veteran | 9 |
| 46 | Knight Recruiter | Bandit Warlord (boss) | 1 |
| 50 a 59 | Capital Patrol | Bandit Raider | 10 |
| 60 a 69 | Capital Gatekeeper | Bandit Elite | 10 |
| 70 a 89 | Farmer | Boar | 7 |
| 80 | Old Farmer | Boar Boss (boss) | 1 |
| 90 a 149 | Mage Warden | Corrupted Wizard | 7 |
| 150 a 269 | Outpost Captain | Orc | 7 |
| 200 | Veteran Captain | Orc King (boss) | 1 |

## O que já foi medido no jogo

- Mobs em `Workspace.Npcs` e NPCs de missão em `Workspace.NPCS.QuestGivers`, todos visíveis para o hub mesmo a milhares de studs.
- Nível no atributo `PlayerLevel` e em `leaderstats.Level`. O atributo `Level` (623) é outra coisa.
- 1 m da bússola = 1 stud.
- O golpe comum é `ReplicatedStorage.Rep_Core.Remotes.Combat.Attack:FireServer()`, sem argumentos.
- Com o grimório na mão, o personagem tem o atributo `GrimoireOut` e uma `Tool`; guardado, nenhum dos dois.
- O jogador tem `QuestAlvo` (posição da etapa rastreada), `QuestAlvoNome` (texto dela) e `EscortReady` (quem se protege e o raio).
- A barra Mastery (atributo `MagicMasteryXP`) sobe igual ao dano: 28 por M1 e cerca de 150 por skill, no nível 60.

## O que ainda falta medir

- Se o servidor aceita o pedido de ataque vindo do hub em cada posição em volta do mob. O relatório mostra os acertos de cada uma.
- O pedido das skills: na gravação só apareceu o golpe comum. Por enquanto elas saem pelas teclas. Para medir, use **Extras > Gravar meu ataque** e aperte Z e X durante os 12 segundos.
- Como a missão da carroça avança (`Steps`, `Goal 4`) e se ela falha quando você se afasta para recuperar vida.
- As telas de **atributos** e de **giro de grimório**. Distribuir pontos e girar sozinho ficaram de fora até elas serem conhecidas.

O texto copiado leva até 12 mil letras. O relatório inteiro fica em `GrimoiresHub/relatorio.txt`, na pasta do executor.

## Testes

```sh
sh tests/run.sh                # todos
sh tests/run.sh mission.luau   # só a missão rastreada
sh tests/run.sh dialog.luau    # só o diálogo e a luta por cima
sh tests/run.sh fight.luau     # só a luta e as missões com os nomes do relatório
# precisa do binário `luau` no PATH: https://github.com/luau-lang/luau/releases
```

A simulação cobre o ciclo de missões, a troca por nível, boss, voo, mortes, os três modos, códigos, relatório e a HUD. `mission.luau` monta a tela como no jogo em português, com a bússola, o NPC que só carrega de perto e o mob com nome traduzido. `dialog.luau` monta o diálogo com `2 CANCELAR` e `1 ACEITAR` e a missão da caravana inteira. `fight.luau` monta as pastas, placas e barras com os nomes do relatório: boss longe, vida só na barra da tela, posições que acertam mais ou menos, a tecla que saca e guarda a arma, o pedido de ataque, a defesa da carroça, outro jogador batendo no mesmo mob, cena no meio da luta e a gravação do ataque.
