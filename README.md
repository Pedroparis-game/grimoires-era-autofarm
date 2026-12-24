# Grimoires Hub (Grimoires Era, Roblox)

Autofarm em **um único arquivo Luau** para o [Grimoires Era](https://www.roblox.com/games/120299741604934) novo, lançado em outubro de 2026 (Place ID `120299741604934`). No jogo antigo de mesmo nome (Place ID `14115013144`) o farm não liga.

> **Status:** a v5 rodou no jogo e os golpes tiraram vida dos mobs, segundo o Pedro (22/12/2026). O relatório da v7 mostrou 214 acertos, 32 abates e 5 missões. A v8 mantém esse ataque, tira o teleporte, voa muito mais rápido, deixa o mouse livre, só interage com o que é da missão e avança os diálogos que terminam em **FECHAR**. **A v8 rodou no jogo** em 22/12/2026: 25 abates, 4 missões e 124 acertos em 290 golpes no relatório, e o Pedro disse que está tudo certo. Minutos depois o jogo desconectou o Pedro por movimento fora do normal (código 267), com o voo em 240; ele passou a usar 110. A v9 trouxe as etapas que não são de matar e o baú de boss; a v10, o minijogo de anel. **A v10 rodou no jogo:** abriu cinco baús de boss, mas ficou parada nas fogueiras do capítulo 5, porque um erro interno desligava os minijogos inteiros. A v11 corrige esse erro, começa a etapa apertando o objeto de três jeitos, para o personagem durante o minijogo, joga o de segurar e soltar no verde com as medidas do vídeo da v10 e não aperta mais as abas do chat. A v12 traz a aba **Boss**, para matar só o boss escolhido. A v13 é para deixar o farm sozinho: cobre mais tipos de etapa que não são de matar e, se uma travar, farma outra coisa e volta nela depois. Numa noite de farm o Pedro subiu 200 níveis, mas acordou na câmara AFK com o hub fechado. A v14 trata disso e tira o modo **Andar**. A v15 pega as recompensas grátis, resgata os códigos sozinha e mata bosses no caminho. A v16 passou a usar a vassoura do jogo para viajar e só liga o voo do script perto do mob. **A v22 rodou no jogo** em 23/12/2026: 39 abates, 5 missões e 51 níveis no relatório, com 22 puxões. A v23 e a v24 tiraram o teleporte e passaram a viagem para a vassoura (R monta, W e Q andam). A v25 é uma revisão do código sem teste no jogo: refaz a viagem de vassoura, solta as teclas em toda saída e alivia os travamentos por quadro. **A v25 rodou no jogo** em 23/12/2026: a vassoura seguiu a câmera, chegou a 134 studs por segundo e não teve puxão, mas parou em paredes no caminho. A v26 passa por cima da parede ou a atravessa, e farma a missão anterior enquanto o boss da missão não nasce. **A v26 rodou no jogo:** a vassoura fez 2166 studs em 19 s sem puxão, mas o hub ficou parado em cima do Elf Leader, porque só procurava o Hollow King. A v27 ataca o Elf Leader, segue na transformação e, na espera do boss, só faz a última missão. **A v27 rodou no jogo:** fez 10059 studs de vassoura em 101 s, mas o Pedro viu que o noclip não atravessava as paredes. A v28 abre as paredes à frente do personagem, só neste cliente, e na espera do boss pega a última missão com o NPC. A v29 fica repetindo a última missão e só volta com o boss vivo. **A v29 rodou no jogo:** 208 abates, 24 missões repetidas na espera do boss, e o hub voltou sozinho quando o Elf Leader nasceu; deu 10 puxões, todos em luta. A v30 para de escrever a posição enquanto o jogo move o personagem, usa o relógio de boss do próprio jogo, vê os morros de mais longe e passa para a próxima missão quando o seu nível já serve. A v31 pega a próxima missão pelo marcador do jogo. **A v30 rodou no jogo:** nenhum puxão com 152 skills usadas, mas os Gale Deserters, de nível 2070, matavam o Pedro. A v32 mede também o dano levado em cada posição, testa bater por baixo do mob e começa pelo mob mais isolado. **A v32 rodou no jogo** em 23/12/2026: o marcador levou o hub até o NPC da próxima missão, mas ali ele apertou as abas do menu de configurações do jogo em vez da conversa e morreu com três mobs em volta. A v33 corrige isso e a v34 revida em quem bater em você. **A mesma v32 seguiu até o nível 2370:** 781 abates e 112 missões batendo por baixo do mob, mas com 161 puxões, 51 deles fora da luta. A v35 dá a vez ao jogo também quando a skill continua andando depois que o mob morre, e conta os puxões por motivo. A v36 entrou na Mana Dungeon para limpar as salas e pegar o pergaminho de espírito. **A v36 rodou no jogo** em 24/12/2026: matou 6 NPCs, ficou presa na primeira sala e, quando o Pedro desligou o farm, soltou o boneco no vazio, e ele perdeu a dungeon. A v37 vai de sala em sala, usa a vassoura lá dentro e só solta em cima de um piso. **A v37 rodou no jogo** no mesmo dia e limpou a dungeon: 6 de 6 salas, 35 NPCs, nenhuma morte, vassoura lá dentro, e ao desligar ele ficou em pé num piso. Nenhum pergaminho apareceu. A v38 abre os baús da dungeon; a v39 procura o pergaminho também nos corredores e começa o tesouro pelos baús depois da sala do Bandit Chief. A v40 traz o modo **World boss**. **Esse modo, os baús, os corredores e as correções da v33 à v35 ainda só foram vistos na simulação.**

![HUD](docs/hud.png)

*Imagem montada fora do Roblox, a partir da interface do script. A fonte real no jogo é a Gotham.*

## Como usar

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/src/GrimoiresHub.lua"))()
```

Também dá para copiar o arquivo [`src/GrimoiresHub.lua`](src/GrimoiresHub.lua) inteiro e colar no executor.

1. Com **Combate > Voo > Vassoura para viagem** ligado, o hub monta a vassoura do jogo (tecla R) quando o destino está a mais de 150 studs, segura W e Q e vira a câmera para o destino. Perto dele, desmonta e o voo do script termina o caminho. Se ela não montar, travar ou for para o lado errado, o voo do script assume e o hub tenta de novo depois. A velocidade do voo do script fica em **Combate > Voo > Velocidade do voo do script**: começa em 300 studs por segundo e vai até 600.
2. Em **Início > O que fazer**, escolha **Por nível** (missões repetíveis, melhor para XP) ou **Missão atual** (a história rastreada no jogo).
3. Aperte **INICIAR FARM** ou F6.
4. O botão **–** minimiza para uma bolinha arrastável. Toque nela para reabrir.

| Tecla | O que faz |
|---|---|
| F6 | Liga e desliga o farm |
| Ctrl direito | Minimiza e reabre |
| End | Encerra o hub |

## O que ele faz

- **Por nível:** lê nas placas dos NPCs qual missão serve para o seu nível, vai até o NPC, aceita, mata os mobs, aperta **Repeat Quest** e troca de missão quando você sobe.
- **Missão atual:** segue a missão rastreada. Se ela cita um mob conhecido, vai direto até ele, a qualquer distância. Para conversar ou coletar, acha o objeto cujo nome aparece no texto ou que está na distância da bússola.
- **Etapa que trava não para o farm:** sem progresso por 2 a 5 minutos (subir a contagem, chegar mais perto, terminar um minijogo ou, numa etapa de matar, acertar golpes), o hub deixa a etapa de lado, mata os mobs do maior nível que você aguenta e volta nela depois de 5 minutos; se travar de novo, depois de 10, e depois de 20. A tela mostra qual etapa travou, por quê e quando ele volta, e o relatório guarda o que havia no lugar. Enquanto isso ele não aceita outra missão, para não arriscar trocar a que está na tela. Mob que matar você duas vezes, que não toma dano ou que ele não alcança fica de fora por um tempo. Em **Missões > Se uma etapa travar** dá para escolher **Matar mobs**, **Caçar boss** ou **Insistir nela**, e há um botão para tentar de novo na hora.
- **Sem missão na tela:** se o jogo disser que não há missão ativa, pega a do seu nível. Se houver uma, mas o painel estiver escondido, lê a etapa que o jogo guarda no jogador. Sem nada disso, mata mobs do seu nível.
- **Etapa que pede nível** ("Reach level 950"): farma até chegar lá e continua a missão.
- **Câmara AFK:** a câmara é outro lugar do Roblox, e a ida para lá fecha qualquer script. O hub faz duas coisas (**Início > Não cair na câmara AFK**, ligado):
  - depois de 45 segundos sem você apertar nada, dá um sinal de presença a cada 45 segundos: um clique vazio, que o Roblox conta como atividade, e um toque em **W** e **S**. Voando, isso não tira o personagem do lugar. Ele não faz isso com uma caixa de texto aberta nem no meio de um minijogo;
  - se mesmo assim o jogo levar você, ele se deixa na fila do executor (`queue_on_teleport`), abre sozinho na câmara, volta para o jogo depois de 10 segundos, passa pelo menu inicial e religa o farm no mesmo modo. Se você tiver ido por conta própria, ou mexer em algo durante a contagem, ele não tira você de lá: aperte **INICIAR FARM** para voltar.

  Se o executor não tiver essa função, a tela avisa. Nesse caso, coloque o link do hub no autoexec do executor. O relatório guarda cada troca de lugar, há quanto tempo você não mexia, o que a tela mostrou e os objetos do jogo com AFK no nome.
- **Mouse livre:** o hub não move nem clica com o seu mouse, a não ser num minijogo que só aceite clique e só depois de 90 segundos sem você mexer no mouse nem no teclado (**Início > Mouse só quando você sair**). O ataque vai pelo pedido do jogo, e os diálogos pela função do botão ou pela tecla do número. Só os códigos, quando você manda enviar, podem clicar. Para o hub voltar a usar o mouse, desligue **Início > Mouse livre**.
- **Só o que é da missão:** interage com o NPC ou objeto que o texto da etapa cita, ou com o que está no ponto marcado pelo jogo. Fogueira, lenha, vendedor, baú que não é de boss e botões soltos da tela ficam de fora.
- **Diálogo e cenas:** aceita, avança todas as páginas, responde o que for preciso e aperta **FECHAR** quando só sobra ele. Se a conversa fechar sem a etapa mudar, fala com o NPC de novo. Pula cenas com **CUT (SPACE)**. Nunca aperta Cancelar nem nada no menu de configurações do jogo. Se algum mob estiver tirando vida perto do NPC, mata primeiro e conversa depois; se apanhar no meio da conversa, luta e volta a ela. Morrer ali não conta como recusa: ele volta logo, e só descansa 10 minutos depois de três mortes seguidas.
- **Etapas que não são de matar:** depois de mexer no objeto ou no NPC da missão, o hub olha o que apareceu na tela e decide pelo tipo, sem lista de missões:
  - começa a etapa no próprio objeto: pedido direto, tecla **E** e segurar, até algo abrir, e fica parado perto dele enquanto joga e até a contagem subir;
  - aperta e segura o tempo que o objeto pede;
  - repete a tecla ou o botão, como no **LIFT (SPACE)**;
  - segura e solta dentro da faixa verde (**FLAME (SPACE)**): mede a velocidade da barra, solta um pouco antes e corrige o adianto a cada erro;
  - aperta na hora certa quando a marca passa pela faixa, em barra ou em ponteiro que gira;
  - no anel que fecha (ou abre) até outro anel, aperta quando ele muda de cor perto do parado; se errar, testa outro momento e outro jeito de apertar, e guarda o que funcionou até você fechar o hub;
  - equilibra a marca no centro com A e D ou com as setas;
  - toca em cada alvo vermelho até ele ficar verde;
  - aperta uma sequência de teclas na ordem;
  - coleta os objetos da etapa um por um, até o contador completar, mesmo que o texto só cite parte do nome ou esteja em português ("Colete cogumelos" e `Enoki Mushroom`);
  - na roda de coleta, aperta **E** quando o ponto passa pelo trecho verde;
  - se o que falta juntar vem de um mob citado no texto, caça esse mob e pega o que cair;
  - entrega ao NPC citado, segue quem estiver andando, espera ou sobrevive no lugar, e passa por cada ponto que o jogo for mostrando;
  - minera com a picareta que você já tiver (sem ela, avisa e vai farmar);
  - segura e solta para manter uma marca no meio;
  - aperta a tecla, a skill ou saca a arma quando é isso que o texto pede.

  Ele testa primeiro a tecla, depois a função do botão, e só usa o mouse com o **Mouse livre** desligado ou quando você saiu do computador. Etapa de comprar ele não faz: avisa e vai farmar. O que ele não reconhecer fica guardado sozinho em **Extras > Copiar relatório**, com os nomes e as posições da tela.
- **Baú de boss:** quando um boss morre, espera até 5 segundos pelo baú que nascer por perto, abre e volta para a missão. Os outros baús continuam fechados. Desliga em **Extras > Abrir baú de boss**.
- **"Destrua":** se não houver mob com o nome citado, trata como objeto: interage, joga o minijogo e, se não houver nada para apertar, bate nele.
- **Proteger, defender e escoltar:** vai até a posição que o jogo informa, fala com quem começa a defesa e mata todo mob que chegar perto do protegido ou de você, até a etapa mudar.
- **Revide:** com o farm ligado e sem missão para fazer, bate em quem estiver em cima de você em vez de ficar parado.
- **Só mobs:** mata os mobs marcados, sem missão.
- **Boss:** na aba **Boss**, toque num nome (ou escreva outro) e aperte **CAÇAR**. O hub vai até ele, mata, abre o baú, espera 30 studs acima de onde ele nasce e mata de novo, sem pegar missão nem bater nos mobs em volta. A bolinha verde marca quem está vivo no mapa agora. Boss que ele vê pela primeira vez entra na lista sozinho, com o nível e o lugar, e o tempo para renascer é medido na hora. Trocar o nome no meio da luta troca o alvo.
- **Ataque:** usa o slot 2 (grimório) e manda o mesmo pedido de ataque que o jogo manda no seu clique. Se ele não acertar em posição nenhuma, avisa na tela; com o **Mouse livre** desligado, passa a clicar. Conta um acerto quando a sua maestria sobe, porque ela sobe o mesmo número do seu dano. Assim o dano de outros jogadores não engana o hub.
- **Arma na mão:** só aperta a tecla do slot quando o personagem está sem o grimório na mão, então ela nunca guarda a arma.
- **Vassoura + voo do script:** com a vassoura ligada, viaja pela vassoura do jogo até perto do alvo, desmonta e liga o voo do script para grudar no mob. Sem vassoura, vai direto pelo voo do script, atravessando paredes, até o mob, o NPC e o ponto da missão, inclusive depois de renascer.
- **Colado no mob:** fica a uns 3 studs dele, por cima e olhando para baixo, e acompanha se ele andar. Só muda de posição se os golpes não acertarem: primeiro cola do lado, depois tenta de mais alto. Em **Combate > Voo** dá para escolher **Em cima** ou **Do lado**.
- **Revidar:** bate em quem bater em você, player ou NPC, na missão, na viagem, na conversa ou na espera do boss, e depois volta ao que estava fazendo. No meio de uma luta, termina o mob atual primeiro; player vem na hora. Contra player, espera duas provas em 10 segundos para não atacar quem só estava perto. Desiste de quem não toma dano ou foge para longe. Dá para desligar em **Combate > Revidar**.
- **Mana Dungeon:** você invoca e entra; lá dentro o hub começa sozinho, mata os NPCs, vai de sala em sala pelo número delas no mapa (`01_…` até `06_Boss`), de vassoura quando a próxima fica a mais de 120 studs, e pega qualquer objeto com **Scroll** ou **Pergaminho** no nome, em qualquer sala. No print do Pedro ele aparece como **Gnome Scroll**, com **Take** e a tecla E. O pergaminho vem antes da luta, porque [só um player pode pegar](https://grimoireseras.wiki/guides/spirit-contract/). Se o espírito fizer perguntas, o hub para e deixa a resposta para você: [uma resposta errada destrói o pergaminho](https://grimoireseras.wiki/guides/spirit-contract/). No caminho ele abre os baús das salas e, quando tudo está limpo, vai primeiro aos lugares de baú perto da sala do Bandit Chief e abre o que tem o seu nome: segundo a [wiki](https://grimoires-era.wiki/mana-dungeon/), cada player tem um, e ele só fica aberto por uns 2 minutos. O baú com o nome de outro player ele não toca. Depois passa pelos corredores do mapa procurando o pergaminho, que nem sempre nasce: as wikis falam em cerca de 5%. Ao desligar o farm ou fechar o hub, ele primeiro leva o boneco até um piso firme e só depois solta: a dungeon fica no céu, e com a v36 o Pedro caiu no vazio ao desligar. Espere sumir o aviso **Levando você até um piso firme**. Fica em **Boss > Mana Dungeon**; se não começar sozinho, aperte **Já estou na dungeon**, e o mesmo botão para o farm.
- **World boss:** na aba **Boss**, aperte **CAÇAR WORLD BOSS**. O hub vai no boss marcado que estiver vivo, o mais perto primeiro, mata, abre o baú e segue para o próximo. Sem nenhum vivo, faz a missão atual e sai a tempo de chegar quando o relógio do jogo zerar; **Fazer a missão na espera** desligado faz ele esperar no lugar do próximo. Os drops vêm do painel de cada boss no jogo (`Workspace.BossIndicators.<boss>`, pasta `Drops`) e aparecem ao lado do nome. Já vem marcado quem dropa a **Dungeon Key**, um item que dá dano nas tabelas do jogo ou uma peça de equipamento; toque no nome para mudar. Se um boss matar você duas vezes, ele fica de lado por 15 minutos.
- **Apanhar menos:** o hub mede a vida perdida em cada posição em volta do mob. Se ela for suficiente para matar em menos de 100 segundos, ele testa outras sem parar de bater: por baixo do mob, dentro do chão (8 e depois 5 studs), do alto, e as demais. Fica com a que acerta apanhando menos, e repete o teste no máximo a cada 10 minutos. Ao sair de baixo, sobe até a superfície antes de soltar o personagem. Dá para fixar em **Combate > Voo > Por baixo**. Com vários mobs da missão por perto, começa pelo mais isolado.
- **Só M1:** bate sem parar, a cada 0,15 s. As skills começam desligadas; para usar, ligue **Combate > Usar skills**. Com o mouse livre, o hub responde ao jogo com a posição do mob quando ele pergunta onde você está mirando, só enquanto solta a skill.
- **Sem recuo:** luta até o mob ou você morrer. Se morrer, renasce, volta para a mesma missão e continua, sem limite de mortes. Quem quiser fugir com vida baixa ou parar depois de algumas mortes acha as duas opções em **Combate > Segurança**; 0 quer dizer nunca. O hub nunca ataca jogadores nem moradores.
- **Boss da missão morto:** o hub vai no NPC da última missão feita antes da atual, pega a missão e fica repetindo. Só volta quando o boss aparecer vivo, ou quando o relógio do próprio jogo (`Workspace.BossIndicators`, "spawns in...") disser que ele nasce na hora em que o hub chegar lá; no caso do Hollow King, o Elf Leader vivo também vale. De longe, vivo quer dizer o modelo dele no mapa com vida, ou o painel dizendo "is alive!". Se não der tempo de ir e voltar, espera na arena. Se a missão do boss tiver saído, pega de novo na volta. A troca fica salva. Se o NPC não der a missão, mata os mobs dela assim mesmo. Nunca vai nos mobs mais perto.
- **Você mudou de missão:** a que você rastrear no jogo vale mais que tudo: o hub larga a espera do boss e segue a sua. Se você só pegar outra de matar no NPC, sem rastrear, ela vira a missão da espera do boss.
- **Próxima missão:** no modo **Missão atual**, terminada a missão, o hub olha o que o jogo deixou marcado na bússola antes de repetir. Se for outra missão, vai até o ponto, pega com o NPC de lá e faz, também na espera do boss. Se o marcador continuar na atual, na do boss ou na última, segue como estava. De reserva, quando o jogo não marca nada, vale a missão de maior nível que o seu já alcança, pelas placas dos NPCs que o hub já leu. Se não conseguir pegar a marcada, retoma a de antes e tenta de novo em 10 minutos. Desliga em **Missões > Ir para a próxima missão**.
- **Elf Leader e Hollow King:** um se transforma no outro, segundo o Pedro. Na missão do Hollow King o hub ataca o Elf Leader quando ele estiver vivo, fica na arena durante a troca e segue no King.
- **Bosses no caminho:** desligado por padrão, em **Boss > Matar os bosses do meu nível**. Entre um abate e outro, vai no boss vivo de maior nível que não passe do seu, abre o baú e volta para a missão. O mesmo boss só conta de novo depois de 10 minutos (dá para mudar), e quem matar você duas vezes fica de fora por 15. Não sai do lugar no meio de uma defesa.
- **Recompensas grátis:** o jogo guarda no jogador quantas recompensas do passe e quantas conquistas estão prontas. Com o farm ligado, o hub procura o botão de pegar (**Claim**, **Collect**, **Resgatar**...), chama a função dele sem mexer no mouse, mesmo com o menu fechado, e confere no próprio jogo se entrou. Missão diária ou semanal ele só pega se a linha dela disser que está completa. Loja, presente, troca, anúncio e a parte paga do passe ficam de fora, e um botão que não deu nada descansa 30 minutos, depois 1 hora. Desliga em **Extras > Pegar recompensas sozinho**.
- **Códigos:** envia sozinho os que faltam na sua conta, uma vez cada, e diz quais o jogo aceitou. Os de XP em dobro vão um por vez: o próximo só entra quando o tempo do anterior acaba.
- **Pontos parados:** o jogo tem a própria divisão automática de pontos de atributo. O hub não gasta pontos; só avisa se sobrarem pontos com ela desligada.
- **Copiar etapas das missões:** em **Extras > Relatório para ajustes**, lê as tabelas de missão que o próprio jogo carregou e copia as etapas que não são de matar nem de conversar, em partes. A lista inteira fica em `GrimoiresHub/missoes.txt`.
- **Extras:** marcadores (ESP), baús perto do abate (desligado por padrão) e limite de tempo.

## Movimento e risco de ban

Com a vassoura ligada, o hub monta com R, segura W e Q e vira a câmera para o destino a cada quadro; a câmera volta a ser sua assim que a viagem para. O noclip fica ativo na viagem. A 45 a 75 studs do destino ele solta as teclas, desmonta e o voo do script (CFrame) termina o caminho e gruda no mob. Destino a menos de 150 studs vai só pelo voo do script. As teclas são soltas em toda saída: chegada, minijogo, morte, erro, PARAR, End e chat aberto. Antes de cada trecho o hub olha até 300 studs à frente: se houver parede ou morro, sobe até a altura em que o caminho está livre. Se mesmo assim ela parar numa parede, o voo do script atravessa, ainda montado, e a vassoura segue do outro lado. Se a vassoura não montar, ficar 6 segundos sem avançar ou se afastar 100 studs, o voo do script assume e o hub tenta de novo depois, com espera cada vez maior.

Se o servidor puxar o personagem de volta três vezes em 10 segundos, o hub reduz a velocidade do voo do script em um quarto, e repete isso até o servidor aceitar, com um mínimo de 27 studs por segundo. O relatório mostra a velocidade em uso e quantos puxões houve, por motivo. Enquanto o próprio jogo move o personagem (skill que avança, golpe com impulso, embalo da vassoura), o hub para de escrever a posição, na luta e fora dela, até ele ficar quieto por 0,2 s. Se uma tecla de skill costuma andar com o personagem mais tarde, o hub espera por ela. Mexer na velocidade em **Combate > Voo** volta ao valor escolhido.

Voo chama mais a atenção de um anticheat do que andar, e quanto mais rápido, mais. O jogo tem controle próprio: o jogador tem um atributo `AntiTeleportFlags`, que estava em 1 depois dos teleportes da v7. O hub não tenta burlar nada disso, e o risco de ban nunca é zero.

## Rota

Lida das placas em cima dos NPCs (`Quest 60~69 / Bandit Elite x10`), PlaceVersion 2762. O hub lê as placas de novo a cada 15 segundos, então quantidade ou NPC novo entra sozinho.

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
- `QuestGuide` diz o que a etapa quer, como `Mob:Water Wizard` ou `Tags:ESC_C1_Wagon`.
- A última página de uma conversa pode ter só o botão `1 FECHAR`.
- A barra Mastery (atributo `MagicMasteryXP`) sobe igual ao dano: 28 por M1 e cerca de 150 por skill, no nível 60.

- O baú de boss nasce em `Workspace.BossRewardChests`, como `BossChest_Witch_Matron.RootPart.BossChest`, e o hub abriu cinco na v10.
- Fogueiras do capítulo 5 ("Light the holy braziers"): depois do **E**, o jogo leva o personagem para uns 10 m. A barra enche entre 0,8 e 1,5 vez por segundo enquanto o espaço está apertado, a faixa verde ocupa 24% dela e muda de lugar a cada erro, e um acerto basta. A contagem sobe depois de uma cena de uns 3 segundos, e só subiu com o personagem por perto.

- O jogador tem `Codes` (códigos já aceitos, em maiúsculas), `SeasonClaimable` (recompensas do passe por pegar), `AchievementsReady`, `Missions` e `Battlepass` (com campos que começam com `Claimed`), `DoubleExp` (segundos de XP em dobro), `Points` (pontos de atributo por gastar) e `AutoPassOn` com `AutoPassSplit` (a divisão automática do jogo). `Codes`, `Missions`, `Battlepass` e `Inventory` são textos com tipo (`T:`, `A:`, `S:`, `N:`, `B:`), que `Logic.unpack` lê.
- Cada mob tem os atributos `Boss`, `MobLevel`, `DisplayName` e `EvadeHome` (o ponto do qual ele não se afasta).

## O que ainda falta medir

- Os nomes da lista inicial da aba Boss. Só **Witch Matron** e os das placas de missão foram medidos no jogo; os outros vieram da [lista de bosses da comunidade](https://grimoires-era.wiki/bosses/), que fala em 30 segundos para os bosses comuns renascerem e 20 minutos para o Elf Leader. Se um nome não bater com o do jogo, o certo entra na lista quando o boss aparecer. Boss que só apanha depois de uma etapa, como acender altares, não tem essa etapa feita pelo hub.

- Os drops dos world bosses. Só o do **Elf Leader** foi visto no painel do jogo: `Dungeon Key`. A [wiki](https://grimoires-era.wiki/bosses/) dá para a forma corrompida dele 50% de chance da chave e 2% de **Relic**, e não lista os drops dos Archons. O hub lê o painel dos outros quando você abre o jogo, e o relatório mostra tudo em **World boss**. Também não foram medidos os campos dos itens nas tabelas do jogo nem se o painel fica em cima de onde o boss nasce.
- As telas das etapas que não são de matar. Só o **LIFT (SPACE)**, o anel do **ATAQUE (ESPAÇO)** e a barra do **FLAME (SPACE)** foram vistos. A lista de todas as etapas está nas tabelas do jogo (`Datas.MainQuests`, `Datas.Missions`, `Datas.BoardQuests`), que só o hub rodando consegue ler: até 22/12/2026 nenhuma wiki e nenhum vídeo achado na busca do YouTube mostrava as missões passo a passo. No vídeo, o anel branco nasce com 2,7 vezes o raio do amarelo, fecha em menos de um segundo, fica verde a partir de 1,4 vez, e os quatro apertos aceitos foram entre 1,14 e 1,26. O nome e a classe desses elementos não aparecem no vídeo, então o hub procura qualquer par redondo com o mesmo centro. A barra de tempo, o equilíbrio de seis segundos e os círculos vermelhos vêm de guias da comunidade ([voo de vassoura](https://grimoireseras.wiki/guides/broom-flight/) e [Sense Mana](https://grimoireseras.wiki/guides/sense-mana/)); o resto foi montado na simulação. Um minijogo que só aceite clique de verdade fica para quando você sair do computador, ou para o **Mouse livre** desligado.
- O que veio da wiki da comunidade em 22/12/2026 e não foi conferido no jogo: a [roda de coleta e o corte de lenha](https://grimoires-era.wiki/materials/), [minerar com a picareta](https://grimoires-era.wiki/mining-guide/), a [caixa roubada](https://grimoires-era.wiki/stolen-supply-crate/) e as pedras do [exame](https://grimoires-era.wiki/arcane-knight-exam/). O hub reconhece esses casos pelo comportamento na tela, então nomes diferentes não atrapalham, mas um desenho muito diferente pode.
- O que faz o jogo mandar alguém para a câmara AFK: quantos minutos, e se ele olha teclado, movimento ou outra coisa. A [página da wiki](https://grimoires-era.wiki/afk-rewards/) só diz que dá para entrar pelo menu, e a chama de **AFK Place**. Também não foram medidos o PlaceId dela, o menu que aparece na volta (o hub procura um botão **PLAY** ou **JOGAR**) e se o Arceus X tem `queue_on_teleport`.
- Se o valor de `Tags:SO_C5_Beacons` é mesmo uma tag do `CollectionService`, e se aceitar uma missão tira a outra da tela.
- O que segurava a vassoura nas paredes com a colisão do personagem desligada. A v28 tira também a colisão e a detecção da parede ([CanQuery, na documentação do Roblox](https://create.roblox.com/docs/reference/engine/classes/BasePart#CanQuery)); se algo ainda segurar, a linha **Noclip** do relatório diz o nome e o tipo. Terrain não tem essas opções: ali ela sobe por cima. Ela sobe com a câmera para cima, até 100 studs por segundo (relatório da v26). Também não foi visto se dá para bater com M1 montado.
- Como o jogo diz quem causou o dano. O hub procura um nome de player ou mob que apareça no personagem na hora do golpe, quem estava no meio de um golpe e, só para mob, quem estava colado ou era o único virado para você. O relatório mostra em **Revide** em quem ele revidou, como soube e o que o jogo muda no personagem ao apanhar.
- Quem abriu o menu de configurações no relatório da v32, se a conversa com o NPC abre com ele na tela e se dá para bater com a conversa aberta. O relatório da v33 conta cada conversa nas linhas **conversa**.
- Quais missões vêm depois da do Blade Duelist (nível 2350). Entre a do Chainbound Inquisitor (2140) e ela, o hub passou pelos mobs Radiant Templar e Tide Sentinel. Com a próxima ainda por pegar, o marcador mostra o nome do NPC, como **Chainbound Inquisitor Quest Giver** (relatório da v32). O relatório guarda cada mudança na linha **Marcador do jogo** e, na linha **Proxima missao**, o que o hub decidiu.
- Até onde o golpe dos mobs alcança, e por que os acertos caíram de 59% dos golpes na v29 para 35% na v32: por baixo do mob o golpe acerta, mas os mobs também eram outros. As linhas **posicao medida** e a parte **Teste das posicoes** mostram acertos e vida perdida em cada posição, e as linhas **morreu**, como foi cada morte.
- De onde vinha cada um dos 161 puxões da v32. A v30, do lado do mob, teve 0; a v32, por baixo dele, 161. A v35 corrige uma causa achada no código (o hub subia do chão com a última skill ainda andando). A linha **puxoes por motivo** conta todos, e cada linha **puxao** diz a distância, quanto foi para cima e o que acontecia na hora.
- As argolas da vassoura: o hub passa voando por cada ponto que o jogo marcar, sem montar na vassoura. Se o jogo exigir a vassoura, essa etapa trava e ele vai farmar.
- Até que velocidade de voo o servidor aceita. A 240 studs por segundo, o relatório da v8 mostrou 2 puxões e nenhuma redução, e minutos depois veio a desconexão por movimento (código 267). O motivo exato não foi medido.
- O formato da resposta de `MousePosition`, usada na mira das skills. Na v8 o pedido não foi chamado nenhuma vez, então as skills dele parecem mirar por outro caminho. O hub só troca a posição se ela vier como `Vector3` ou `CFrame`, e o relatório mostra o que veio.
- Se o servidor aceita o pedido de ataque vindo do hub em cada posição em volta do mob. O relatório mostra os acertos de cada uma.
- O pedido das skills: na gravação só apareceu o golpe comum. Por enquanto elas saem pelas teclas. Para medir, use **Extras > Gravar meu ataque** e aperte Z e X durante os 12 segundos.
- Como a missão da carroça avança (`Steps`, `Goal 4`) e se ela recomeça quando você morre.
- Os botões de pegar recompensa e o campo de código: nenhum relatório mostrou a tela deles. O hub procura pelo texto e, se o jogo só criar o botão quando você abre o menu, ele avisa. Para medir de vez, use **Extras > Gravar um menu** e pegue uma recompensa com a mão.
- Se os 24 códigos ainda valem. Os cinco primeiros aparecem como ativos em [progameguides.com](https://progameguides.com/roblox/roblox-grimoires-era-codes/) e em [robloxden.com](https://robloxden.com/game-codes/grimoires-era-62y4); os outros, só no segundo, lido em 23/12/2026. O hub diz quais o jogo recusou.
- Na **Mana Dungeon**: o texto da tela quando ela acaba, onde fica o nome do dono no baú do fim, o que muda no baú quando ele abre e o que acontece depois de pegar o pergaminho. O relatório da v36 mediu o mapa (`ManaDungeonMap`, com salas numeradas), o painel (**ROOMS**, **TIME LEFT**, **ENEMIES**) e o prompt de saída. O relatório traz a parte **Mana Dungeon** e a linha **Ao desligar**.
- A mineração, a forja e o **giro de grimório**. Outros hubs do jogo novo anunciam essas funções ([BBR Scripts](https://bbrscripts.com/games/grimoires-era/)), mas o código deles é fechado e o hub ainda não tem as medidas.

O texto copiado leva até 12 mil letras. O relatório inteiro fica em `GrimoiresHub/relatorio.txt`, na pasta do executor.

## Testes

```sh
sh tests/run.sh                # todos
sh tests/run.sh mission.luau   # só a missão rastreada
sh tests/run.sh dialog.luau    # só o diálogo e a luta por cima
sh tests/run.sh fight.luau     # só a luta e as missões com os nomes do relatório
sh tests/run.sh act.luau       # só as etapas que não são de matar e o baú de boss
sh tests/run.sh hold.luau      # só começar a etapa, segurar e soltar no verde e a lista de missões
sh tests/run.sh boss.luau      # só o modo Boss
sh tests/run.sh afk.luau       # só as etapas que travam, coletar, minerar, seguir e o farm sozinho
sh tests/run.sh chamber.luau   # só a câmara AFK: sinais de presença, troca de place e volta
sh tests/run.sh prize.luau     # só recompensas grátis, códigos sozinho e bosses no caminho
sh tests/run.sh broom.luau     # só a viagem de vassoura
sh tests/run.sh bosswait.luau  # só a espera do boss na missão dele
sh tests/run.sh talk.luau      # só a conversa com o menu do jogo aberto e mobs batendo
sh tests/run.sh foe.luau       # só revidar em quem bateu, player ou NPC
sh tests/run.sh worldboss.luau # só o modo World boss
# precisa do binário `luau` no PATH: https://github.com/luau-lang/luau/releases
```

`dungeon.luau` monta uma dungeon de seis salas com vazio entre elas e com os nomes do relatório da v36; o tamanho, o lugar das salas e a vida dos NPCs são inventados. A simulação cobre o ciclo de missões, a troca por nível, boss, voo, mortes, os modos, códigos, relatório e a HUD. `mission.luau` monta a tela como no jogo em português, com a bússola, o NPC que só carrega de perto e o mob com nome traduzido. `dialog.luau` monta o diálogo com `2 CANCELAR` e `1 ACEITAR`, conversas de várias páginas que terminam em `1 FECHAR` e a missão da caravana inteira. `fight.luau` monta as pastas, placas e barras com os nomes do relatório: boss longe, vida só na barra da tela, posições que acertam mais ou menos, a tecla que saca e guarda a arma, o pedido de ataque, a defesa da carroça, outro jogador batendo no mesmo mob, o servidor que limita a velocidade do voo, objetos que não são da missão, cena no meio da luta e a gravação do ataque. `act.luau` monta o anel com as medidas do vídeo, outros minijogos inventados, cada um aceitando um jeito só de apertar, e o baú que aparece depois do boss. `hold.luau` monta as fogueiras do capítulo 5 com as medidas do vídeo da v10, em várias velocidades e desenhos de barra, com o objeto aceitando só um dos três jeitos de começar. Ler uma propriedade que o elemento não tem dá erro na simulação, como no Roblox; era o que escondia o defeito da v10. `boss.luau` monta bosses com os atributos medidos, que nascem, morrem, deixam baú, mudam de forma e ficam protegidos. `afk.luau` monta etapas que o hub não sabe fazer, mobs que matam, não tomam dano ou não dá para alcançar, a roda de coleta, a jazida, o item que cai do mob, o guarda que anda, as argolas e um minijogo que só aceita clique, com e sem o jogador no computador. `chamber.luau` troca o hub de place como o Roblox faz: fecha o que estava aberto e abre de novo só com os arquivos e com o código que ficou na fila do executor. `prize.luau` confere a leitura dos textos do jogo com trechos copiados do relatório da v4 e monta um passe, uma lista de missões diárias, botões de loja e de presente que não podem ser apertados, um servidor de códigos e bosses de vários níveis. `broom.luau` monta uma vassoura com as teclas, o atributo e a velocidade medidos, paredes que o noclip resolve e paredes que seguram assim mesmo; o jeito de subir e de parar na parede é inventado, então passar ali não prova que ela passa no jogo. `bosswait.luau` faz a missão comum, depois a do boss, com o renascimento de 31 segundos medido e distâncias inventadas. `talk.luau` repete a cena do relatório da v32: o menu com as abas AUDIO e GRAPHICS aberto na hora da conversa e três mobs em volta do NPC; a v32 falha nele. `foe.luau` monta mobs e players que batem, fogem, não tomam dano ou só ficam perto; o jeito de o jogo mostrar o golpe dos outros é inventado. Até a v24 nenhum teste voava de vassoura.
