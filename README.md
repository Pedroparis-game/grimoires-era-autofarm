# Grimoires Hub v1 (Grimoires Era, Roblox)

Autofarm em **um único arquivo Luau** para o [Grimoires Era](https://www.roblox.com/games/120299741604934) novo, lançado em outubro de 2026 (Place ID `120299741604934`). No jogo antigo de mesmo nome (Place ID `14115013144`) o farm não liga.

> **Status: não testado dentro do jogo.** O script compila e passa numa simulação feita por este projeto, mas a simulação não é o jogo real.

![HUD](docs/hud.png)

*Imagem montada fora do Roblox, a partir da interface do script. A fonte real no jogo é a Gotham.*

## Como usar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/src/GrimoiresHub.lua"))()
```

Também dá para copiar o arquivo [`src/GrimoiresHub.lua`](src/GrimoiresHub.lua) inteiro e colar no executor.

1. Passe uma vez perto do NPC de missão do seu nível. O hub grava o lugar sozinho e o ponto fica verde em **Missões > Rota por nível**.
2. Aperte **INICIAR FARM** ou F6.
3. O botão **–** minimiza para uma bolinha arrastável. Toque nela para reabrir.

| Tecla | O que faz |
|---|---|
| F6 | Liga e desliga o farm |
| Ctrl direito | Minimiza e reabre |
| End | Encerra o hub |

## O que ele faz

- **Por nível:** pega a melhor missão para o seu nível, vai até os mobs, mata, aperta **Repeat Quest** e troca de missão quando você sobe de nível.
- **Missão atual:** você pega qualquer missão de matar no jogo e o hub segue o contador da tela. Serve para níveis que não estão na rota.
- **Só mobs:** mata os mobs marcados, sem missão.
- **Ataque:** clica com o M1 e troca de método sozinho se não sair dano (clique, tecla 1, tecla 2, arma da mochila, botão Attack). O que funcionar fica salvo.
- **Skills:** aperta Z, X, C e V durante a luta. E, B e G ficam desligadas no começo.
- **Segurança:** descansa com vida baixa, para depois de 4 mortes em 5 minutos e nunca ataca jogadores.
- **Extras:** marcadores (ESP), códigos, baús perto do abate, anti-AFK e limite de tempo.

## Movimento e risco de ban

O padrão é **Andar**. **Voar** atravessa paredes e é mais rápido, mas é o que mais chama a atenção de um anticheat. O jogo parece ter anticheat próprio: as listas de códigos trazem um `AntiCheatFixSorry`, da atualização 4. O hub não tenta burlar nada disso, e o risco de ban nunca é zero. Se o servidor puxar o personagem de volta várias vezes durante o voo, o hub volta para Andar.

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
- Onde o jogo guarda o nível. Se aparecer `?`, digite em **Missões > Meu nível**.
- Se o M1 simulado tira vida e qual slot precisa estar ativo.
- As telas de **atributos** e de **giro de grimório**. Distribuir pontos e girar sozinho ficaram de fora até elas serem conhecidas.

Para mandar esses dados, fique perto de um NPC com o diálogo aberto e aperte **Extras > Copiar relatório**. Ele também é salvo em `GrimoiresHub/relatorio.txt`.

## Testes

```sh
sh tests/run.sh   # precisa do binário `luau` no PATH: https://github.com/luau-lang/luau/releases
```

A simulação cobre o ciclo de missões, a troca por nível, boss, voo, mortes, os três modos, códigos, relatório e a HUD.
