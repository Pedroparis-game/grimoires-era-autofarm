# Grimoires Hub v3 (Grimoires Era, Roblox)

Autofarm em **um único arquivo Luau** para o [Grimoires Era](https://www.roblox.com/games/120299741604934) novo, lançado em outubro de 2026 (Place ID `120299741604934`). No jogo antigo de mesmo nome (Place ID `14115013144`) o farm não liga.

> **Status:** visto no jogo com a v2: a HUD abre, o hub luta com os Batedores Bandidos, o M1 e as skills Z e X tiram vida e o contador sobe (0/6 até 3/6 no vídeo). A v2 travava no botão **ACEITAR** do diálogo e, voando por cima do mob, errava parte dos golpes. A v3 mexe nesses dois pontos e **ainda não foi testada dentro do jogo**, só numa simulação feita por este projeto.

![HUD](docs/hud.png)

*Imagem montada fora do Roblox, a partir da interface do script. A fonte real no jogo é a Gotham.*

## Como usar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/src/GrimoiresHub.lua"))()
```

Também dá para copiar o arquivo [`src/GrimoiresHub.lua`](src/GrimoiresHub.lua) inteiro e colar no executor.

1. No jogo, deixe uma missão rastreada (o marcador `Mission 1452m` aparece na bússola).
2. Em **Início > O que fazer**, escolha **Missão atual** e aperte **INICIAR FARM** ou F6.
3. Para o modo **Por nível**, passe uma vez perto do NPC do seu nível se o ponto dele não estiver verde em **Missões > Rota por nível**.
4. O botão **–** minimiza para uma bolinha arrastável. Toque nela para reabrir.

| Tecla | O que faz |
|---|---|
| F6 | Liga e desliga o farm |
| Ctrl direito | Minimiza e reabre |
| End | Encerra o hub |

## O que ele faz

- **Por nível:** pega a melhor missão para o seu nível, vai até os mobs, mata, aperta **Repeat Quest** e troca de missão quando você sobe de nível.
- **Missão atual:** segue a missão rastreada, em português ou inglês. Vai até o marcador da bússola, conversa com o NPC e mata os mobs. Se o nome do mob estiver traduzido, testa os que estão no local e grava qual deles faz o contador subir. Etapas de coletar ou investigar só têm o básico: ir até lá e usar o botão de interagir.
- **Diálogo:** reconhece os botões mesmo com o número do atalho (`1 ACEITAR`). Confere se o botão sumiu e, se não, tenta de outro jeito: clique, tecla do número e função do botão. Nunca aperta Cancelar.
- **Só mobs:** mata os mobs marcados, sem missão.
- **Ataque:** clica com o M1 e troca de método sozinho se não sair dano (clique, tecla 1, tecla 2, arma da mochila, botão Attack). O que funcionar fica salvo.
- **Voando por cima:** vira o corpo inteiro para o mob, olhando para baixo. Se ficar 2,5 s sem tirar vida, desce 1 stud, até 3.
- **Skills:** aperta Z, X, C e V durante a luta. E, B e G ficam desligadas no começo.
- **Segurança:** descansa com vida baixa, para depois de 4 mortes em 5 minutos e nunca ataca jogadores.
- **Extras:** marcadores (ESP), códigos, baús perto do abate, anti-AFK e limite de tempo.

## Movimento e risco de ban

O padrão é **Andar**, com **Voar quando travar** ligado: se ficar preso, o hub passa por cima do obstáculo e volta a andar. Dá para desligar em **Início > Como se mover**. **Voar** atravessa paredes e é mais rápido, mas é o que mais chama a atenção de um anticheat. O jogo parece ter anticheat próprio: as listas de códigos trazem um `AntiCheatFixSorry`, da atualização 4. O hub não tenta burlar nada disso, e o risco de ban nunca é zero. Se o servidor puxar o personagem de volta várias vezes durante o voo, o hub volta para Andar e desliga essa opção.

## Como ele acha a missão

O jogo mostra só a distância até o objetivo, não a posição. O hub anda alguns studs em duas direções, vê para que lado o número cai, calcula a direção e segue por ali, corrigindo a cada trecho. Isso funciona em qualquer escala de metros por stud. Se o jogo guardar um ponto com o nome do NPC, ele vai direto.

## Rota

Níveis, NPCs e quantidades vêm de [grimoires-era.wiki](https://grimoires-era.wiki/side-quests-and-jobs/) e [grimoireseras.wiki](https://grimoireseras.wiki/guides/side-quests-and-jobs/), consultados em 21/12/2026. **Não foram medidos no jogo.**

| Nível | NPC | Mob | Quantidade |
|---|---|---|---|
| 1 | Bandit Hunter | Bandit | 5 |
| 10 | Road Warden | Bandit Scout | 6 |
| 16 | Bandit Chief Hunter | Bandit Chief (boss) | 1 |
| 20 | Caravan Guard | Bandit Brute ou Brutal Bandit | 6 |
| 26 | Village Elder | Rogue Mage (boss) | 1 |
| 30 | Grimoire Guardian | Grimoire Thief (boss) | 1 |
| 40 | Kikawa Guard | Bandit Veteran | 7 |
| 46 | Knight Recruiter | Bandit Warlord (boss) | 1 |
| 50 | Capital Patrol | Bandit Raider | 8 |
| 60 | Capital Gatekeeper | Bandit Elite | 8 |
| 70 | Farmer | Boar | 5 |
| 80 | Old Farmer | Boar Boss (boss) | 1 |
| 110 | Ward Keeper | Corrupted Wizard | 6, fora do automático: também pede 4 Iron Ore |
| 150 | Outpost Captain | Orc | não informado |
| 200 | Veteran Captain | Orc King (boss) | 1 |
| 480 | Frontier Guard | Corrupt Nobleman | 7 |
| 620 | Mine Foreman | Earth Knight Captain (boss) | 1 |

## O que ainda falta medir no jogo

- Os nomes reais dos NPCs, dos mobs e dos botões do diálogo.
- As tabelas de missão e os pedidos que o próprio jogo usa. Com eles o hub não precisaria ler a tela. O relatório lista os módulos e o conteúdo dos que já estiverem carregados.
- As etapas da missão depois de aceitar (caravana e condutor).
- Por qual dos três jeitos o jogo aceita o botão do diálogo. O relatório mostra o que funcionou.
- As telas de **atributos** e de **giro de grimório**. Distribuir pontos e girar sozinho ficaram de fora até elas serem conhecidas.

Para mandar esses dados, fique perto de um NPC com o diálogo aberto e aperte **Extras > Copiar relatório**. Ele também é salvo em `GrimoiresHub/relatorio.txt`.

## Testes

```sh
sh tests/run.sh                # todos
sh tests/run.sh mission.luau   # só a missão rastreada
sh tests/run.sh dialog.luau    # só o diálogo e a luta por cima
# precisa do binário `luau` no PATH: https://github.com/luau-lang/luau/releases
```

A simulação cobre o ciclo de missões, a troca por nível, boss, voo, mortes, os três modos, códigos, relatório e a HUD. `mission.luau` monta a tela como no jogo em português, com a bússola, o NPC que só carrega de perto e o mob com nome traduzido. `dialog.luau` monta o diálogo com `2 CANCELAR` e `1 ACEITAR` e a missão da caravana inteira.
