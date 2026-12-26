--[[
    Grimoires Hub v26 - arquivo unico (cole no executor; sem dependencias externas)
    Jogo: https://www.roblox.com/games/120299741604934  (grupo "Grimoires Era", lancado em out/2026)

    MEDIDO no jogo (relatorio da v3 em 22/12/2026, PlaceVersion 2762, "Release V0.4"):
      - Workspace.Npcs guarda os mobs; Workspace.NPCS.QuestGivers guarda quem da missao, com o Model "<mob> Quest Giver".
      - A placa de cada um diz a missao: "Quest 60~69\nBandit Elite x10" ou "Boss Lv 26\nRogue Mage".
      - Nivel: atributo PlayerLevel e leaderstats.Level (o atributo Level = 623 e outra coisa).
      - NPCs, mobs e prompts chegam ao cliente mesmo a milhares de studs. Prompt de NPC: HumanoidRootPart.Interact.
      - Bussola: "Mission 8m" com o mob a 8 studs. Dialogo: a funcao do botao funcionou (CUT, NEXT 1, ACCEPT 1).
    MEDIDO no video da v2: a barra Mastery sobe o mesmo numero que o dano causado (28 por M1, uns 150 por skill), entao ela
      diz se o golpe foi seu. Slot 2 e o grimorio. Cena de historia tem o botao "CUT (SPACE)".
    MEDIDO nos relatorios da v4 (um com a arma guardada, outro gravando o ataque manual), PlaceVersion 2762: o golpe comum e
      ReplicatedStorage.Rep_Core.Remotes.Combat.Attack:FireServer(), sem argumentos. Com o grimorio na mao o personagem tem o
      atributo GrimoireOut e uma Tool; guardado, nenhum dos dois. MagicMasteryXP e o numero da barra Mastery. QuestAlvo e a
      posicao da etapa rastreada, QuestAlvoNome o texto dela, EscortReady (JSON) quem se protege.
    MEDIDO no relatorio e no print da v7, mesma PlaceVersion: QuestGuide diz o que a etapa quer ("Mob:Water Wizard",
      "Tags:ESC_C1_Wagon"); a ultima pagina de uma conversa tem so o botao "1 FECHAR"; o ataque pelo pedido do jogo acertou
      214 vezes, com 32 abates; o jogador tem o atributo AntiTeleportFlags, que estava em 1 depois dos teleportes da v7.
    MEDIDO nos prints: cada skill mostra "9s" enquanto recarrega e "Mastery 50" enquanto esta trancada.
    MEDIDO no video da v8 (CHAPTER 4, "Destrua os cristais amaldicoados"): minijogo de anel com o botao "ATAQUE (ESPACO)"; as
      medidas estao em Act.playRing. O titulo do minijogo tem um "X" vermelho que sai dele.
    MEDIDO nos relatorios da v7 e da v8, mesma PlaceVersion: um botao "LIFT (SPACE)" de etapa da historia (C3_Miners) passou com
      apertos repetidos; mobs tem o atributo Boss; existe o remote Rep_Core.Remotes.BossChest.Opened (o hub nao o chama).
    MEDIDO no video e no relatorio da v10, mesma PlaceVersion (CAPITULO 5, "Light the holy braziers", STORY_5_1): o objeto tem o prompt
      Workspace.StoryObjects.C5_Beacons_3.Chama.StoryPrompt ('Holy Brazier' / 'Light', sem tempo de segurar). Depois do E o jogo leva o
      personagem para uns 10 m e abre uma barra com o botao "FLAME (SPACE)": enche entre 0,8 e 1,5 barra por segundo enquanto a tecla
      esta apertada, a faixa verde ocupa 24% e muda de lugar a cada erro, "TOO MUCH" e soltar tarde, um acerto basta. A contagem sobe
      depois de uma cena de uns 3 s, e so subiu com o personagem ainda perto. O bau de boss nasce em Workspace.BossRewardChests
      (BossChest_Witch_Matron.RootPart.BossChest) e o hub abriu cinco. "ALL 0" e "SQUAD 0" sao abas do chat. Cada mob tem os
      atributos Boss, MobLevel, DisplayName e EvadeHome (de onde ele nao se afasta); a aba Boss usa os quatro.
    MEDIDO pelo Pedro em 22/12/2026: depois de uma noite de farm (200 niveis) ele estava na camara AFK e o hub tinha fechado. O executor e
      o Arceus X. DEDUZIDO dai: a camara e outro place, porque a troca de place e o que fecha um script. Ver Afk.
    MEDIDO nos relatorios da v4 a v10 (atributos do jogador): Codes guarda os codigos ja aceitos, em maiusculas ("5.5MVISITS!!");
      SeasonClaimable conta as recompensas do passe por pegar (1 na v7 e na v8); AchievementsReady, as conquistas; Missions e Battlepass
      tem campos que comecam com "Claimed"; DoubleExp e o tempo de XP em dobro em segundos (7172 e depois 3761); Points sao os pontos de
      atributo por gastar (64), e AutoPassOn com AutoPassSplit e a divisao automatica do proprio jogo. O formato desses textos esta em
      Logic.unpack. NAO medido: os botoes de pegar cada recompensa (Prize procura pelo texto e confere pelo atributo se deu certo).
    DA WIKI grimoires-era.wiki, lida em 22/12/2026 e NAO conferida no jogo (paginas materials, mining-guide, stolen-supply-crate,
      arcane-knight-exam, beginner-guide, afk-rewards): coletar abre uma roda com um ponto girando e o E vale no trecho verde; cortar lenha e com o mouse
      em cima de uma linha; minerar e bater com a picareta equipada ate a "Iron Deposit" acabar; a caixa roubada tem a acao "Recover"; no
      exame, segurar levanta a pedra e soltar deixa cair. O hub reconhece esses casos pelo que aparece, e nao pelo nome.
    DEDUZIDO: "SO_C5_Beacons" em "Tags:SO_C5_Beacons" seria uma tag do CollectionService (Track.tagged). Sem objeto com a tag, nada muda.
    MEDIDO pelo Pedro (relatorio da v16, PlaceVersion 2763): a vassoura monta com R e acelera com Q (segurar).
      GrimoireFlight=Own no jogador (nao muda quando nao montado; NAO MEDIDO se muda ao montar).
      O painel Notifications (CanvasGroup DropCard) e um toast de XP/nivel/missao, nao um minijogo. O hub deve ignorar.
    MEDIDO (relatorio v17, PlaceVersion 2763): atributo Broom="Fly" no PERSONAGEM quando montado (nao no jogador);
      Model "BroomVisual" nos filhos do personagem quando montado. Ambos confirmados pelo relatorio v17.
    MEDIDO nos relatorios da v19, v20 e v22: Humanoid:MoveTo nao move a vassoura; montado e com o voo do script em 20, 0 puxoes (v20); com 22
      puxoes na v22 o personagem estava FORA da vassoura (sem Broom e sem BroomVisual), e a v10 e a v16 tiveram puxoes sem ela. Entao "CFrame na
      vassoura causa puxao", escrito na v23, nao tem prova. Os 133 acertos da v22 tambem foram contados com ele desmontado no relatorio.
    DESCONHECIDO: as telas das outras etapas que nao sao de matar (o modulo Act decide pelo que ve: texto, tecla, barra, faixa verde), o
      formato das tabelas Datas.MainQuests, Datas.Missions e Datas.BoardQuests (Farm.questMap le qualquer uma que tenha etapas), a
      que faz o jogo mandar para a camara AFK, o PlaceId dela, se o menu inicial aparece na volta e se o Arceus X tem queue_on_teleport, a
      velocidade de voo que o servidor aceita, o formato da resposta de MousePosition (mira das skills), a tela de giro de
      grimorio e as da masmorra (Mana Dungeon).

    Teclas: F6 liga/desliga o farm | RightControl minimiza | End encerra o hub.
    v16: a vassoura do jogo e usada para viagem; o CFrame so liga perto do mob para grudar durante o combate.
    v16.1: correcao da tecla da vassoura (R, nao F — MEDIDO pelo Pedro); aceleracao com Q; deteccao GrimoireFlight.
    v17: vassoura fica montada o tempo todo, inclusive no combate (MoveTo para seguir o mob). CFrame flight so como fallback.
      Noclip otimizado (cache de partes). Sem puxoes quando na vassoura. NAO MEDIDO: se MoveTo funciona na vassoura para combate.
    v17.1: espera apos montar antes de segurar Q; re-aperta Q a cada 2 s (executores que largam tecla);
      solta Q ao entrar em combate montado (Pedro: "soltar o Q e ficar montado batendo").
    v18: deteccao da vassoura corrigida (Broom="Fly" no personagem + BroomVisual, MEDIDO no relatorio v17).
      Painel Notifications (CanvasGroup DropCard) ignorado — nao e minijogo. Velocidade do voo restaurada ao montar vassoura.
    v19: modo Boss farma mobs do nivel do jogador enquanto o boss esta morto/respawnando. Quando o boss nasce, volta a lutar com ele.
    v20: MEDIDO (v19) MoveTo nao funciona na vassoura. Todo movimento agora usa CFrame, montado ou nao. broomTo so monta a vassoura e devolve false. Combat.hold segue mob via CFrame em vez de MoveTo.
    v21: MEDIDO (v20 pelo Pedro) vassoura precisa de W+Q para se mover. broomTo segura W+Q durante viagem enquanto CFrame posiciona. Combat.hold solta W+Q ao grudar no mob.
    v22: teleporte direto (CFrame instantaneo) se a missao estiver a mais de TpAbove studs (padrao 2000). Depois vai de vassoura para o trecho final.
    v23: broomTo usa APENAS W+Q, sem CFrame, e a luta comeca desmontada.
    v24: teleporte removido. A camera aponta para o alvo e o W+Q move a vassoura nessa direcao.
    v25: revisao sem teste no jogo. Vassoura so em viagem longa (Broom.MIN), com noclip, altura de cruzeiro e camera a cada quadro; desmonta perto do
      destino e o voo do script termina. Toda saida solta W e Q (minijogo, morte, erro, PARAR, End, chat). Travou ou foi para o lado errado:
      larga em segundos e tenta de novo depois. O relatorio le "montada" do personagem e mede velocidade, direcao, subida e mana. Leitura da
      tela so no que esta aberto, busca de NPCs em rodizio e varredura do mapa em fatias, para nao engasgar.
    v26: missao de boss com ele morto: farma a missao anterior (ou mobs do nivel que estejam perto) e volta na hora em que ele nasce. So sai se der
      tempo de ir e voltar; a missao do boss nunca e trocada, porque em todos os relatorios ate a v25 ActiveQuests tinha uma missao so (se o jogo
      aceita duas NAO foi medido; o relatorio passa a dizer). Missao de boss morto e reconhecida pelo nome salvo (a do Hollow King ficava em "Indo
      ate a missao"). Vassoura: olha a frente e passa por cima de parede; se bater e parar, o voo do script atravessa montado e ela segue.
    v27: o Elf Leader se transforma no Hollow King (dito pelo Pedro; no relatorio da v26 os dois nascem no mesmo ponto e o Elf Leader estava vivo).
      A missao do King comeca nele e segue no King, mude o nome, o modelo ou os dois. Se a troca vem com a vida baixa ou na morte NAO foi medido
      (o relatorio passa a dizer). Espera do boss (pedido do Pedro): so a ultima missao feita antes da atual, mesmo longe; nunca os mobs de perto.
      Se ela for longe, mata a conta inteira dela antes de voltar, para nao ir e vir sem matar nada. Sem saber qual foi, espera na arena e diz.
    v28: noclip nas duas pontas: alem da colisao do personagem, abre so neste cliente (CanCollide e CanQuery) as paredes a frente dele e fecha depois
      que ele passa. Segundo a documentacao do Roblox, com as duas desligadas nem a fisica nem um raycast do jogo acham a parede. Terrain nao tem
      essas propriedades: ali a vassoura continua subindo por cima. Espera do boss (pedido do Pedro): PEGA a ultima missao com o NPC, completa e
      volta. Se a do boss tiver saido, pega de novo na volta (se cabem duas NAO foi medido; o relatorio diz).
    v29: pedido do Pedro: fica repetindo a ultima missao e so volta quando o boss estiver VIVO, nunca por tempo nem por ter completado uma. Vivo e o
      modelo dele no mapa com vida (nos relatorios varios bosses aparecem de longe; do Elf Leader NAO foi medido) ou um sinal claro no painel
      dele em Workspace.BossIndicators, cujo conteudo NAO foi medido: o relatorio passa a mostrar. QuestMax e a meta da missao, nao um limite.
    v30: MEDIDO no relatorio da v29: 10 puxoes, todos em luta, com 563 skills; nenhum na vassoura. O hub escrevia a posicao a cada quadro tambem
      enquanto a skill andava com o personagem. Agora ele da a vez ao jogo ate o personagem parar e so depois volta ao mob. MEDIDO: o jogo aceita
      duas missoes; o Elf Leader aparece vivo a 12.196 studs, vira o King em 2 s (3% de vida na ultima leitura), em outro modelo; e renasce em 20 minutos. Os paineis de
      BossIndicators dizem "is alive!" ou "spawns in..." com o tempo: o hub sai da ultima missao a tempo de chegar com o boss. Terrain visto de
      mais longe, na subida e na descida. Missao que voce pega ou rastreia no meio da espera vale mais que a troca do hub.
      Subiu de nivel: terminada a missao, vai para a de maior nivel que ja serve (as placas dos NPCs lidas de perto ficam salvas). Qual vem depois
      do Hollow King (2000) NAO foi medido.
    v31: a proxima missao e a que o jogo deixa marcada (dito pelo Pedro). Antes de repetir, e na espera do boss, o hub olha QuestAlvoNome e QuestAlvo;
      se for outra missao, vai ate o ponto e pega com o NPC de la. As placas ficam de reserva. MEDIDO: com a do Hollow King rastreada, QuestAlvoNome
      e 'Hollow King' e o ponto e o do boss, e pegar ou repetir a ultima missao nao muda isso. O que o marcador diz com a proxima ainda por pegar NAO
      foi medido; o relatorio mostra na linha "Marcador do jogo".
    v32: MEDIDO no relatorio da v30: 0 puxoes com 152 skills. Os Gale Deserters (nivel 2070) matam o Pedro no nivel 2102, e cada volta custa 4.900 studs.
      O hub passa a medir tambem a vida perdida em cada posicao em volta do mob e fica com a que acerta apanhando menos; e, entre os mobs da missao,
      comeca pelo mais isolado. A primeira que ele testa e por baixo do mob, dentro do chao (ideia do Pedro), e na saida sobe ate a superficie antes de
      soltar o personagem. Pedido do Pedro: nunca recuar nem parar para recuperar vida. NAO foi medido: o alcance do golpe dos mobs, e se o golpe do
      Pedro acerta por baixo.
    v33: MEDIDO no relatorio da v32 (nivel 2141): terminada a do Gale Deserter, o jogo marcou "Chainbound Inquisitor Quest Giver" em 2107, 618, 6325, com
      CurrentQuest e ActiveQuests vazios (era o que faltava medir na v31); quem da a missao e o Royal Sentry. O hub chegou, apertou 12 vezes as abas
      AUDIO e GRAPHICS do menu de configuracoes do jogo em vez da conversa, e morreu com 3 Chainbound Inquisitor em volta. As abas valiam como opcao
      por estarem na mesma caixa de um botao de fechar que ja estava na tela, e com o menu aberto o hub achava que a conversa ja tinha comecado e
      nem apertava o NPC. Agora o menu de configuracoes nunca e tocado; quem bate no personagem perto do NPC morre antes da conversa; e morrer ali
      nao conta mais como recusa do NPC: volta logo. NAO foi medido: quem abriu o menu, se a conversa abre com ele por cima, e se da para bater com a conversa aberta.
    v34: pedido do Pedro: revidar em quem bater nele, player ou NPC, a qualquer momento, e depois voltar ao que fazia. So quem bateu: quem esta so perto
      fica de fora. Como o jogo diz quem causou o dano NAO foi medido. O hub usa, nesta ordem: um nome de player ou mob que apareca no personagem na
      hora do golpe; quem estava no meio de um golpe (animacao de acao, ou M1Combo e LastSkillName mudando, atributos medidos so no personagem do
      Pedro); e, so para mob, o que estava colado ou o unico virado para ele. Player precisa de duas provas em 10 s. O relatorio mostra o que muda ao apanhar.
    v35: MEDIDO no segundo relatorio da v32 (nivel 2370): bater por baixo do mob acerta (2/Under, 5471 acertos em 15604 golpes, 781 abates), mas os puxoes
      voltaram: 161, sendo 51 fora da luta; na v30, com ele do lado do mob, foram 0. O que mudou entre as duas: quando o mob morre, o hub continua
      escrevendo a posicao para tirar o personagem do chao, e fazia isso com a ultima skill ainda andando com ele. Agora o hub da a vez ao jogo tambem
      fora da luta (subindo do chao, viajando, ao sair da vassoura), e espera mais na tecla que se mostrar demorada. O relatorio conta cada puxao por
      motivo. O painel dos controles da vassoura (GuiaControles) e o de missao completa (CompletedQuestUI) nao sao minijogos: o hub segurava W por
      causa do primeiro. NAO foi medido: quanto de cada motivo havia nos 161.
    v36: pedido do Pedro: dentro da Mana Dungeon (ele mesmo invoca e entra), matar os NPCs e pegar o pergaminho de espirito, que nasce em lugar aleatorio.
      MEDIDO no print dele: um prompt com "Gnome Scroll" em cima, "Take" embaixo e a tecla E; segundo ele, cada espirito tem o seu. MEDIDO nos relatorios:
      Workspace.ManaDungeon aparece num e nao no outro, entao so existe com a dungeon aberta. LIDO em grimoires-era.wiki/mana-dungeon e
      grimoireseras.wiki/guides/spirit-contract, em 24/12/2026: seis salas, contador "Rooms Cleared", inimigos Bandit, 30 minutos, 2 minutos de tesouro no
      fim, e cinco perguntas do espirito em que uma resposta errada destroi o pergaminho (por isso o hub nunca responde). NAO foi medido: nada disso
      dentro do jogo. O hub acha o caminho pelo piso das pecas da dungeon e passa por todo ele. O relatorio mostra o que ele viu la dentro.
    v37: MEDIDO no relatorio da v36 de dentro da dungeon: ele matou 6 NPCs e ficou na primeira sala. O hub tinha juntado 1500 pontos de piso e ia de um para o
      outro, do mais perto ao mais longe, a 30 studs por segundo e sem a vassoura, que a v36 desligava la dentro. As salas tem nome e numero no mapa
      dela (01_Sala3, 02_Sala1 ... 06_Boss), entao agora ele vai de sala em sala nessa ordem, de vassoura quando a sala fica a mais de 120 studs. A
      dungeon tambem deixaria de valer 3 minutos depois da entrada, porque o texto do painel nao era o da wiki. Com a maestria no maximo, e em mob que
      morre num golpe, os acertos nao eram contados. NAO foi medido: se a vassoura monta e anda la dentro (se nao, o voo do script segue), e se o
      proximo grupo nasce com ele chegando pela parede.
      MEDIDO pelo Pedro na v36: desligou o farm no meio do caminho, caiu no vazio e perdeu a dungeon. Agora desligar, fechar ou acabar o tempo leva o
      boneco ate um piso firme (Move.perch, conferido com raios) antes de soltar, e entre uma acao e outra la dentro ele espera parado no ar.
    v38: abre os baus da dungeon: o das salas quando nao ha NPC por perto e, no fim, o da sala dos baus. MEDIDO no relatorio da v36: o prompt 'Chest'
      'Open' em Workspace.MapChests.MapChest.Body, a menos de 1500 studs dele la dentro (o mapa aberto fica a mais de 5000), e a pasta
      ManaDungeonMap.Chests. DA WIKI grimoires-era.wiki/mana-dungeon: limpa a sexta sala, abre uma contagem "Treasure" de uns 2 minutos, e cada
      player tem um bau com o nome dele em cima. NAO medido: onde fica esse nome no objeto e o que muda quando o bau abre.
    v39: MEDIDO no relatorio da v37, a primeira dungeon limpa: 6/6 salas, 35 NPCs, 0 mortes, 0 puxoes, 26 de 35 viagens de vassoura chegaram la dentro, e ao
      desligar ele ficou num piso. O Valor_Salas do painel e "N/N". Os avisos "Find the right corridor!" e "The Bandit Chief guards the treasure
      door!" dizem que o tesouro fica depois da sala 06_Boss: os baus de perto dela vem primeiro. O mapa tem a pasta Map.Tuneis, e agora o hub passa por
      ela tambem procurando o pergaminho. Mob que morre num golpe nao contava acerto para a posicao de combate, e o hub trocava a posicao boa. O
      Bandit Chief de dentro da dungeon nao muda mais o lugar guardado do boss do mapa aberto.
    v40: modo World boss (Hunt), pedido do Pedro: so os world bosses que dropam algo util. Os drops vem do painel de cada boss no jogo; MEDIDO so o do Elf
      Leader, que mostra Dungeon Key. NAO medido: se os outros paineis tambem listam os drops, que itens sao e os campos deles nas tabelas do jogo.
    v41: pedido do Pedro: na Mana Dungeon, ver se tem o pergaminho antes de matar os NPCs e ir direto nele. O hub passa por todas as salas e corredores sem lutar;
      achou, pega; nao achou, volta para a primeira sala e segue como antes, ainda de olho. NAO medido: se o jogo carrega as salas todas na entrada, se o
      pergaminho ja existe nessa hora ou nasce depois, e se os NPCs das salas acordam com essa passada. O relatorio diz os tres (linha "procura").
    v42: MEDIDO no relatorio da v41 (24/12/2026): 6/6 salas, 37 NPCs e 3 baus, com o TreasureChest dele (atributo Owner com o numero do jogador). A procura antes da
      luta nao rodou: ela ficava desligada quando a dungeon comecava pelo botao. Depois de abrir o bau dele nenhum corredor foi visitado e ele ja estava no mapa
      aberto, e o hub ainda voou para a dungeon por 4 segundos. O jogador tem DungeonPhase ("Treasure" no fim) e DungeonWave (6). Drops: os paineis trazem a
      chance e o nome ("1% Rose"), e as tabelas do jogo dao Stats.Damage, Stats.Magic e Stats.SkillDamage nos acessorios, Damage e Strength nas roupas e
      Type=Material nos materiais. A v41 marcava quase todo boss: contava o icone MagicIcon como dano e material como equipamento.
    v43: o relatorio mostra os itens do jogador (Farm.bag), so leitura. MEDIDO: o atributo Inventory do jogador e uma lista de tabelas com Amount e HotbarSlot. NAO medido:
      o campo que da o nome do item, o que marca o equipado, e os atributos de raca, linhagem e grimorio; o relatorio traz um item cru para acertar isso.
    v44: MEDIDO no relatorio da v43: cada item da mochila tem Item (o nome), Amount, HotbarSlot e uma marca de equipado; o jogador tem CurrentGrimoire, EquippedWeapon,
      WeaponStat, Race e Lineage. Agora so vem marcado o world boss que dropa algo melhor do que o jogador usa no mesmo espaco, ou a Dungeon Key: melhor e ganhar no
      dano ou no atributo do ataque (Magic com o grimorio) sem perder no outro. Roupa aparece em duas tabelas do jogo com numeros diferentes (Furtrim Crimson Pants:
      Damage 3 e 9), e a v43 misturava as duas; vale a que tem Stats, em que o PvpDamage e sempre metade do Damage. NAO medido: para que serve a outra.
    v45: modo Minerar (Mine), pedido do Pedro: so os minerios raros, "diamante, rubi, esmeralda e etc". MEDIDO: a mochila dele tem Coal, Copper Ore, Iron Ore, Silver
      Ore, Gold Ore, Ruby Ore e Esmerald Ore (o jogo escreve assim), e o jogador tem os atributos MiningOresMined, MiningExp e MiningLevel. DA WIKI
      grimoires-era.wiki/mining-guide: a jazida ("Iron Deposit") quebra batendo com a picareta ate a vida dela acabar. NAO medido: nome, pasta e vida da jazida no
      mapa, onde nascem as raras, quanto demoram para voltar, como a picareta vai para a mao e por qual pedido o golpe chega ao servidor. O hub tenta um jeito
      por vez e fica com o que fizer a vida da jazida, a contagem do jogo ou a mochila mudar; o relatorio (linha "Mineracao") traz tudo isso.
    v46: MEDIDO no relatorio da v45 (25/12/2026, PlaceVersion 2767): o modo World boss funciona no jogo (39 abates: Emberbound 8, Stonebound 6, Galebound 6 e outros,
      quase todos em 11 a 17 s; a Crimson Witch Queen, em 122 s); os Archons voltam como "Awakened <nome>"; o Demon Bone Boss volta uns 29 minutos depois de cair.
      Contra ele deu "tempo em 300 s": nenhum golpe contou nesse tempo, e o hub largou o boss vivo por 5 minutos sem avisar. Agora o hub fica enquanto a vida do
      boss cair, seja de quem for o golpe, larga so depois de 2 min 30 sem ela cair, diz por que na tela e volta em 2 minutos ou assim que ela cair de novo.
      NAO medido: por que os golpes nao contaram; a linha "luta:" traz agora a ficha da luta. Jazida: Workspace.OpenWorld.Ores.OreSpot, tag Rock, com MiningOre=Silver,
      MiningActive=true, MiningHealth, MiningMaxHealth e Health=170 e GroundY; o tipo vem do MiningOre. O mapa carrega aos pedacos (StreamingEnabled true). Na mochila,
      Equipped=true e a peca vestida e VanityEquipped=true so a aparencia, que nao conta mais como vestida.
    v47: o Demon Bone Boss, como o Pedro explicou em 25/12/2026: as maos dele caem no chao com um aviso para bater nelas; batendo em cada uma ele deita, e ai perde
      vida. MEDIDO no print dele: o boss dentro de uma bolha, com a vida parada, uma mao no chao e quatro cristais com a placa "CRISTAL" e barra propria. No segundo
      relatorio da v45 ele caiu em 69 s, com o hub batendo so no corpo. Agora, com a vida dele parada, o hub bate na mao que estiver embaixo, depois na outra, e
      experimenta o corpo entre uma volta e outra; quando a cabeca desce ou a vida cai, fica no corpo (Shell). Os cristais so entram se um minuto batendo nas maos
      nao mudar nada; a grimoireseras.wiki/guides/bone-pact (lida em 25/12/2026) cita o objetivo "Break the Soul Crystals". NAO medido: nome e classe das maos, o
      texto do aviso, quanto cada uma aguenta e como o jogo marca que ele deitou; as linhas "protecao:" do relatorio trazem isso. A barra Mastery em portugues
      diz "MÁX", que a v46 nao reconhecia.
    v48: o Pedro jogou a v47 e corrigiu em 26/12/2026: as vezes o jogo pede na tela para quebrar os cristais, e o hub demorava porque ia primeiro nas maos. Agora o
      hub le a tela a cada meio segundo contra o Demon Bone Boss, e o aviso mais novo escolhe o alvo na hora: cristal, mao, ou o corpo quando os cristais acabam. Um
      aviso que aparece no meio troca de alvo. Sem aviso, a ordem e a da v47. NAO medido: o texto do aviso; o hub reconhece as palavras crystal, cristal, hand e mao
      com um verbo de bater ou quebrar, e o relatorio lista os textos que apareceram na luta ("textos novos na tela").
    v49: MEDIDO no print do Pedro (26/12/2026, interface em portugues): o aviso e "Quebre os cristais da alma • 0/4", numa faixa no alto da tela, com o boss em
      95.5k/95.5k e os cristais com a placa "CRISTAL"; a v48 ja reconhece esse texto. No mesmo print o hub dizia "indo até Demon Bone Boss" com o personagem ja
      encostado nele: a luta, e a leitura do aviso, so comecavam a 12 studs do centro do corpo. Agora comecam quando ele encosta no corpo de um boss grande, e a volta
      ate o corpo no meio da luta para se o jogo pedir outra coisa. A conversa dos jogadores nao conta como aviso. NAO medido: o aviso da mao e o texto em ingles.
    v50: pedido do Pedro em 26/12/2026: tela preta, menos FPS e graficos leves para farmar AFK, cada um com o seu botao na aba Inicio. A tela preta mostra o status e o
      botao de voltar. NAO medido: se o Roblox dele aceita desligar o 3D, quanto o PC alivia e se o executor tem setfpscap; a linha "Economia:" do relatorio diz isso.
    v51: pedido do Pedro em 26/12/2026: pegar sozinho os presentes de Natal. Quando um aparece, em qualquer modo, o hub voa ate ele, aperta E e volta ao que estava
      fazendo; no meio de uma luta com boss e dentro da dungeon, nao. As fontes e o que falta medir estao acima de Gift.judge.
      A tela preta passa a cobrir a janela inteira em qualquer escala do hub, na frente de todas as telas, e nao some quando o hub clica num botao.
    v52: relatorio da v51 durante o evento, e pedido do Pedro em 26/12/2026: "foque em presente, depois em boss ou em qualquer outra coisa". A v51 terminava a luta com
      o boss antes e voltava para ele entre um presente e outro, e perdeu os 4 que tentou. Agora larga tudo assim que um presente aparece e so volta quando acabam.
      Escolhe pelo que da para alcancar fechado, espera embaixo do que ainda esta caindo e, sem nenhum que compense, anda com o treno.
    v53: pedidos do Pedro em 26/12/2026: nunca mais seguir o treno (na v52 ele ia atras do Papai Noel com varios presentes no chao); o dourado sempre primeiro; e de alguns presentes saem uns "Papai Noel do mal" que atacam e
      dao doce. O hub mata todos antes do proximo presente e pega o que cair. O nome deles nao foi medido: ver Gift.evil.
    v54: o Pedro disse em 26/12/2026 que no Demon Bone Boss o hub ainda ia nas maos em vez dos cristais. Agora cristal de pe vem primeiro, com ou sem aviso na tela, e
      depois o corpo. Se o cristal nao perder a barra, vai nas maos e tenta de novo mais tarde.
    v55: o Pedro pediu em 26/12/2026 para arrancar as maos do Demon Bone Boss: o hub nunca mais vai nelas nem bate nelas. Alem de escolher as maos como alvo, ate a v54
      ele podia seguir uma sem querer: a peca mais alta do boss servia de "cabeca" para saber se ele deitou, e uma mao erguida que cai no chao passava por ela. Agora
      ficam so os cristais e o corpo; com cristal que nao quebra, bate no corpo e tenta o cristal de novo mais tarde.
    v56: o Pedro disse em 26/12/2026 que o hub voa demais pelo script em vez da vassoura. No codigo, trecho de menos de 150 studs nunca usava a vassoura, e um R que
      nao montasse entregava pelo menos 15 s de viagem ao voo do script (ate 300 s depois de varias falhas). Agora ela vale a partir de 80 studs e leva ate 25 a 55
      do destino; se o R falhar ou ela cair, o hub espera parado e monta de novo, e o voo do script so entra depois de tres falhas seguidas. Com chat ou cena na
      tela ele tambem espera, em vez de sair voando. A opcao da vassoura volta ligada uma vez. NAO medido: qual desses casos acontecia com ele.
    v57: pedido do Pedro em 26/12/2026: "quero usar o voo de vassoura para tudo, ate para bater". O hub fica montado nos trechos curtos, na espera e na luta. A vassoura so
      anda para onde a camera olha, com W e Q, entao colado no mob e nos trechos curtos quem poe o personagem no lugar continua sendo o hub, com ele montado. So desce para o que
      usa a mao: prompt, clique, tecla de etapa e picareta, e no ponto de missao que nao contar com ele montado. NAO medido: se o jogo aceita golpe montado. O hub mede: sem acerto em 2,5 s ele desce; se a pe acertar da
      mesma posicao, luta a pe ate o fim da sessao e avisa. A linha "Luta na vassoura" do relatorio diz o resultado.
    v58: pedido do Pedro em 26/12/2026: tirar o voo do script do codigo. MEDIDO no video e no relatorio da v55 do amigo dele: fora da vassoura, o hub levava o personagem de mob em
      mob pelo ar; 2 de 4 viagens chegaram, a 107 studs por segundo. Agora, fora da vassoura, o hub so anda a pe (Humanoid:MoveTo), nunca escreve a posicao; a unica excecao e subir
      ate a superficie se ele cair da vassoura dentro do chao. Mais de 40 studs e sempre W e Q. Sairam a opcao de viajar sem ela, a subida e a travessia de parede pelo script. O que
      ficou, SO montado: encostar no destino (o fim da viagem) e acompanhar o mob na luta, porque W e Q nao param num ponto. Se ela trava, solta, sobe e tenta de novo.
      MEDIDO no relatorio da v58: 3 viagens, 2 chegaram, 41 acertos montado e 0 puxoes. Golpe montado conta.
    v59: MEDIDO no mesmo relatorio: etapa "Defeat Shriek Bats 0/6", QuestAlvoNome "Shriek Bat", e o hub matou 5 "Bat" sem contar nenhum. Sem um Shriek Bat carregado
      por perto ele so conhecia o nome "Bat", que tambem esta no texto. Agora o nome que o jogo da vale mais que o pedaco, e a procura comeca no ponto QuestAlvo,
      que era descartado porque o texto da etapa tem o verbo. NAO medido: se QuestAlvo vem preenchido nessa etapa; a linha "Alvo dado pelo jogo" mostra o valor lido.
]]

local VERSION = 59
-- GameId e PlaceId confirmados pelo relatorio dentro do jogo.
local GAME = { GameId = 10770749098, PlaceId = 120299741604934 }
-- Nomes medidos no jogo, PlaceVersion 2762.
local NAMES = { Mobs = "Npcs", Givers = "QuestGivers", GiverSuffix = " Quest Giver", Level = "PlayerLevel", Vitals = "Vitais", Mastery = "Mastery",
    Attack = { "Rep_Core", "Remotes", "Combat", "Attack" }, -- RemoteEvent em ReplicatedStorage, sem argumentos (PlaceVersion 2762)
    GrimoireOut = "GrimoireOut", MasteryXp = { "MagicMastery", "MagicMasteryXP", "CombatMastery", "CombatMasteryXP" },
    -- RemoteFunctions que o servidor chama para saber onde o jogador mira (so os nomes foram medidos; ver Combat.hookAim)
    Aim = { { "Rep_Core", "Remotes", "MousePosition" }, { "Rep_Core", "Remotes", "Magic", "MousePosition" } },
    Guide = "QuestGuide", -- "Mob:Water Wizard", "Tags:ESC_C1_Wagon"
    Panels = "BossIndicators", Active = "ActiveQuests", -- JSON: [{"Step":"Light the holy braziers 0/3","Id":"STORY_5_1","Guide":"Tags:SO_C5_Beacons",...}]
    QuestPos = "QuestAlvo", QuestText = "QuestAlvoNome", Escort = "EscortReady", InCombat = "InCombat",
    Gifts = "ChristmasGifts" } -- em Workspace (PlaceVersion 2769)

------------------------------------------------------------------------------------------------
-- Rota de missoes, medida nas placas dos NPCs (PlaceVersion 2762). World.readRoute le as placas de novo ao abrir, entao
-- quantidade ou NPC que mudar numa atualizacao entra sozinho.
------------------------------------------------------------------------------------------------
local ROUTE = {
    { level = 1, top = 9, giver = "Bandit Hunter", model = "Bandit Quest Giver", mobs = { "Bandit" }, count = 7 },
    { level = 10, top = 19, giver = "Road Warden", model = "Bandit Scout Quest Giver", mobs = { "Bandit Scout" }, count = 8 },
    { level = 16, giver = "Bandit Chief Hunter", model = "Bandit Boss Quest Giver", mobs = { "Bandit Chief" }, count = 1, boss = true },
    { level = 20, top = 29, giver = "Caravan Guard", model = "Bandit Brute Quest Giver", mobs = { "Bandit Brute" }, count = 8 },
    { level = 26, giver = "Village Elder", model = "Rogue Mage Quest Giver", mobs = { "Rogue Mage" }, count = 1, boss = true },
    { level = 30, top = 39, giver = "Apprentice Knight", model = "Bandit Mage Quest Giver", mobs = { "Bandit Mage" }, count = 9 },
    { level = 40, top = 49, giver = "Kikawa Guard", model = "Bandit Veteran Quest Giver", mobs = { "Bandit Veteran" }, count = 9 },
    { level = 46, giver = "Knight Recruiter", model = "Bandit Warlord Quest Giver", mobs = { "Bandit Warlord" }, count = 1, boss = true },
    { level = 50, top = 59, giver = "Capital Patrol", model = "Bandit Raider Quest Giver", mobs = { "Bandit Raider" }, count = 10 },
    { level = 60, top = 69, giver = "Capital Gatekeeper", model = "Bandit Elite Quest Giver", mobs = { "Bandit Elite" }, count = 10 },
    { level = 70, top = 89, giver = "Farmer", model = "Boar Quest Giver", mobs = { "Boar" }, count = 7 },
    { level = 80, giver = "Old Farmer", model = "Boar Boss Quest Giver", mobs = { "Boar Boss" }, count = 1, boss = true },
    { level = 90, top = 149, giver = "Mage Warden", model = "Corrupted Wizard Quest Giver", mobs = { "Corrupted Wizard" }, count = 7 },
    { level = 150, top = 269, giver = "Outpost Captain", model = "Orc Quest Giver", mobs = { "Orc" }, count = 7 },
    { level = 200, giver = "Veteran Captain", model = "Orc King Quest Giver", mobs = { "Orc King" }, count = 1, boss = true },
}
for _, e in ipairs(ROUTE) do e.id = e.mobs[1] end

-- Bosses que ja aparecem na lista da aba Boss. "Witch Matron" foi medido no jogo (v10); os outros nomes e niveis sao de
-- grimoires-era.wiki/bosses, lido em 22/12/2026, e nao foram conferidos no jogo. Os que o hub vir vivos entram sozinhos.
-- also: outra forma do mesmo boss; every: segundos entre um nascimento e outro, segundo a wiki; into: em quem ele se transforma (dito pelo Pedro).
local BOSSES = {
    { name = "Bandit Chief", level = 16 }, { name = "Rogue Mage", level = 26 }, { name = "Grimoire Thief", level = 30 },
    { name = "Bandit Warlord", level = 46 }, { name = "Boar Boss", level = 80 }, { name = "Orc King", level = 200 },
    { name = "Orc Warlord" }, { name = "Earth Knight Captain", level = 620 }, { name = "Witch Matron" }, { name = "Witch Queen", level = 1000 },
    { name = "Elf Leader", also = "Corrupted Elf Leader", every = 1200, into = "Hollow King" },
}

-- Marcados como ativos em robloxden.com/game-codes/grimoires-era-62y4 (mesmo PlaceId), lido em 23/12/2026; so os cinco primeiros
-- tambem estao ativos em progameguides.com, e o NewEventSoon e o XmasExp dao 2 horas de XP em dobro. O jogo pede entrar no grupo do
-- Roblox para resgatar.
local CODES = { "RELEASE!!", "5MVisits!!", "5.5MVisits!!", "Sorry4Shutdown", "NewEventSoon??", "XmasExp", "UPDATE5!", "6.5KCCU!", "SorryForShutdown4",
    "SORRYFORDELAYUPD5", "4.5MVISITS", "2KTIKTOK", "Update1.2!", "Update1.1!", "HotFixUP1", "AntiMagicFix", "5KFavs", "4KFavs", "3KFavs", "3KLikes",
    "PATCHFIX", "BladeM1FIX", "SORRYFORDELAY", "UPDATE1" }
-- Dao XP em dobro por tempo: um por vez, para o tempo de um nao correr junto com o do outro.
local EXP_CODES = { ["NewEventSoon??"] = true, XmasExp = true, UPDATE1 = true }

local DEFAULT_CONFIG = {
    Farm = {
        Mode = "Auto",      -- "Auto" (missao pelo nivel) | "Current" (a missao que esta na tela) | "Mobs" (so mata) | "Boss" (so o boss escolhido) | "World" (world bosses) | "Mine" (minerios)
        Boss = "",          -- modo "Boss": o nome escolhido na aba Boss
        World = {},         -- modo "World": { ["Elf Leader"] = true ou false } so para quem o jogador marcou ou desmarcou; o resto segue Hunt.useful
        WorldFill = true,   -- modo "World": sem nenhum vivo, faz a missao atual; false = espera no lugar do proximo
        Ores = {},          -- modo "Mine": { Ruby = true ou false } so para o que o jogador marcou ou desmarcou; o resto segue Mine.rare
        MineFill = true,    -- modo "Mine": sem minerio marcado a vista, faz a missao atual; false = espera
        Mobs = {},          -- modo "Mobs": { ["Bandit"] = true }
        ExtraMobs = "",     -- nomes extras separados por virgula
        LootChests = false,
        BossChests = true,  -- bau que aparece quando um boss morre
        FreeMouse = true,   -- nunca move nem clica com o mouse: ataque pelo pedido do jogo, dialogo por funcao ou tecla
        MouseWhenAway = true, -- com o mouse livre: usa o mouse so em minijogo de clique e so depois de Input.AWAY segundos sem o jogador mexer em nada
        Stuck = "Mobs",     -- etapa que nao anda: "Mobs" (mata mobs do nivel e volta nela depois) | "Boss" (caca o boss escolhido) | "Stay" (insiste)
        LootRadius = 30,
        BossHunt = false,   -- modos "Auto" e "Current": entre um abate e outro, mata tambem os bosses do nivel do jogador que estiverem vivos
        BossEvery = 10,     -- minutos ate cacar o mesmo boss de novo
        ScrollFirst = true, -- na Mana Dungeon, procura o pergaminho em tudo antes de lutar
        Gifts = true,       -- evento de Natal: presente vem antes de tudo, menos da dungeon
        Dungeon = true,     -- dentro da Mana Dungeon: mata os NPCs e pega o pergaminho de espirito
    },
    Quest = { Level = 0, AutoRepeat = true, Bosses = true, -- Level 0 = ler do jogo
        BossFill = true, -- missao de boss com ele morto: faz a ultima missao comum ate ele nascer
        NextUp = true }, -- modo "Current": terminou a missao e o nivel ja serve para uma maior que o hub conhece: vai para ela
    Move = { FlySpeed = 300, FlyAltitude = 40, FlyPosition = "Glue", FlyHeight = 5, -- "Glue" | "Above" | "Side" | "Under"
    }, -- FlySpeed: so para encostar no destino e no mob, montado
    Combat = {
        Range = 7, Interval = 0.15,
        HitBack = true,     -- revida em quem bater no personagem, player ou NPC
        AutoStance = true,  -- mede as posicoes em volta do mob e fica com a que mais acerta
        Slot = "2",         -- "None" | "1" (arma) | "2" (grimorio: M1 e skills acertaram com ele no video)
        Best = "",          -- "slot/posicao" que mais acertou (salvo sozinho pela calibragem)
        Way = "Remote",     -- "Remote" (pedido de ataque do jogo) | "Click"; troca sozinho se um nao acertar em posicao nenhuma
        Skills = false, SkillKeys = { Z = true, X = true, C = true, V = true }, SkillInterval = 1.5, SkillRange = 25,
    },
    Safety = { RestBelow = 0, ResumeAt = 80, MaxDeaths = 0, -- RestBelow e MaxDeaths 0 = nunca
        StopAfterMin = 0, AntiAfk = true },
    Esp = { Targets = false, Bosses = false, Givers = false, Distance = 600 },
    Eco = { Black = false, Fps = 0, Light = false }, -- tela preta; limite de FPS (0 = nao mexe); graficos leves
    UI = { Scale = 1, StatusBar = true, Minimized = false },
    Codes = { Tried = {}, Auto = true },
    Prize = { Auto = true }, -- pega sozinho as recompensas gratis (passe, conquistas, missoes diarias)
    Rev = 0,                -- versao que gravou a config (Store.load ajusta valores antigos)
    Places = {},            -- [PlaceId] = { givers = { nome = {x,y,z} }, mobs = { nome = {x,y,z} } }
}

------------------------------------------------------------------------------------------------
-- Servicos e estado
------------------------------------------------------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = { service = game:GetService("VirtualInputManager"), at = -99 } -- at: quando o hub apertou por ultimo
for _, n in ipairs({ "SendKeyEvent", "SendMouseMoveEvent", "SendMouseButtonEvent" }) do
    VirtualInputManager[n] = function(self, ...)
        self.at = os.clock()
        return self.service[n](self.service, ...)
    end
end
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")
local LocalPlayer = Players.LocalPlayer

local env = (getgenv and getgenv()) or _G
do -- so vale o hub que esta neste servidor: o de antes de uma troca de place ja morreu
    local old = env.__GrimoiresHub
    if old and (old.Job == nil or old.Job == game.JobId) then
        if old.Auto and os.clock() - old.Auto < 60 then return end -- acabou de reabrir sozinho depois de uma troca de place
        if old.Unload then pcall(old.Unload) end
    end
end

local State = {
    running = true, farming = false, status = "Parado", hint = nil,
    kills = 0, missions = 0, farmStart = 0, farmTime = 0,
    quest = nil,          -- { entry, mob, cur, max, source = "tela"|"contado", done, doneAt, since }
    blocked = {},         -- [entry.id] = os.clock() ate quando pular
    deaths = {}, entryDeaths = {},
    connections = {}, hubFrames = {}, spiral = {},
    repeatAt = -100, chests = 0, chestLog = {}, faults = {},
    skipMob = {},         -- mobs inalcancaveis -> ate quando pular
}

-- Erro interno vai para o relatorio: o console do executor quase nunca e visto.
function State.fault(where, err)
    warn(("[Grimoires Hub] %s: %s"):format(where, tostring(err)))
    for _, f in ipairs(State.faults) do if f.where == where and f.err == tostring(err) then f.n += 1; return end end
    if #State.faults < 8 then table.insert(State.faults, { where = where, err = tostring(err), n = 1 }) end
end

local function connect(signal, fn)
    local c = signal:Connect(fn)
    table.insert(State.connections, c)
    return c
end

local function notify(msg)
    pcall(function() StarterGui:SetCore("SendNotification", { Title = "Grimoires Hub", Text = msg, Duration = 6 }) end)
end

------------------------------------------------------------------------------------------------
-- Logica pura (sem acesso ao jogo: verificada em tests/)
------------------------------------------------------------------------------------------------
local Logic = {}

function Logic.trim(s) return (string.gsub(s, "^%s*(.-)%s*$", "%1")) end

-- Tira tags e acentos (a interface do jogo pode estar em portugues); o que sobrar fora do ASCII vira espaco.
local ACCENTS = {}
for base, list in pairs({ a = "áàâã", e = "éê", i = "í", o = "óôõ", u = "úü", c = "ç", A = "ÁÀÂÃ", E = "ÉÊ", I = "Í", O = "ÓÔÕ", U = "ÚÜ", C = "Ç" }) do
    for _, code in utf8.codes(list) do ACCENTS[utf8.char(code)] = base end
end
function Logic.plain(s)
    s = string.gsub(tostring(s), "<[^>]->", " ")
    s = string.gsub(s, "[\194-\244][\128-\191]+", function(ch) return ACCENTS[ch] or " " end)
    return s
end
local foldCache, foldCount = {}, 0
function Logic.fold(raw)
    local s = foldCache[raw]
    if s then return s end
    s = Logic.trim((string.gsub(string.lower(Logic.plain(raw)), "%s+", " ")))
    foldCount += 1
    if foldCount > 4000 then foldCache, foldCount = {}, 0 end
    foldCache[raw] = s
    return s
end

local function singular(w)
    if string.find(w, "[dt]ores$") then return string.sub(w, 1, -3) end -- batedores -> batedor
    if string.sub(w, -3) == "oes" then return string.sub(w, 1, -4) .. "ao" end -- ladroes -> ladrao
    if string.sub(w, -3) == "men" then return string.sub(w, 1, -4) .. "man" end
    if #w > 3 and string.sub(w, -1) == "s" and string.sub(w, -2) ~= "ss" then return string.sub(w, 1, -2) end
    return w
end

-- "Bandit Scouts [Lv. 10]", "BanditScout-1a2b3c4d-..." e "<b>bandit scout</b>" viram "bandit scout".
local keyCache, keyCount = {}, 0
function Logic.key(raw)
    raw = tostring(raw)
    if keyCache[raw] then return keyCache[raw] end
    local s = Logic.plain(raw)
    s = string.gsub(s, "%-%x%x%x%x%x%x%x%x%-[%x%-]*$", " ")
    s = string.gsub(s, "(%l)(%u)", "%1 %2")
    s = " " .. string.lower(s)
    s = string.gsub(s, "%f[%a]lvl?%.?%s*%d+", " ")
    s = string.gsub(s, "%f[%a]nv%.?%s*%d+", " ")
    s = string.gsub(s, "%f[%a]level%s*%d+", " ")
    s = string.gsub(s, "%f[%a]nivel%s*%d+", " ")
    s = string.gsub(s, "[%d%p]", " ")
    local words = {}
    for w in string.gmatch(s, "%S+") do table.insert(words, singular(w)) end
    keyCount += 1
    if keyCount > 4000 then keyCache, keyCount = {}, 0 end -- plaquinhas de vida geram textos sem fim
    keyCache[raw] = table.concat(words, " ")
    return keyCache[raw]
end

function Logic.matchesAny(name, list)
    local k = Logic.key(name)
    if k == "" then return false end
    for _, target in ipairs(list) do if Logic.key(target) == k then return true end end
    return false
end

-- Nome mais longo da lista que aparece (palavras inteiras) no texto: "Bandit Scouts" nunca vira "Bandit".
function Logic.findName(text, names)
    local hay = " " .. Logic.key(text) .. " "
    local best, bestLen
    for _, n in ipairs(names) do
        local k = Logic.key(n)
        if k ~= "" and (not bestLen or #k > bestLen) and string.find(hay, " " .. k .. " ", 1, true) then
            best, bestLen = n, #k
        end
    end
    return best
end

-- told: o nome que o jogo da ao alvo da etapa ("Shriek Bat"). Se ele esta no texto e so acrescenta palavras antes do nome achado ("Bat"), o alvo e ele, e nao
-- o mob comum.
function Logic.fullName(text, found, told)
    if not found or type(told) ~= "string" then return found end
    local long, short = Logic.key(told), Logic.key(found)
    if #long <= #short or string.sub(long, -#short - 1) ~= " " .. short or Logic.objective(told) then return found end
    if not string.find(" " .. Logic.key(text) .. " ", " " .. long .. " ", 1, true) then return found end
    return Logic.trim((string.gsub(Logic.plain(told), "%s*[%(%[]?%d+%s*/%s*%d+[%)%]]?%s*$", "")))
end

function Logic.parseCount(text)
    local a, b = string.match(string.gsub(text, "<[^>]->", ""), "(%d+)%s*/%s*(%d+)")
    a, b = tonumber(a), tonumber(b)
    if not a or b < 1 or b > 999 then return nil end
    return a, b
end

-- Objetivos que nao sao de matar (falar, coletar, minerar) sao ignorados.
function Logic.isKillText(text)
    local k = " " .. Logic.key(text) .. " "
    for _, w in ipairs({ "talk", "speak", "collect", "gather", "mine", "deliver", "return",
        "fale", "converse", "colete", "minere", "entregue", "volte", "retorne" }) do
        if string.find(k, " " .. w .. " ", 1, true) then return false end
    end
    return true
end

local VERBS = {
    talk = { "fale com ", "converse com ", "volte para ", "volte ate ", "retorne para ", "retorne a ", "retorne ao ",
        "talk to ", "talk with ", "speak to ", "speak with ", "return to ", "report to ", "report back to ", "go back to ", "meet with ", "meet ",
        "encontre-se com ", "apresente-se a ", "apresente-se ao " },
    kill = { "derrote ", "mate ", "elimine ", "cace ", "espante ", "afugente ", "expulse ", "enfrente ", "venca ", "ataque ", "destrua ",
        "acabe com ", "derrube ", "aniquile ", "extermine ", "abata ", "defeat ", "kill ", "slay ", "hunt ", "eliminate ", "drive off ", "fight ", "beat ", "destroy ", "clear ",
        "take down ", "take out ", "wipe out ", "finish off ", "vanquish ", "repel " },
    defend = { "escolte ", "proteja ", "defenda ", "escort ", "protect ", "defend ", "guard " },
    other = { "colete ", "pegue ", "reuna ", "va ate ", "va para ", "siga ", "encontre ", "procure ", "investigue ", "minere ", "entregue ",
        "liberte ", "resgate ", "salve ", "solte ", "abra ", "use ", "interaja com ", "examine ", "inspecione ", "chegue ", "visite ",
        "ative ", "recupere ", "quebre ", "break ", "smash ", "shatter ", "leve ", "traga ", "entre ", "explore ", "localize ",
        "free ", "rescue ", "save ", "release ", "open ", "interact with ", "inspect ", "visit ",
        "activate ", "recover ", "bring ", "take ", "enter ", "locate ",
        "collect ", "gather ", "go to ", "follow ", "find ", "search ", "investigate ", "mine ", "deliver ", "reach ",
        "harvest ", "chop ", "pick up ", "pick ", "obtain ", "light ", "lift ", "carry ", "place ", "wait ", "survive ", "meditate ", "train ", "accompany ",
        "colha ", "corte ", "junte ", "recolha ", "acenda ", "levante ", "carregue ", "coloque ", "espere ", "aguarde ", "sobreviva ", "medite ", "treine ",
        "acompanhe ", "atravesse " },
}
-- "Fale com o Guardiao da Estrada" -> "talk", "guardiao da estrada". Texto que nao comeca por verbo de missao -> nil.
function Logic.objective(text)
    local t = string.gsub(Logic.fold(text), "^[^%a]+", "")
    local kind, verb
    for k, list in pairs(VERBS) do -- o verbo mais longo manda: "take down" e de matar, "take" e de pegar
        for _, v in ipairs(list) do
            if (not verb or #v > #verb) and string.sub(t, 1, #v) == v then kind, verb = k, v end
        end
    end
    if not kind then return nil end
    local subject = string.gsub(string.sub(t, #verb + 1), "^%a+ ", function(w)
        return (w == "o " or w == "a " or w == "os " or w == "as " or w == "the ") and "" or w
    end)
    subject = string.gsub(subject, "%s*[%(%[]?%d+%s*/%s*%d+[%)%]]?$", "")
    if #subject < 2 then return nil end
    return kind, subject
end

-- A mesma palavra nos dois idiomas: a etapa pode vir em portugues e o objeto em ingles ("Enoki Mushroom").
local SAME = { cogumelo = "mushroom", trigo = "wheat", madeira = "wood", lenha = "wood", tronco = "wood", log = "wood", stump = "wood", toco = "wood", tree = "wood", minerio = "ore", ferro = "iron", carvao = "coal",
    cobre = "copper", prata = "silver", ouro = "gold", erva = "herb", flor = "flower", flore = "flower", peixe = "fish", pedra = "stone", maca = "apple",
    caixa = "crate", caixote = "crate", suprimento = "supply", supplie = "supply", pagina = "page", pergaminho = "scroll", carta = "letter", jazida = "deposit",
    deposito = "deposit", veio = "vein", cristal = "crystal", cristai = "crystal", folha = "leaf", leave = "leaf", semente = "seed", fruta = "fruit", berrie = "berry" }
local SMALL = { the = true, ["and"] = true, old = true, dos = true, das = true, com = true, para = true, uma = true, ["for"] = true, from = true, with = true }
-- Quantas palavras de `name` estao em `text`, e quantas ele tem: "Collect mushrooms" e "Enoki Mushroom" -> 1, 2.
function Logic.share(text, name)
    local hay, hit, all = " ", 0, 0
    for w in string.gmatch(Logic.key(text), "%S+") do hay ..= (SAME[w] or w) .. " " end
    for w in string.gmatch(Logic.key(name), "%S+") do
        if #w >= 3 and not SMALL[w] then
            all += 1
            if string.find(hay, " " .. (SAME[w] or w) .. " ", 1, true) then hit += 1 end
        end
    end
    return hit, all
end

local function wordSet(s)
    local set = {}
    for w in string.gmatch(s, "%S+") do set[w] = true end
    return set
end
-- Acao de um prompt de coleta. MEDIDO: 'Gather' (cogumelo). Da wiki, sem medicao: 'Chop' (toco) e 'Recover' (caixa roubada).
local GATHER = wordSet("gather harvest pick collect chop recover mine take grab cut dig loot colher coletar pegar recolher recuperar cortar minerar apanhar")
local COLLECT = wordSet("collect gather harvest pick get obtain find bring take recover chop cut acquire retrieve colete pegue reuna junte colha apanhe recolha recupere corte traga obtenha encontre consiga")
function Logic.isGather(action)
    for w in string.gmatch(Logic.key(action), "%S+") do if GATHER[w] then return true end end
    return false
end
function Logic.firstWord(text) return string.match(Logic.fold(text), "%a+") or "" end
function Logic.isCollect(text) return COLLECT[Logic.firstWord(text)] == true end

-- Etapas que pedem um jeito proprio de agir, pelo verbo: "follow" | "wait" | "mine" | "buy". As outras -> nil.
local WAYS = { follow = wordSet("siga follow acompanhe accompany persiga chase tail"), buy = wordSet("compre buy purchase"), mine = wordSet("minere mine extraia"),
    wait = wordSet("espere aguarde wait sobreviva survive medite meditate resista endure descanse rest") }
function Logic.stepWay(text)
    local first = Logic.firstWord(text)
    for way, set in pairs(WAYS) do if set[first] then return way end end
    if COLLECT[first] and (Logic.share(text, "ore")) > 0 then return "mine" end
    return nil
end

-- "Reach level 950", "Alcance o nivel 950" -> 950.
local GROW = wordSet("reach get hit become be level alcance atinja chegue suba seja fique")
function Logic.needLevel(text)
    local f = Logic.fold(text)
    if not GROW[Logic.firstWord(text)] then return nil end
    return tonumber(string.match(f, "%f[%a]level%s+(%d+)") or string.match(f, "%f[%a]nivel%s+(%d+)") or string.match(f, "%f[%a]lvl?%.?%s*(%d+)"))
end

-- O que a etapa manda apertar: a tecla escrita no texto ("Press M to open the menu"), "skill" ou "arma".
-- As teclas de esquivar, bloquear e correr sao da wiki grimoires-era.wiki/beginner-guide, sem medicao.
function Logic.stepKey(text)
    local key, how = Logic.keyHint(text)
    if key and key ~= "Mouse" then return key, how end
    local words = wordSet(Logic.key(text))
    local function any(list) for w in pairs(wordSet(list)) do if words[w] then return true end end return false end
    if any("use cast lance conjure solte") and any("skill habilidade magia magic spell feitico") then return "skill", "tap" end
    if any("equip draw equipe saque empunhe segure hold") and any("grimoire grimorio weapon arma sword espada") then return "arma", "tap" end
    if any("dash dodge esquive") then return "Q", "tap" end
    if any("block bloqueie") then return "F", "hold" end
    if any("sprint corra") then return "LeftShift", "hold" end
    return nil
end

-- Verbos que pedem um mob ou um objeto ("Destrua os cristais amaldicoados", no video, e um objeto com minijogo de anel).
function Logic.breaks(text)
    local t = string.gsub(Logic.fold(text), "^[^%a]+", "")
    for _, v in ipairs({ "destrua ", "destroy ", "quebre ", "break ", "smash ", "shatter " }) do
        if string.sub(t, 1, #v) == v then return true end
    end
    return false
end

-- "Mission 1452m", "Missao 1,452 m" ou "Quest 1.4km" -> metros.
function Logic.markerDistance(text)
    local word, n, unit = string.match(Logic.fold(text), "^(%a+)%s*:?%s*(%d[%d%.,]*)%s*(k?m)$")
    if word ~= "mission" and word ~= "missao" and word ~= "quest" and word ~= "objective" and word ~= "objetivo" then return nil end
    if unit == "km" then
        n = tonumber((string.gsub(n, ",", ".")))
        return n and n * 1000
    end
    return tonumber((string.gsub(n, "[%.,]", "")))
end

-- Nivel escrito na tela. O segundo retorno diz se veio da barra de XP ("Nivel 60 . 3.7M / 4.1M"), a fonte mais confiavel.
function Logic.levelFromText(text)
    local s = string.gsub(Logic.fold(text), "(%d),(%d%d%d)", "%1%2")
    local word, n, rest = string.match(s, "^(%a+)%.?%s*:?%s*(%d+)(.*)$")
    if word ~= "nivel" and word ~= "level" and word ~= "lv" and word ~= "lvl" then return nil end
    if rest == "" then return tonumber(n), false end
    if string.find(rest, "%d.*/.*%d") then return tonumber(n), true end
    return nil
end

-- Ajusta d = c + gx.x + gz.z nas amostras { x, z, d }. O objetivo fica na direcao -(gx, gz) e o tamanho do vetor
-- diz quantos "metros" da tela valem 1 stud. nil quando as amostras estao em linha ou nao fazem sentido.
function Logic.gradient(samples)
    local n, mx, mz, md = #samples, 0, 0, 0
    if n < 3 then return nil end
    for _, p in ipairs(samples) do mx += p.x / n; mz += p.z / n; md += p.d / n end
    local xx, zz, xz, xd, zd = 0, 0, 0, 0, 0
    for _, p in ipairs(samples) do
        local x, z, d = p.x - mx, p.z - mz, p.d - md
        xx += x * x; zz += z * z; xz += x * z; xd += x * d; zd += z * d
    end
    local det, trace = xx * zz - xz * xz, xx + zz
    local spread = (trace - math.sqrt(math.max(trace * trace - 4 * det, 0))) / 2 -- menor autovalor: abertura fora da linha
    if spread < 6 then return nil end
    local gx, gz = (xd * zz - zd * xz) / det, (zd * xx - xd * xz) / det
    local k = math.sqrt(gx * gx + gz * gz)
    if k < 0.12 or k > 1.6 then return nil end
    return gx, gz, k
end

-- Missao mais alta que o nivel permite. o = { bosses, blocked, now, known = function(entry) }
function Logic.pickQuest(route, level, o)
    local best
    for _, e in ipairs(route) do
        if e.level <= level and (o.bosses or not e.boss) and (o.blocked[e.id] or 0) <= o.now
            and (not o.known or o.known(e)) and (not best or e.level > best.level) then
            best = e
        end
    end
    return best
end

-- Botoes que o hub nunca aperta (compras, gastos, coisas que apagam progresso e a ida para a camara AFK).
function Logic.isSafeButton(text)
    local s = Logic.fold(text)
    for _, w in ipairs({ "robux", "r$", "buy", "purchase", "comprar", "gamepass", "reset", "sell", "delete", "spin",
        "afk", "ignore", "decline", "cancel", "vender", "resetar", "redefinir", "excluir", "girar", "ignorar", "recusar", "loja", "shop" }) do
        if string.find(s, w, 1, true) then return false end
    end
    return true
end

function Logic.isAfk(text) return string.find(Logic.fold(text), "%f[%a]afk%f[%A]") ~= nil end

-- Texto de um botao sem o atalho de teclado: "1 ACEITAR", "[1] Aceitar" e "ACEITAR 1" -> "aceitar", "1".
function Logic.choice(text)
    local f = Logic.fold(text)
    local digit, rest = string.match(f, "^[%[%(]?(%d)[%]%)%.:]*%s+(.+)$")
    if not digit then rest, digit = string.match(f, "^(.+)%s+[%[%(]?(%d)[%]%)]?$") end
    if digit == "0" then digit = nil end -- "ALL 0": contador, nao numero de opcao
    rest = string.gsub(rest or f, "%s*%(espaco%)$", "")
    rest = string.gsub(rest, "%s*%(space%)$", "")
    return (string.gsub(rest, "[%.!>]+%s*$", "")), digit
end

-- Indice do primeiro texto que casa, na ordem de prioridade das palavras.
function Logic.pickButton(texts, words)
    for _, w in ipairs(words) do
        for i, t in ipairs(texts) do
            if Logic.isSafeButton(t) and Logic.trim((Logic.choice(t))) == w then return i end
        end
    end
    return nil
end

-- Opcao de dialogo desconhecida: a primeira segura que tenha texto e nao feche a conversa.
function Logic.pickAnyChoice(texts)
    local closing = { button = true, fechar = true, close = true, sair = true, leave = true, exit = true, nao = true, no = true, bye = true, tchau = true, x = true }
    for i, t in ipairs(texts) do
        local f = Logic.fold(t)
        if #f >= 2 and string.find(f, "%a%a") and Logic.isSafeButton(t) and not closing[string.match(f, "%a+")] then return i end
    end
    return nil
end

-- Placa de quem da missao: "Quest 60~69\nBandit Elite x10" ou "Boss Lv 26\nRogue Mage".
function Logic.questSign(text)
    local head, body = string.match(string.gsub(tostring(text), "<[^>]->", ""), "^%s*([^\n]+)\n%s*([^\n]+)")
    if not head then return nil end
    local lo, hi = string.match(head, "(%d+)%s*[~%-]%s*(%d+)")
    local boss = lo == nil
    lo = lo or string.match(head, "(%d+)%s*$")
    if not lo then return nil end
    local mob, count = string.match(string.gsub(body, "×", "x"), "^(.-)%s*x(%d+)%s*$")
    return { level = tonumber(lo), top = tonumber(hi), mob = Logic.trim(mob or body), count = tonumber(count) or 1, boss = boss }
end

-- "20 / 1.7k" -> 20, 1700.
-- Relogio do jogo em segundos: '14:45', '1:02:03' ou '50s'.
function Logic.clock(text)
    local h, m, sec = string.match(text, "^%s*(%d+):(%d+):(%d+)%s*$")
    if h then return h * 3600 + m * 60 + sec end
    m, sec = string.match(text, "^%s*(%d+):(%d+)%s*$")
    if m then return m * 60 + sec end
    return tonumber(string.match(text, "^%s*(%d+)%s*s%s*$"))
end

function Logic.vital(text)
    local units = { k = 1e3, m = 1e6, b = 1e9 }
    local a, ua, b, ub = string.match(string.gsub(string.lower(tostring(text)), ",", ""), "^%s*([%d%.]+)%s*([kmb]?)%s*/%s*([%d%.]+)%s*([kmb]?)%s*$")
    a, b = tonumber(a), tonumber(b)
    if not a or not b or b <= 0 then return nil end
    return a * (units[ua] or 1), b * (units[ub] or 1)
end

-- Todas as palavras de `name` aparecem em `text`: "Torn Grimoire Page" em "Collect the torn grimoire pages".
function Logic.hasWords(text, name)
    local hay, n = " " .. Logic.key(text) .. " ", 0
    for w in string.gmatch(Logic.key(name), "%S+") do
        n += 1
        if not string.find(hay, " " .. w .. " ", 1, true) then return false end
    end
    return n > 0
end

-- Dois nomes da mesma missao: "Hollow King", "Vaelith, the Hollow King" e "Hollow King Quest Giver". Uma palavra solta so vale em nome com virgula
-- ("Naga, the Ex Specs Master"), para "Orc" nao virar "Orc King".
function Logic.sameQuest(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then return false end
    a, b = string.gsub(a, " Quest Giver$", ""), (string.gsub(b, " Quest Giver$", ""))
    local ka, kb = Logic.key(a), Logic.key(b)
    if ka == "" or kb == "" then return false end
    if ka == kb then return true end
    local function inside(long, short) return Logic.hasWords(long, short) and (string.find(Logic.key(short), " ", 1, true) ~= nil or string.find(long, ",", 1, true) ~= nil) end
    return inside(a, b) or inside(b, a)
end

-- Quanto vale uma posicao de luta: acertos por segundo, contando o tempo perdido quando ele morre. hurt: parte da vida perdida por segundo.
-- 60 s por morte: a volta medida na v30 leva 42 a 47 s, mais o renascer (suposicao).
function Logic.worth(rate, hurt) return rate / (1 + hurt * 60) end

-- Pontos de busca em volta de um centro: aneis de `step` em `step` studs ate `radius`.
function Logic.ringPoint(n, step, radius)
    if n == 0 then return 0, 0 end
    local ring, left = 1, n - 1
    while left >= ring * 6 do left -= ring * 6; ring += 1 end
    if ring * step > radius then return nil end
    local a = left / (ring * 6) * math.pi * 2
    return math.cos(a) * ring * step, math.sin(a) * ring * step
end

-- Para onde fugir: das 12 direcoes, a que passa mais longe de todos os mobs nos primeiros `dist` studs.
function Logic.escape(from, mobs, dist)
    local best, bestGap
    for i = 0, 11 do
        local a = i / 12 * math.pi * 2
        local dir, gap = Vector3.new(math.cos(a), 0, math.sin(a)), math.huge
        for d = 6, dist, 6 do
            for _, m in ipairs(mobs) do gap = math.min(gap, (from + dir * d - m).Magnitude) end
        end
        if not best or gap > bestGap then best, bestGap = from + dir * dist, gap end
    end
    return best
end

-- Distancia de um ponto ao trecho entre outros dois.
function Logic.legDist(p, a, b)
    local ab, ap = b - a, p - a
    local len = ab.X * ab.X + ab.Y * ab.Y + ab.Z * ab.Z
    local t = len > 0 and math.clamp((ap.X * ab.X + ap.Y * ab.Y + ap.Z * ab.Z) / len, 0, 1) or 0
    return (ap - ab * t).Magnitude
end

-- Para onde a vassoura aponta: sobe em diagonal ate a altura de cruzeiro e desce em diagonal no fim. O angulo nunca passa de 45 graus,
-- para o W sempre levar para a frente. nil: ja esta em cima do destino.
function Logic.broomAim(pos, goal, cruise, wall, high)
    local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
    local dist = flat.Magnitude
    if dist < 1 then return nil end
    local y = high and cruise or math.min(cruise, goal.Y + 8 + math.max(0, dist - 60) * 0.7)
    local slope = math.clamp((y - pos.Y) / math.clamp(dist * 0.25, 40, 80), -1, 1)
    if wall and y > pos.Y then slope = math.clamp((y - pos.Y) / math.max(wall * 0.6, 10), slope, 3) end -- parede a essa distancia: sobe mais em pe
    return (flat.Unit + Vector3.new(0, slope, 0)).Unit
end

-- Proxima acao do ciclo.
function Logic.decide(o)
    if o.lowHealth then return "REST" end
    if o.mode == "Mobs" then
        if not o.hasMobs then return "BLOCKED", "Escolha pelo menos um mob na aba Missões" end
        return o.targetVisible and "FIGHT" or "SEARCH"
    end
    if o.mode == "Boss" then
        if not o.hasMobs then return "BLOCKED", "Escolha um boss na aba Boss" end
        return o.targetVisible and "FIGHT" or "WAIT_BOSS"
    end
    local tracked = o.tracked
    local complete = tracked and tracked.kind == "kill" and tracked.cur and tracked.cur >= tracked.max
    if complete then tracked = nil end
    -- FILL: a etapa travou (parked) ou pede nivel, entao mata mobs do nivel dele enquanto isso
    local function track() return (o.parked or tracked.kind == "level" and o.fill) and "FILL" or "TRACK" end
    -- nada para fazer: depois de um tempo farma mesmo assim. none: o jogo diz que nao ha missao ativa, entao pegar uma nao troca nenhuma
    local function blocked(why)
        if not o.fill or (o.blockedFor or 0) < (o.none and 12 or 30) then return "BLOCKED", why end
        return o.mode == "Current" and o.none and o.entry and "GET_QUEST" or "FILL", why
    end
    if o.mode == "Current" and tracked and tracked.kind ~= "kill" then return track() end
    if o.quest and not o.quest.done then return o.parked and "FILL" or o.targetVisible and "FIGHT" or o.bossGone and "WAIT_BOSS" or "SEARCH" end
    if o.quest and o.quest.done and o.autoRepeat and o.now - o.quest.doneAt < 2.5 then return "WAIT_REPEAT" end
    if o.mode == "Current" then
        if tracked then return track() end
        if complete then return blocked("Objetivo completo: esperando o jogo mostrar o próximo") end
        return blocked("Não achei missão na tela. No menu Missões do jogo, escolha uma e ligue o Rastrear")
    end
    if not o.level then return "BLOCKED", "Não consegui ler seu nível: digite em Missões > Meu nível" end
    if not o.entry and tracked then return track() end -- a historia passa pelos NPCs que faltam gravar
    if not o.entry then
        return blocked(o.best and ("Vá uma vez até %s (mapa: tecla L) para o hub gravar o lugar"):format(o.best.giver)
            or "Nenhuma missão disponível agora para o seu nível")
    end
    return "GET_QUEST"
end

function Logic.formatTime(s)
    s = math.floor(s)
    if s >= 3600 then return ("%dh%02d"):format(s // 3600, s % 3600 // 60) end
    return ("%dm%02d"):format(s // 60, s % 60)
end

-- Copia para `dst` so o que existe em `def` com o mesmo tipo (arquivo salvo pode estar velho ou quebrado).
function Logic.merge(def, saved)
    local out = {}
    for k, v in pairs(def) do
        local s = nil
        if type(saved) == "table" then s = saved[k] end -- sem "or nil": o false salvo de uma opcao desligada se perdia
        if type(v) == "table" then
            if next(v) == nil or k == "SkillKeys" then
                out[k] = table.clone(type(s) == "table" and s or v)
            else
                out[k] = Logic.merge(v, s)
            end
        elseif type(s) == type(v) and s == s then
            out[k] = s
        else
            out[k] = v
        end
    end
    return out
end

-- Atributos compostos do jogo (Codes, Missions, Battlepass, Inventory) sao um texto so. MEDIDO: "S:" texto, "N:" numero, "B:" sim ou nao,
-- "A:" lista separada por "|", "T:" tabela "chave=valor;chave=valor"; cada nivel de dentro protege os separadores com uma barra invertida.
function Logic.unpack(text, depth)
    local kind, body = string.match(tostring(text), "^(%a):(.*)$")
    depth = depth or 0
    if not kind or depth > 8 then return nil end
    if kind == "S" then return body elseif kind == "N" then return tonumber(body) elseif kind == "B" then return body == "true" end
    if kind ~= "A" and kind ~= "T" then return nil end
    local function split(s, sep)
        local parts, from, i = {}, 1, 1
        while i <= #s do
            local c = string.sub(s, i, i)
            if c == "\\" then i += 1 elseif c == sep then
                table.insert(parts, string.sub(s, from, i - 1))
                from = i + 1
            end
            i += 1
        end
        table.insert(parts, string.sub(s, from))
        return parts
    end
    local function inner(s) return Logic.unpack((string.gsub(s, "\\(.)", "%1")), depth + 1) end
    local out = {}
    if body == "" then return out end
    for _, part in ipairs(split(body, kind == "A" and "|" or ";")) do
        if kind == "A" then
            local v = inner(part)
            if v ~= nil then table.insert(out, v) end
        else
            local pair = split(part, "=")
            local k = inner(pair[1])
            if k ~= nil and pair[2] then out[k] = inner(table.concat(pair, "=", 2)) end
        end
    end
    return out
end

-- Botao que so pega uma recompensa pronta: "Claim", "CLAIM ALL", "Resgatar (2)", "Coletar tudo".
do
    local CLAIM = wordSet("claim collect resgatar coletar receber reivindicar")
    local FILL = wordSet("all reward rewards now free tudo todas todos recompensa recompensas agora gratis")
    function Logic.isClaim(text)
        local n = 0
        for w in string.gmatch(string.gsub(Logic.fold(text), "[%d%p]", " "), "%S+") do
            n += 1
            if not (n == 1 and CLAIM or FILL)[w] then return false end
        end
        return n > 0 and Logic.isSafeButton(text)
    end
end

------------------------------------------------------------------------------------------------
-- Config salva em GrimoiresHub/config.json
------------------------------------------------------------------------------------------------
local Store = { dir = "GrimoiresHub", path = "GrimoiresHub/config.json", dirty = false }
Store.available = type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"

function Store.load()
    local saved
    if Store.available and isfile(Store.path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(Store.path)) end)
        if ok then saved = data else notify("Config salva estava ilegível; usando o padrão.") end
    end
    local c = Logic.merge(DEFAULT_CONFIG, saved)
    if saved and c.Rev < 4 then -- ate a v3 a falta de dano mudava a posicao e a altura sozinha, e as skills esperavam 6 s
        c.Move.FlyPosition, c.Move.FlyHeight = "Above", math.min(c.Move.FlyHeight, 5)
        c.Combat.SkillInterval, c.Combat.Interval = DEFAULT_CONFIG.Combat.SkillInterval, math.min(c.Combat.Interval, DEFAULT_CONFIG.Combat.Interval)
    end
    if c.Rev < 5 then -- a v4 guardava a arma sozinha, entao a posicao que ela escolheu nao vale
        c.Combat.Best, c.Combat.Interval = "", DEFAULT_CONFIG.Combat.Interval
        if c.Combat.Slot == "Auto" then c.Combat.Slot = "2" end
    end
    if c.Rev < 6 then -- pedido do Pedro: colado no mob, so M1 sem parar, sem fugir por vida e sem parar por mortes
        c.Move.FlyPosition, c.Combat.Best, c.Combat.Interval = "Glue", "", DEFAULT_CONFIG.Combat.Interval
        c.Combat.Skills, c.Safety.RestBelow, c.Safety.MaxDeaths = false, 0, 0
    end
    if c.Rev < 8 then -- pedido do Pedro: sem teleporte, voo bem mais rapido, mouse livre e so coisas da missao
        c.Move.FlySpeed = DEFAULT_CONFIG.Move.FlySpeed
        c.Farm.LootChests, c.Combat.Way = false, "Remote"
    end
    if c.Rev < 14 then c.Safety.AntiAfk = true end -- pedido do Pedro: nunca mais parar na camara AFK
    if c.Rev < 17 then c.Move.BroomRange = nil end -- BroomRange removido: vassoura para tudo
    c.Rev = VERSION
    return c
end

local CONFIG = Store.load()

function Store.save()
    if not Store.available or not Store.dirty then return end
    Store.dirty = false
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(Store.dir) then makefolder(Store.dir) end
        writefile(Store.path, HttpService:JSONEncode(CONFIG))
    end)
end

local function markDirty() Store.dirty = true end

-- Modo que vale para as missoes: o World boss e o Minerar, enquanto nao ha o que cacar, seguem a missao atual.
function State.mode() return (CONFIG.Farm.Mode == "World" or CONFIG.Farm.Mode == "Mine") and "Current" or CONFIG.Farm.Mode end

function Store.place()
    local id = tostring(game.PlaceId)
    local p = CONFIG.Places[id]
    if type(p) ~= "table" or type(p.givers) ~= "table" or type(p.mobs) ~= "table" then
        p = { givers = {}, mobs = {} }
        CONFIG.Places[id] = p
    end
    if type(p.bosses) ~= "table" then p.bosses = {} end -- nome -> nivel dos bosses vistos vivos
    if type(p.alias) ~= "table" then p.alias = {} end -- texto do objetivo -> nome do mob (aprendido quando o contador sobe)
    if type(p.signs) ~= "table" then p.signs = {} end -- placas dos NPCs de missao ja lidas
    if type(p.slow) ~= "table" then p.slow = {} end -- bosses que o painel mostrou demorando a voltar: world bosses
    if type(p.drops) ~= "table" then p.drops = {} end -- nome do painel -> drops que ele lista
    if type(p.ores) ~= "table" then p.ores = {} end -- lugares de minerio ja vistos: { tipo, x, y, z, segundos que levou para voltar }
    if type(p.back) ~= "table" then p.back = {} end -- segundos que cada boss leva para renascer (p.lastMob e p.lastMax: mob e quantidade da ultima missao comum)
    return p
end

function Store.position(kind, name)
    local v = Store.place()[kind][Logic.key(name)]
    if type(v) ~= "table" or type(v[1]) ~= "number" or type(v[2]) ~= "number" or type(v[3]) ~= "number" then return nil end
    return Vector3.new(v[1], v[2], v[3])
end

function Store.remember(kind, name, pos)
    local old = Store.position(kind, name)
    if old and (old - pos).Magnitude < 25 then return end
    Store.place()[kind][Logic.key(name)] = { math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5) }
    markDirty()
end

------------------------------------------------------------------------------------------------
-- Mundo: personagem, mobs e NPCs achados pelo nome
------------------------------------------------------------------------------------------------
local World = { humanoids = {}, prompts = {}, clicks = {}, chests = {}, boards = {}, ores = {}, gems = {}, homes = {}, born = {}, names = {} }

-- Modo Minerar; as funcoes ficam na parte do ciclo do farm. KINDS: nome do jogo e nome na tela, na ordem da lista. RARE: os que o Pedro pediu, mais o de mana
-- (Mythic em grimoires-era.wiki/materials, lido em 24/12/2026). PLAIN: os comuns. Os outros seguem a raridade que o jogo da ao item (Mine.rare).
local WEAK = { __mode = "k" }
local Mine = { nodes = {}, info = setmetatable({}, WEAK), work = setmetatable({}, WEAK), rest = setmetatable({}, WEAK), kindRest = {}, kindFails = {}, got = {}, total = 0, fails = 0,
    log = {}, notes = {}, sites = {}, swaps = {}, seen = {}, live = setmetatable({}, WEAK), found = {}, readAt = -99, foundAt = -99, roundAt = -math.huge, pressAt = -99, fullAt = -math.huge, noPick = -math.huge, noteAt = -99,
    REACH = 5, LOOK = 4, BACK = 240, -- studs ate a jazida; segundos em cada jeito de bater; segundos ate olhar um lugar de novo enquanto a volta nao foi medida
    KINDS = { { "Diamond", "Diamante" }, { "Ruby", "Rubi" }, { "Esmerald", "Esmeralda" }, { "Mana", "Mana" }, { "Gold", "Ouro" }, { "Silver", "Prata" }, { "Iron", "Ferro" }, { "Copper", "Cobre" }, { "Coal", "Carvão" } },
    RARE = { Diamond = true, Ruby = true, Esmerald = true, Mana = true }, PLAIN = { Coal = true, Copper = true, Iron = true, Silver = true, Stone = true },
    WORDS = { diamond = "Diamond", diamante = "Diamond", ruby = "Ruby", rubi = "Ruby", rubie = "Ruby", esmerald = "Esmerald", emerald = "Esmerald", esmeralda = "Esmerald", mana = "Mana", gold = "Gold", ouro = "Gold",
        silver = "Silver", prata = "Silver", iron = "Iron", ferro = "Iron", copper = "Copper", cobre = "Copper", coal = "Coal", carvao = "Coal", stone = "Stone", pedra = "Stone" },
    NODE = wordSet("ore deposit vein minerio jazida"), HOME = wordSet("ore deposit vein mining mineral mine") }

-- Que minerio um nome cita ("Esmerald Ore" -> "Esmerald") e se ele e nome de jazida. Tipo fora da lista so vale quando vem do atributo MiningOre: a v45
-- adivinhava pelo nome e tomou "OreSpot" e um golem por minerios.
function Mine.kindOf(text)
    local node, kind = false, nil
    for w in string.gmatch(Logic.key(text), "%S+") do
        if Mine.NODE[w] then node = true elseif Mine.WORDS[w] then kind = kind or Mine.WORDS[w] end
    end
    if kind then return kind, node end
    return nil, node
end
function Mine.isHome(name)
    for w in string.gmatch(Logic.key(name), "%S+") do if Mine.HOME[w] then return true end end
    return false
end
function Mine.isPick(name)
    local n = Logic.fold(name)
    return (string.find(n, "pickaxe", 1, true) or string.find(n, "picareta", 1, true)) ~= nil
end

function World.track(inst)
    if inst:IsA("Humanoid") then World.humanoids[inst] = true
    elseif inst:IsA("ProximityPrompt") then World.prompts[inst] = true
    elseif inst:IsA("ClickDetector") then World.clicks[inst] = true
    elseif inst:IsA("BillboardGui") then World.boards[inst] = true
    elseif inst:IsA("Folder") then
        if Mine.isHome(inst.Name) then World.homes[inst] = true end
    elseif inst:IsA("Model") or inst:IsA("BasePart") then
        local low = string.lower(inst.Name)
        if string.find(low, "chest", 1, true) then World.chests[inst] = true end
        for _, w in ipairs({ "ruby", "diamond", "emerald", "esmerald" }) do if string.find(low, w, 1, true) then World.gems[inst] = true end end
        -- "Iron Deposit" e o nome na wiki; o do objeto nao foi medido. "Ore" com maiuscula e no fim da palavra: "Core" e "Forest" ficam de fora
        if string.find(inst.Name, "Deposit", 1, true) or string.find(inst.Name, "Ore%f[%L]") then World.ores[inst] = true end
    end
end
for _, d in ipairs(workspace:GetDescendants()) do World.track(d) end
connect(workspace.DescendantAdded, function(inst)
    World.track(inst)
    if World.prompts[inst] or World.clicks[inst] or World.chests[inst] or World.humanoids[inst] then World.born[inst] = os.clock() end
    if World.onNew then World.onNew(inst) end
end)
connect(workspace.DescendantRemoving, function(inst)
    World.humanoids[inst], World.prompts[inst], World.clicks[inst], World.chests[inst], World.boards[inst], World.ores[inst] = nil, nil, nil, nil, nil, nil
    World.gems[inst], World.homes[inst] = nil, nil
    World.born[inst], World.names[inst], State.skipMob[inst] = nil, nil, nil
end)

function World.character()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then return nil end
    return char, hum, root
end

-- Nome de mao ou braco: "LeftHand", "BoneHand_L", "Arm R", "Mão". "Handle" e "Armor" nao sao.
function World.limb(name)
    local low = string.lower(name)
    if string.find(low, "hand", 1, true) and not string.find(low, "handle", 1, true) then return true end
    for w in string.gmatch(Logic.fold((string.gsub(name, "(%l)(%u)", "%1 %2"))), "%a+") do
        if w == "arm" or w == "arms" or w == "forearm" or w == "finger" or w == "fingers" or w == "palm" or w == "fist" or w == "mao" or w == "maos" or w == "braco" or w == "bracos" or w == "punho" then return true end
    end
    return false
end
-- Mao de um boss feita como um mob a parte: o Pedro pediu para o hub nunca ir nela (26/12/2026). Vale dentro do corpo de outro mob, com "bone" no nome, ou na luta com ele.
function World.paw(model)
    if not World.limb(model.Name) then return false end
    local owner = model:FindFirstAncestorOfClass("Model")
    return owner ~= nil and owner:FindFirstChildOfClass("Humanoid") ~= nil or string.find(string.lower(model.Name), "bone", 1, true) ~= nil or os.clock() - (State.bony or -99) < 15
end
function World.rootOf(model)
    local r = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
    if r and World.limb(r.Name) then -- a peca principal e uma mao: vale a maior peca que nao e
        local big
        for _, d in ipairs(model:GetDescendants()) do if d:IsA("BasePart") and not World.limb(d.Name) and (not big or d.Size.Magnitude > big.Size.Magnitude) then big = d end end
        r = big or r
    end
    if not r or not r:IsA("BasePart") then return nil end
    local p = r.Position
    if p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z or p.Magnitude > 1e6 then return nil end
    return r
end

-- Nomes possiveis de um Model: nome, DisplayName, atributos de nome e texto da plaquinha em cima dele.
function World.namesOf(model)
    local c = World.names[model]
    if c and os.clock() < c.till then return c.list end
    local list = { model.Name }
    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and type(hum.DisplayName) == "string" and hum.DisplayName ~= "" then table.insert(list, hum.DisplayName) end
    for k, v in pairs(model:GetAttributes()) do
        if type(v) == "string" and string.find(string.lower(k), "name", 1, true) then table.insert(list, v) end
    end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") and d:FindFirstAncestorOfClass("BillboardGui") then table.insert(list, d.Text) end
    end
    -- a primeira releitura vem logo (a placa pode chegar depois do Model); as outras se espalham para nao cairem todas no mesmo quadro
    World.names[model] = { till = os.clock() + (c and 10 + math.random() * 10 or 5), list = list }
    return list
end

function World.isNamed(model, targets)
    for _, n in ipairs(World.namesOf(model)) do if Logic.matchesAny(n, targets) then return true end end
    return false
end

function World.isPlayer(model)
    return model == LocalPlayer.Character or Players:GetPlayerFromCharacter(model) ~= nil
end

-- Mob de verdade: dentro da pasta de mobs do jogo. Moradores, multidao e personagens da historia ficam em outras pastas.
function World.hostile(model)
    local f = World.mobFolder
    if not f or f.Parent ~= workspace then
        f = workspace:FindFirstChild(NAMES.Mobs)
        World.mobFolder = f
    end
    return f == nil or model:IsDescendantOf(f)
end

-- Mobs vivos em volta, de qualquer nome.
function World.hostiles(from, maxDist)
    local out = {}
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not World.isPlayer(model) and World.hostile(model) and not World.paw(model) then
            local root = World.rootOf(model)
            local dist = root and (root.Position - from).Magnitude
            if dist and dist <= maxDist and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
                table.insert(out, { model = model, hum = hum, root = root, dist = dist })
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

-- Por qual da lista comecar: perto e com pouca gente em volta. O que ja esta colado e ferido vem primeiro.
function World.calm(list)
    local first = list[1]
    if not first or #list == 1 or first.dist < 15 and first.hum.Health < first.hum.MaxHealth then return first end
    local _, _, root = World.character()
    if not root then return first end
    local all, best, bestScore = World.hostiles(root.Position, first.dist + 80), first, nil
    for _, m in ipairs(list) do
        if m.dist > first.dist + 50 then break end
        local score = m.dist
        for _, o in ipairs(all) do if o.model ~= m.model and (o.root.Position - m.root.Position).Magnitude < 20 then score += 15 end end
        if not bestScore or score < bestScore then best, bestScore = m, score end
    end
    return best
end

-- Mobs vivos com um dos nomes, do mais perto ao mais longe. Jogadores nunca entram.
function World.mobs(targets, from, maxDist)
    local out = {}
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not World.isPlayer(model) and (World.hostile(model) or model:GetAttribute("Boss") == true) and World.isNamed(model, targets) and not World.paw(model) then
            local root = World.rootOf(model)
            local dist = root and (root.Position - from).Magnitude
            if dist and dist <= maxDist and (State.skipMob[model] or 0) <= os.clock() then
                table.insert(out, { model = model, hum = hum, root = root, dist = dist })
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

function World.promptPos(prompt)
    local p = prompt.Parent
    if not p then return nil end
    if p:IsA("Attachment") then return p.WorldPosition end
    if p:IsA("BasePart") then return p.Position end
    if p:IsA("Model") then local r = World.rootOf(p); return r and r.Position end
    return nil
end

-- Ponto fixo que o proprio jogo guarda com o nome do NPC ou do mob (CFrameValue, marcador, spawn). Existe mesmo quando o
-- NPC ainda nao carregou. Uma varredura do jogo serve para todos os nomes e vale por 2 minutos.
-- Ler o jogo inteiro de uma vez congelava a tela, entao a leitura anda em fatias; quem perguntou espera, ou usa a leitura anterior.
World.anchorAt, World.anchorNames, World.anchors, World.anchorDone = nil, {}, {}, {}
function World.anchorScan()
    local names, found, n = table.clone(World.anchorNames), {}, 0
    for _, holder in ipairs({ game:GetService("ReplicatedStorage"), workspace }) do
        for _, d in ipairs(holder:GetDescendants()) do
            local k = string.lower(d.Name)
            if names[k] and not found[k] then
                local pos
                if d:IsA("CFrameValue") then pos = d.Value.Position
                elseif d:IsA("Vector3Value") then pos = d.Value
                elseif holder == workspace and d:IsA("BasePart") then pos = d.Position
                elseif holder == workspace and d:IsA("Attachment") then pos = d.WorldPosition
                elseif holder == workspace and d:IsA("Model") and not World.isPlayer(d) then pos = d:GetPivot().Position end
                if pos and pos.Magnitude > 1 then found[k] = pos end
            end
            n += 1
            if n % 4000 == 0 then task.wait() end
        end
    end
    World.anchors, World.anchorDone, World.anchorAt = found, names, os.clock()
end
function World.anchor(name)
    local key = string.lower(name)
    World.anchorNames[key] = true
    local function known() return World.anchorAt ~= nil and World.anchorDone[key] end
    while not known() or os.clock() - World.anchorAt >= 120 do
        if not World.anchorBusy then
            World.anchorBusy = true
            for _, e in ipairs(ROUTE) do
                World.anchorNames[string.lower(e.giver)], World.anchorNames[string.lower(e.model)] = true, true
                for _, m in ipairs(e.mobs) do World.anchorNames[string.lower(m)] = true end
            end
            task.spawn(function()
                local ok, err = pcall(World.anchorScan)
                World.anchorBusy = false
                if not ok then
                    State.fault("pontos do mapa", err)
                    World.anchorDone, World.anchorAt = table.clone(World.anchorNames), os.clock()
                end
            end)
        end
        if known() then break end -- a leitura velha serve enquanto a nova anda
        if World.anchorBusy then task.wait() end
    end
    return World.anchors[key]
end

-- NPC pelo nome: primeiro quem tem prompt, depois o Model. Havendo dois com o mesmo nome (o jogo tem "Farmer" e
-- "Farmer [Lv. 70]"), vale o que esta na distancia da bussola ou, sem ela, o mais perto. Sem nenhum carregado devolve so
-- um ponto (`saved`): a posicao gravada ou a que o jogo guarda.
function World.findGiver(name, compass)
    local _, _, me = World.character()
    local best, bestScore
    local function offer(pos, prompt)
        local dist = me and (pos - me.Position).Magnitude or 0
        local score = (prompt and 0 or 1e6) + (compass and math.abs(dist - compass) or dist)
        if not best or score < bestScore then best, bestScore = { pos = pos, prompt = prompt }, score end
    end
    for prompt in pairs(World.prompts) do
        local pos = World.promptPos(prompt)
        if pos then
            local model = prompt:FindFirstAncestorOfClass("Model")
            if Logic.matchesAny(prompt.ObjectText, { name }) or Logic.matchesAny(prompt.ActionText, { name })
                or (model and model ~= workspace and World.isNamed(model, { name })) then
                offer(pos, prompt)
            end
        end
    end
    if best then return best end
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and not World.isPlayer(model) and World.isNamed(model, { name }) then
            local root = World.rootOf(model)
            if root then offer(root.Position) end
        end
    end
    if best then return best end
    local saved = Store.position("givers", name) or World.anchor(name)
    return saved and { pos = saved, saved = true } or nil
end

World.giverCache = {}
function World.giver(name, fresh, compass)
    local c = World.giverCache[name]
    if fresh or not c or os.clock() - c.at > 1 then
        c = { at = os.clock(), found = World.findGiver(name, compass) }
        World.giverCache[name] = c
    end
    return c.found
end

-- Oficio, loja ou giro: nunca faz parte de uma missao, a nao ser que o texto dela cite o objeto.
function World.isTrade(prompt)
    for _, name in ipairs({ "OpenWorld", "Sellers" }) do
        local cur = prompt.Parent
        while cur and cur ~= workspace do
            if cur.Name == name then return true end
            cur = cur.Parent
        end
    end
    return not Logic.isSafeButton(prompt.ObjectText .. " " .. prompt.ActionText)
end

-- Bau e saque nao sao da missao, a nao ser que o texto da etapa fale deles.
function World.isLoot(prompt)
    local label = Logic.key(prompt.ObjectText .. " " .. prompt.ActionText)
    for _, w in ipairs({ "chest", "loot", "bau", "pick up" }) do
        if string.find(" " .. label .. " ", " " .. w .. " ", 1, true) then return true end
    end
    return false
end

-- O mob tem o atributo Boss (medido: false nos comuns).
function World.isBoss(model)
    if model:GetAttribute("Boss") == true or Logic.hasWords(model.Name, "boss") then return true end
    for _, e in ipairs(ROUTE) do if e.boss and Logic.matchesAny(model.Name, e.mobs) then return true end end
    return false
end

-- Bau que o boss deixou: apareceu depois da morte dele ou diz "boss" no nome, perto de onde ele caiu. O lugar e o jeito de abrir
-- nao foram medidos, entao vale prompt, objeto clicavel ou so encostar.
function World.bossChest(pos, since, skip)
    local best, bestD
    for _, list in ipairs({ World.prompts, World.clicks, World.chests }) do
        for inst in pairs(list) do
            local at = not skip[inst] and (list ~= World.prompts or inst.Enabled) and (list == World.chests and World.partPos(inst) or World.promptPos(inst))
            local d = at and (at - pos).Magnitude
            if d and d <= 150 then
                local name, up = list == World.prompts and inst.ObjectText .. " " .. inst.ActionText or "", inst
                for _ = 1, 4 do
                    if not up or up == workspace then break end
                    name ..= " " .. up.Name
                    up = up.Parent
                end
                name = " " .. Logic.key(name) .. " "
                local chest = string.find(name, " chest ", 1, true) or string.find(name, " bau ", 1, true)
                if chest and ((World.born[inst] or -99) >= since - 2 or string.find(name, " boss ", 1, true)) and (not best or d < bestD) then best, bestD = inst, d end
            end
        end
        if best then return best, list end -- prompt antes de clique, clique antes de encostar
    end
    return nil
end
-- Dentro da Mana Dungeon? Os mobs de la (Bandit, Bandit Chief) tem o nome dos do mapa aberto, e o lugar deles nao serve para depois.
function World.inCave(pos)
    local map = workspace:FindFirstChild("ManaDungeonMap")
    local at = map and World.partPos(map:FindFirstChild("DungeonExit") or map)
    return at and (at - pos).Magnitude < 3000
end
function World.partPos(inst)
    if inst:IsA("BasePart") then return inst.Position end
    local p = inst:FindFirstChildWhichIsA("BasePart", true)
    return p and p.Position
end

-- Le as placas dos NPCs ("Quest 60~69\nBandit Elite x10") e corrige a rota; NPC que ainda nao estava nela entra no fim.
function World.readRoute()
    local folder = workspace:FindFirstChild(NAMES.Givers, true)
    local read = 0
    for _, model in ipairs(folder and folder:GetChildren() or {}) do
        local suffix = NAMES.GiverSuffix
        if model:IsA("Model") and string.sub(model.Name, -#suffix) == suffix then
            local sign, title
            for _, text in ipairs(World.namesOf(model)) do
                sign = sign or Logic.questSign(text)
                if text ~= model.Name and not string.find(text, "\n", 1, true) then title = title or Logic.trim((string.gsub(text, "%s*%[.-%]", ""))) end
            end
            if sign then
                read += 1
                local entry
                for _, e in ipairs(ROUTE) do if e.model == model.Name then entry = e end end
                if not entry then
                    -- o Model do mob tem sempre o nome em ingles; a placa pode estar traduzida
                    local base = string.sub(model.Name, 1, -#suffix - 1)
                    entry = { model = model.Name, giver = title or model.Name, mobs = { sign.mob, base }, id = sign.mob }
                    table.insert(ROUTE, entry)
                end
                entry.level, entry.top, entry.count, entry.boss = sign.level, sign.top, sign.count, sign.boss
                World.saveSign(entry)
                local root = World.rootOf(model)
                if root then Store.remember("givers", model.Name, root.Position) end
            end
        end
    end
    World.routeRead = read
end

-- As placas so carregam perto do NPC: cada uma lida fica salva, para o hub saber as missoes da progressao em qualquer lugar do mapa.
function World.saveSign(e)
    local signs, old = Store.place().signs, Store.place().signs[e.model]
    if old and old.level == e.level and old.top == e.top and old.count == e.count then return end
    signs[e.model] = { level = e.level, top = e.top, count = e.count, boss = e.boss == true, id = e.id, giver = e.giver, mobs = e.mobs }
    markDirty()
end
function World.loadSigns()
    for model, x in pairs(Store.place().signs) do
        local have = false
        for _, e in ipairs(ROUTE) do have = have or e.model == model end
        if not have and type(x) == "table" and type(x.level) == "number" and type(x.id) == "string" and type(x.mobs) == "table" then
            table.insert(ROUTE, { model = model, giver = tostring(x.giver or model), mobs = x.mobs, id = x.id, level = x.level, top = tonumber(x.top), count = tonumber(x.count), boss = x.boss == true })
        end
    end
end

-- Grava sozinho onde estao os NPCs e os acampamentos.
function World.learn()
    local _, _, root = World.character()
    if not root then return end
    if (World.routeRead or 0) == 0 or os.clock() - (World.routeAt or 0) > 5 then -- o hub pode abrir antes de o mapa todo carregar
        World.routeAt = os.clock()
        World.readRoute()
    end
    for _ = 1, 2 do -- a rota tem dezenas de NPCs e cada busca passa por todos os prompts do mapa: dois por vez, em rodizio
        World.learnAt = (World.learnAt or 0) % #ROUTE + 1
        local e = ROUTE[World.learnAt]
        local g = World.giver(e.model)
        if g and not g.saved then Store.remember("givers", e.model, g.pos) end
        if not Store.position("mobs", e.id) then
            local m = World.mobs(e.mobs, root.Position, math.huge)[1]
            if m and not World.inCave(m.root.Position) then Store.remember("mobs", e.id, m.root.Position) end
        end
    end
end

------------------------------------------------------------------------------------------------
-- Bosses: quais existem, quais estao vivos agora, onde nascem e quanto demoram para voltar (medido vendo morrer e nascer)
------------------------------------------------------------------------------------------------
local Boss = { list = {}, alive = {}, goneAt = {}, life = {}, turns = {}, swapEnd = -99, noTake = -99, panelBad = -99, due = -99, pickedAt = -99, reach = { dist = 0 }, respawn = {}, kills = {}, names = {}, rest = {}, waitAt = -99, filled = 0 }
for k, v in pairs(Store.place().back) do if type(k) == "string" and type(v) == "number" then Boss.respawn[k] = v end end

function Boss.on(name) return CONFIG.Farm.Mode == "Boss" and CONFIG.Farm.Boss == name end

function Boss.info(name)
    for _, b in ipairs(BOSSES) do if Logic.matchesAny(name, { b.name }) then return b end end
    return nil
end

-- Nomes das outras formas do mesmo boss, com os nomes compridos que o hub ja viu ("Vaelith, the Elf Leader"): as que viram ele e, com
-- `after`, tambem aquela em que ele vira.
function Boss.forms(name, after)
    local out = {}
    local function add(form)
        table.insert(out, form)
        for seen in pairs(Store.place().bosses) do
            if type(seen) == "string" and seen ~= form and Logic.hasWords(seen, form) then table.insert(out, seen) end
        end
    end
    for _, b in ipairs(BOSSES) do
        if b.into and Logic.hasWords(name, b.into) then
            add(b.name)
            if b.also and not Logic.hasWords(b.also, b.name) then add(b.also) elseif b.also then table.insert(out, b.also) end
        elseif b.into and after and Logic.hasWords(name, b.name) then
            add(b.into)
        end
    end
    return out
end

-- Forma que nasce primeiro, pelo nome com que ela ja foi vista; o proprio nome quando ele nao e a transformacao de ninguem.
function Boss.first(name)
    for _, form in ipairs(Boss.forms(name)) do
        local k = Logic.key(form)
        if Boss.alive[k] or Boss.goneAt[k] or Store.place().bosses[form] ~= nil then return form end
    end
    return name
end

-- Nomes que contam como o boss escolhido.
function Boss.targets()
    local name = CONFIG.Farm.Boss
    if name == "" then return {} end
    local b, list = Boss.info(name), { name }
    if b and b.also then table.insert(list, b.also) end
    for _, form in ipairs(Boss.forms(name, true)) do table.insert(list, form) end
    return list
end

-- Qualquer um dos nomes, vivo no mapa.
function Boss.any(targets)
    for _, b in pairs(Boss.alive) do
        if b.hum.Health > 0 and b.model.Parent and World.isNamed(b.model, targets) then return b end
    end
    return nil
end

-- A forma anterior acabou de sumir e a seguinte ainda nao apareceu: e hora de ficar em cima, nao de ir farmar.
function Boss.turning(name)
    local first = Logic.key(Boss.first(name))
    if first == Logic.key(name) then return false end
    local b, at = Boss.alive[first], Boss.goneAt[first]
    if b then return b.hum.Health <= 0 or not b.model.Parent end -- Boss.learn ainda nao passou depois da morte
    return at ~= nil and os.clock() - at < 20 and (Boss.goneAt[Logic.key(name)] or -99) < at
end

function Boss.find(name)
    local b, info = Boss.alive[Logic.key(name)], Boss.info(name)
    b = b or info and info.also and Boss.alive[Logic.key(info.also)]
    return b and b.hum.Health > 0 and b.model.Parent and b or nil -- Boss.learn passa uma vez por segundo: pode ter acabado de morrer
end

-- Boss escolhido pelo texto digitado: o da lista que tiver essas palavras, ou o proprio texto.
function Boss.choose(text)
    text = Logic.trim(string.sub(text, 1, 60))
    local key = Logic.key(text)
    for _, exact in ipairs({ true, false }) do
        for _, b in ipairs(Boss.list) do
            local k = Logic.key(b.name)
            if k == key or not exact and #key >= 3 and string.find(k, key, 1, true) then text = b.name; key = k; break end
        end
    end
    CONFIG.Farm.Boss = text
    markDirty()
end

function Boss.rebuild()
    local list, seen = {}, {}
    local function add(name, level)
        local k = Logic.key(name)
        if k == "" then return end
        level = level and level > 0 and level or nil -- 0: visto vivo, mas sem o nivel
        if seen[k] then seen[k].level = seen[k].level or level; return end
        seen[k] = { name = name, level = level }
        table.insert(list, seen[k])
    end
    for name, level in pairs(Store.place().bosses) do if type(name) == "string" then add(name, tonumber(level)) end end
    for _, b in ipairs(BOSSES) do add(b.name, b.level) end
    for _, e in ipairs(ROUTE) do if e.boss then add(e.id, e.level) end end
    if CONFIG.Farm.Boss ~= "" then add(CONFIG.Farm.Boss) end
    table.sort(list, function(a, b)
        if (a.level or 1e9) ~= (b.level or 1e9) then return (a.level or 1e9) < (b.level or 1e9) end
        return a.name < b.name
    end)
    Boss.list = list
end

-- Pelo nome: da lista, da placa de uma missao de boss, com "Boss" no nome ou o que foi escolhido.
function Boss.known(name)
    if Boss.names[name] == nil then
        local yes = Boss.info(name) ~= nil or Logic.hasWords(name, "boss")
        for _, e in ipairs(ROUTE) do yes = yes or e.boss and Logic.matchesAny(name, e.mobs) or false end
        Boss.names[name] = yes
    end
    return Boss.names[name] or CONFIG.Farm.Boss ~= "" and Logic.matchesAny(name, Boss.targets())
end

-- Quem esta vivo no mapa. Os mobs chegam ao cliente mesmo a milhares de studs, entao quem nao aparece esta morto ou nao nasceu.
function Boss.learn()
    local now, alive, saved = os.clock(), {}, Store.place().bosses
    local _, _, me = World.character()
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not World.isPlayer(model) then
            local mark, name = model:GetAttribute("Boss"), model.Name
            if mark == true or World.hostile(model) and Boss.known(name) then
                local shown, root = model:GetAttribute("DisplayName"), World.rootOf(model)
                if type(shown) == "string" and Logic.trim(shown) ~= "" then name = Logic.trim(shown) end
                local k = Logic.key(name)
                if root and k ~= "" and not World.inCave(root.Position) and (not alive[k] or mark == true) then -- entre dois iguais, o que tem a marca de boss
                    local away = me and mark == true and (root.Position - me.Position).Magnitude or 0
                    if away > Boss.reach.dist then Boss.reach = { dist = away, name = name } end
                    Boss.life[k] = { hp = hum.Health / math.max(hum.MaxHealth, 1), model = model }
                    alive[k] = { name = name, model = model, hum = hum, root = root }
                    if not Boss.alive[k] then -- acabou de aparecer: grava onde ele nasce
                        local home, level = model:GetAttribute("EvadeHome"), model:GetAttribute("MobLevel")
                        Store.remember("mobs", name, typeof(home) == "Vector3" and home or root.Position)
                        local back = Boss.goneAt[k] and now - Boss.goneAt[k]
                        for _, form in ipairs(back and Boss.forms(name, true) or {}) do -- o tempo de voltar conta de quando a ultima forma morreu
                            local at = Boss.goneAt[Logic.key(form)]
                            if at then back = math.min(back, now - at) end
                        end
                        local before = Boss.first(name)
                        local bk = Logic.key(before)
                        local at, was = bk ~= k and (Boss.alive[bk] and now or Boss.goneAt[bk]), Boss.life[bk]
                        if at and was and now - at < 30 then -- para o relatorio: como foi a transformacao
                            Boss.turns = { n = (Boss.turns.n or 0) + 1, text = ("%s virou %s em %d s, visto por ultimo com %d%% da vida, %s"):format(before, name, now - at,
                                was.hp * 100, was.model == model and "no mesmo modelo" or "em outro modelo") }
                        end
                        if back and back >= 5 then -- vale a ultima medida; menos que isso foi o modelo trocado (3 s no relatorio da v17)
                            Boss.respawn[k], Store.place().back[k] = back, math.floor(back + 0.5)
                            markDirty()
                        end
                        if saved[name] == nil or type(level) == "number" and saved[name] ~= level then
                            saved[name] = type(level) == "number" and level or 0
                            markDirty()
                        end
                    end
                end
            end
        end
    end
    for k, b in pairs(Boss.alive) do -- longe, sumir pode ser so o jogo descarregando: so conta quem morreu ou sumiu aqui perto
        if not alive[k] and (b.hum.Health <= 0 or me and (b.root.Position - me.Position).Magnitude < 600) then Boss.goneAt[k] = now end
    end
    Boss.alive = alive
    Boss.rebuild()
end

function Boss.place(name)
    local pos = Store.position("mobs", name) or World.anchor(name)
    if pos then return pos end
    for _, e in ipairs(ROUTE) do
        if Logic.matchesAny(name, e.mobs) then
            local g = World.giver(e.model)
            return g and g.pos
        end
    end
    return nil
end

-- "vida 45%", "renasce em uns 12 s" ou "fora do mapa agora".
function Boss.state(name)
    local b, k = Boss.find(name), Logic.key(name)
    if b then return ("vida %d%%"):format(math.clamp(b.hum.Health / math.max(b.hum.MaxHealth, 1), 0, 1) * 100), b end
    local first = Logic.key(Boss.first(name))
    if first ~= k and Boss.goneAt[k] and Boss.respawn[first] then -- quem renasce e a forma anterior
        local back = Boss.respawn[first] - (os.clock() - Boss.goneAt[k])
        if back > 0 then return ("renasce em uns %d s"):format(math.ceil(back)) end
    end
    local left = first == k and Boss.goneAt[k] and Boss.respawn[k] and Boss.respawn[k] - (os.clock() - Boss.goneAt[k])
    if left and left > 0 then return ("renasce em uns %d s"):format(math.ceil(left)) end
    return Boss.goneAt[k] and "morto agora" or "fora do mapa agora"
end

-- Mob e quantidade da ultima missao comum feita antes da do boss. Quem ja abriu o hub na missao do boss nao tem ela salva: vale a ordem MEDIDA
-- nos relatorios do Pedro ate a v25 (Ember Acolyte, Magma Warlock, Pyre Zealot, Hollow King).
Boss.BEFORE = { ["Hollow King"] = "Pyre Zealot", ["Magma Warlock"] = "Ember Acolyte" }
function Boss.previous(name)
    local p = Store.place()
    if type(p.lastMob) == "string" then return p.lastMob, tonumber(p.lastMax) or 10 end
    for boss, mob in pairs(Boss.BEFORE) do if Logic.hasWords(name, boss) then return mob, 10 end end
    return nil
end

-- Missao de matar um alvo so, ou alguem que o hub ja viu com a marca de boss.
function Boss.isQuest(q)
    return q.max == 1 or q.entry ~= nil and q.entry.boss == true or Boss.known(q.mob) or Store.place().bosses[q.mob] ~= nil
end

-- A missao da tela e de um boss que ja foi visto e agora nao aparece vivo.
function Boss.gone(q)
    return q ~= nil and not q.done and Boss.isQuest(q) and Store.position("mobs", q.mob) ~= nil and Boss.find(q.mob) == nil
end

------------------------------------------------------------------------------------------------
-- Tela do jogo: textos e botoes visiveis (a do hub fica de fora)
------------------------------------------------------------------------------------------------
local Screen = { at = -1, texts = {}, buttons = {} }

-- Tecla que um texto do jogo manda apertar e como: "LIFT  (SPACE)", "Hold E", "Segure ESPAÇO", "[F] Soltar", "E".
-- Devolve a tecla ("Mouse" para clique), "tap" | "hold" | "release" | "mash" e se o texto e so a tecla.
do
    local NAMED = { space = "Space", espaco = "Space", spacebar = "Space", enter = "Return", shift = "LeftShift", click = "Mouse", clique = "Mouse",
        lmb = "Mouse", mouse = "Mouse", tap = "Mouse", toque = "Mouse" }
    local GLYPHS = { ["←"] = "Left", ["→"] = "Right", ["↑"] = "Up", ["↓"] = "Down" }
    local HOW = { hold = "hold", holding = "hold", segure = "hold", segurar = "hold", mantenha = "hold", release = "release", solte = "release", soltar = "release",
        mash = "mash", spam = "mash", repeatedly = "mash", rapidly = "mash", repetidamente = "mash" }
    local PRESS = { press = true, hit = true, aperte = true, pressione = true, push = true, use = true, segure = true, mantenha = true, hold = true, release = true,
        solte = true, mash = true, spam = true, keep = true }
    local FILL = { the = true, a = true, o = true, key = true, tecla = true, botao = true, button = true, down = true, to = true, para = true, holding = true, pressing = true,
        pressionado = true, pressionada = true, barra = true, de = true, bar = true }
    local function keyOf(word, strict)
        local f = Logic.fold(word)
        if NAMED[f] then return NAMED[f] end
        if #word == 1 and string.find(word, strict and "%u" or "%a") then return string.upper(word) end
        return nil
    end
    function Logic.keyHint(raw)
        local text = Logic.trim((string.gsub(raw, "<[^>]->", "")))
        if GLYPHS[text] then return GLYPHS[text], "tap", true end
        text = Logic.trim((string.gsub(Logic.plain(text), "%s+", " ")))
        local how, words, seen = "tap", {}, {}
        for w in string.gmatch(text, "%a+") do
            table.insert(words, w)
            local f = Logic.fold(w)
            if HOW[f] and how == "tap" then how = HOW[f] end
            seen[HOW[f] or NAMED[f] or f] = true
        end
        if seen.release and (seen.hold or seen.Mouse) then how = "hold" end -- "Clique e solte"
        local inside = string.match(text, "[%(%[]%s*(%a+)%s*[%)%]]")
        local key = inside and keyOf(inside)
        if key then return key, how, #words == 1 end
        if #words == 1 then
            key = keyOf(words[1], true)
            if key and key ~= "Mouse" then return key, how, true end
        end
        for i, w in ipairs(words) do
            if PRESS[Logic.fold(w)] then
                for j = i + 1, math.min(i + 4, #words) do
                    local after = words[j + 1] and Logic.fold(words[j + 1])
                    local k = keyOf(words[j], true)
                    -- "A" e "O" sozinhos quase sempre sao artigo: so valem no fim da frase ou antes de "to"/"para"
                    if k and not (FILL[Logic.fold(words[j])] and #words[j] == 1 and after and after ~= "to" and after ~= "para") then return k, how, false end
                    if not FILL[Logic.fold(words[j])] then break end
                end
            end
        end
        local first = words[1] and Logic.fold(words[1])
        if first == "click" or first == "clique" or first == "tap" or first == "toque" then return "Mouse", how, false end
        if how == "hold" and #words <= 3 or how == "release" and #words <= 2 then return "Mouse", how, false end -- "SEGURE", "RELEASE!"
        return nil
    end
end

function Screen.isVisible(g)
    local cur = g
    while cur and not cur:IsA("LayerCollector") do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        if cur:IsA("CanvasGroup") and cur.GroupTransparency > 0.95 then return false end
        cur = cur.Parent
    end
    return cur ~= nil and cur.Enabled ~= false
end

function Screen.buttonText(b)
    local parts = {}
    if b:IsA("TextButton") and b.Text ~= "" then table.insert(parts, b.Text) end
    for _, d in ipairs(b:GetDescendants()) do -- texto repetido e sombra do proprio texto
        if d:IsA("TextLabel") and d.Visible and d.Text ~= "" and not table.find(parts, d.Text) then table.insert(parts, d.Text) end
    end
    return Logic.trim((string.gsub(table.concat(parts, " "), "<[^>]->", "")))
end

-- Menu de configuracoes do jogo: nada nele e opcao de conversa nem minijogo, e o hub nunca aperta nada ali. MEDIDO no relatorio da v32: tem as abas
-- AUDIO e GRAPHICS. O nome da janela nao foi medido.
local MENU_TABS = { audio = "som", sound = "som", som = "som", graphics = "video", graficos = "video", video = "video" }
function Screen.isMenuName(name)
    local f = Logic.fold(name)
    return f == "settings" or f == "setting" or string.sub(f, 1, 9) == "configura"
end
-- A janela dele que esta aberta agora, ou nil: a caixa que tem as duas abas, subindo enquanto ela nao for a tela inteira.
function Screen.menu()
    if Screen.menuAt == Screen.at then return Screen.menuRoot end
    local tabs, box = {}, Screen.menuNamed
    for _, t in ipairs(box and {} or Screen.texts) do
        local kind = #t.Text < 20 and MENU_TABS[(Logic.choice(t.Text))]
        if kind and not tabs[kind] and Screen.onScreen(t) then tabs[kind] = t end
    end
    if tabs.som and tabs.video then
        box = tabs.som.Parent
        while box and not box:IsA("LayerCollector") and not tabs.video:IsDescendantOf(box) do box = box.Parent end
        local vp = workspace.CurrentCamera.ViewportSize
        while box and box.Parent and box.Parent:IsA("GuiObject") and box.Parent.Name ~= "Janelas"
            and (box.Parent.AbsoluteSize.X < vp.X * 0.7 or box.Parent.AbsoluteSize.Y < vp.Y * 0.7) do box = box.Parent end
    end
    Screen.menuAt, Screen.menuRoot = Screen.at, box
    return box
end
function Screen.inMenu(g)
    local menu = Screen.menu()
    return menu ~= nil and (g == menu or g:IsDescendantOf(menu))
end
-- Caminho na tela, sem o nome do jogador.
function Screen.path(g)
    local out, cur = {}, g
    while cur and not cur:IsA("PlayerGui") do table.insert(out, 1, cur.Name); cur = cur.Parent end
    return table.concat(out, ".")
end

function Screen.scan(fresh)
    if not fresh and os.clock() - Screen.at < 0.3 then return Screen end
    Screen.at, Screen.texts, Screen.buttons, Screen.menuAt, Screen.menuNamed = os.clock(), {}, {}, nil, nil
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local function down(o, inLayer) -- so entra no que esta aberto: o jogo guarda dezenas de janelas fechadas
        for _, d in ipairs(o:GetChildren()) do
            if not d:IsA("GuiObject") then
                local layer = d:IsA("LayerCollector")
                if not layer or d.Enabled ~= false and d ~= State.gui then down(d, inLayer or layer) end
            elseif inLayer and d.Visible and not d:IsA("GuiButton") and Screen.isMenuName(d.Name) then
                if Screen.onScreen(d) then Screen.menuNamed = d end
            elseif inLayer and d.Visible and not (d:IsA("CanvasGroup") and d.GroupTransparency > 0.95) then
                if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and (d.TextTransparency or 0) < 0.95 then table.insert(Screen.texts, d) end
                if d:IsA("GuiButton") then table.insert(Screen.buttons, d) end
                down(d, true)
            end
        end
    end
    if pg then down(pg, false) end
    return Screen
end

-- Texto do "Value" de uma barra do jogo: Screen.value("Vitais", "Health") -> "20 / 1.7k".
Screen.values = {}
function Screen.value(group, child)
    local id, pg = group .. "/" .. child, LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local c = Screen.values[id]
    if c and c.label and c.label:IsDescendantOf(pg) then return c.label.Text end
    if c and not c.label and os.clock() - c.at < 3 then return nil end
    local label
    for _, d in ipairs(pg and pg:GetDescendants() or {}) do
        if d.Name == group then
            local inner = d:FindFirstChild(child, true)
            local v = inner and inner:FindFirstChild("Value", true)
            if v and v:IsA("TextLabel") then label = v; break end
        end
    end
    Screen.values[id] = { at = os.clock(), label = label }
    return label and label.Text
end

-- O jogador consegue ver este texto agora.
function Screen.seen(label)
    return Screen.isVisible(label) and Screen.onScreen(label) and (label.TextTransparency or 0) < 0.9
end

-- Vida do personagem de 0 a 1: a menor entre o Humanoid e a barra VIDA da tela. No relatorio da v3 a barra dizia
-- "20 / 1.7k" e o hub, que so olhava o Humanoid, continuava lutando.
function World.health(hum)
    local ratio = hum.MaxHealth > 0 and hum.Health / hum.MaxHealth or 1
    local cur, max = Logic.vital(Screen.value(NAMES.Vitals, "Health") or "")
    return cur and math.min(ratio, cur / max) or ratio
end

-- Botao do jogo cujo texto e uma das palavras (na ordem de prioridade); `skip` = botoes ja apertados.
function Screen.findButton(words, skip)
    local list, texts = {}, {}
    for _, b in ipairs(Screen.scan(true).buttons) do
        if not (skip and skip[b]) then
            table.insert(list, b)
            table.insert(texts, Screen.buttonText(b))
        end
    end
    local i = Logic.pickButton(texts, words)
    return i and list[i] or nil
end

-- Jogos escondem telas empurrando para fora do monitor; Visible continua verdadeiro.
function Screen.onScreen(g)
    local size, inset, vp = g.AbsoluteSize, GuiService:GetGuiInset(), workspace.CurrentCamera.ViewportSize
    local c = g.AbsolutePosition + size / 2
    return size.X >= 4 and size.Y >= 4 and c.X >= 0 and c.X <= vp.X and c.Y >= -inset.Y and c.Y <= vp.Y - inset.Y
end

-- Tudo que da para escolher na tela: { gui, text, word, digit, button }. O texto pode estar dentro do botao ou solto em
-- cima de um botao sem texto; o numero do atalho pode estar num texto separado, ao lado.
-- As abas do chat ("ALL 0", "SQUAD 0", vistas no relatorio da v10) tem numero, mas nao sao opcao de conversa.
local CHAT_TABS = {}
for _, w in ipairs({ "all", "squad", "party", "guild", "clan", "team", "world", "global", "server", "trade", "system", "whisper", "general", "friends", "local",
    "todos", "todas", "tudo", "esquadrao", "grupo", "guilda", "cla", "equipe", "time", "mundo", "servidor", "troca", "trocas", "comercio", "sistema", "sussurro",
    "geral", "amigos" }) do CHAT_TABS[w] = true end
function Screen.isScene(text) return string.find(Logic.fold(text), "%(e?spac[eo]%)$") ~= nil end -- "CUT (SPACE)", "FLAME (SPACE)"
function Screen.choices()
    local out, empty, digits = {}, {}, {}
    for _, b in ipairs(Screen.buttons) do
        if Screen.onScreen(b) and not Screen.inMenu(b) then
            local text = Screen.buttonText(b)
            if string.find(Logic.plain(text), "%a") then
                table.insert(out, { gui = b, text = text, button = true })
            else
                table.insert(empty, b)
            end
        end
    end
    for _, t in ipairs(Screen.texts) do
        local inButton, cur = false, t
        while cur and not inButton do inButton, cur = cur:IsA("GuiButton"), cur.Parent end
        if not inButton and Screen.onScreen(t) and not Screen.inMenu(t) then
            local c, size = t.AbsolutePosition + t.AbsoluteSize / 2, t.AbsoluteSize
            if string.match(t.Text, "^%W*[1-9]%W*$") then
                table.insert(digits, { text = string.match(t.Text, "%d"), x = c.X, y = c.Y })
            elseif #t.Text < 60 then
                local under
                for _, b in ipairs(empty) do
                    local p, z = b.AbsolutePosition, b.AbsoluteSize
                    if c.X >= p.X and c.X <= p.X + z.X and c.Y >= p.Y and c.Y <= p.Y + z.Y and z.Y <= size.Y * 4 + 20
                        and (not under or z.X * z.Y < under.AbsoluteSize.X * under.AbsoluteSize.Y) then
                        under = b
                    end
                end
                table.insert(out, { gui = under or t, text = t.Text, button = under ~= nil })
            end
        end
    end
    for _, c in ipairs(out) do
        c.word, c.digit = Logic.choice(c.text)
        c.scene = Screen.isScene(c.text)
        if CHAT_TABS[c.word] then
            c.digit = nil
        elseif not c.digit and not c.scene then
            local p, best = c.gui.AbsolutePosition + c.gui.AbsoluteSize / 2, 160
            for _, d in ipairs(digits) do
                if math.abs(d.y - p.Y) < 24 and math.abs(d.x - p.X) < best then c.digit, best = d.text, math.abs(d.x - p.X) end
            end
        end
    end
    return out
end

------------------------------------------------------------------------------------------------
-- Entrada: mouse, teclas, botoes e prompts
------------------------------------------------------------------------------------------------
local Input = {}
local SPOTS = { { 0.5, 0.45 }, { 0.5, 0.62 }, { 0.65, 0.5 }, { 0.35, 0.5 }, { 0.78, 0.4 }, { 0.22, 0.4 }, { 0.8, 0.65 }, { 0.2, 0.65 } }

-- x, y contam a barra do topo; AbsolutePosition e GetGuiObjectsAtPosition nao contam.
function Input.hubCovers(x, y)
    local inset = GuiService:GetGuiInset()
    x, y = x - inset.X, y - inset.Y
    for _, f in ipairs(State.hubFrames) do
        if f.Visible and f.Parent then
            local p, s = f.AbsolutePosition, f.AbsoluteSize
            if x >= p.X - 8 and x <= p.X + s.X + 8 and y >= p.Y - 8 and y <= p.Y + s.Y + 8 then return f end
        end
    end
    return false
end

-- loose: aceita paineis por cima (so foge do hub e de botoes).
function Input.isFree(x, y, loose)
    if Input.hubCovers(x, y) then return false end
    local inset = GuiService:GetGuiInset()
    x, y = x - inset.X, y - inset.Y
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local ok, objs = pcall(function() return pg:GetGuiObjectsAtPosition(x, y) end)
    if ok and type(objs) == "table" then
        for _, o in ipairs(objs) do if o.Visible and (o:IsA("GuiButton") or o.Active and not loose) then return false end end
    end
    return true
end

-- Ponto do clique: em cima do alvo se ele estiver na tela e livre; senao um ponto sem interface.
function Input.clickPoint(targetPos)
    local cam = workspace.CurrentCamera
    if targetPos then
        local p, onScreen = cam:WorldToViewportPoint(targetPos)
        if onScreen and p.Z > 0 and Input.isFree(p.X, p.Y) then return p.X, p.Y end
    end
    for _, loose in ipairs({ false, true }) do -- um painel do jogo cobrindo a tela toda nao pode calar o ataque
        for _, s in ipairs(SPOTS) do
            local x, y = cam.ViewportSize.X * s[1], cam.ViewportSize.Y * s[2]
            if Input.isFree(x, y, loose) then return x, y end
        end
    end
    return nil
end

-- Poe o mouse em cima do mob: skills de grimorio saem na direcao dele. Com o mouse livre quem mira e Combat.hookAim.
function Input.aim(targetPos)
    if CONFIG.Farm.FreeMouse then return end
    local p, onScreen = workspace.CurrentCamera:WorldToViewportPoint(targetPos)
    if onScreen and p.Z > 0 then VirtualInputManager:SendMouseMoveEvent(p.X, p.Y, game) end
end

-- Com o mouse livre, o mouse so pode ser usado quando o jogador saiu: nenhuma tecla nem movimento dele nos ultimos AWAY segundos.
Input.AWAY, Input.humanAt, Input.pressedAt = 90, os.clock(), os.clock() -- pressedAt: so tecla, clique ou toque
function Input.mouseOk() return not CONFIG.Farm.FreeMouse or CONFIG.Farm.MouseWhenAway and os.clock() - Input.humanAt > Input.AWAY end
function Input.human(i)
    if os.clock() - VirtualInputManager.at < 0.4 then return end -- foi o proprio hub
    local kind = i.UserInputType
    if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseButton2 or kind == Enum.UserInputType.Keyboard
        or kind == Enum.UserInputType.Touch then
        Input.humanAt, Input.pressedAt = os.clock(), os.clock()
    elseif kind == Enum.UserInputType.MouseMovement or kind == Enum.UserInputType.MouseWheel then
        Input.humanAt = os.clock()
    end
end
connect(UserInputService.InputBegan, Input.human)
connect(UserInputService.InputChanged, Input.human)

-- away: vale tambem com o mouse livre, se o jogador saiu.
function Input.click(targetPos, away)
    if CONFIG.Farm.FreeMouse and not (away and Input.mouseOk()) then return false end
    local x, y = Input.clickPoint(targetPos)
    if not x then return false end
    VirtualInputManager:SendMouseMoveEvent(x, y, game)
    VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
    return true
end

function Input.key(name)
    local key = Enum.KeyCode[name]
    VirtualInputManager:SendKeyEvent(true, key, false, game)
    task.wait(0.07)
    VirtualInputManager:SendKeyEvent(false, key, false, game)
end

-- Chama direto as funcoes ligadas ao botao. false se nao houver nenhuma.
function Input.signal(btn)
    if type(getconnections) ~= "function" or not btn:IsA("GuiButton") then return false end
    for _, sig in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
        local fired = false
        local ok, conns = pcall(getconnections, btn[sig])
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do
                if c.Function then task.spawn(c.Function); fired = true end
            end
        end
        if fired then return true end
    end
    return false
end

-- Clique de mouse no centro. Se a HUD do hub estiver por cima, ela some durante o clique; com a tela preta some so o botao, para o jogo nao aparecer.
-- manual: o jogador acabou de pedir (codigos), entao vale mesmo com o mouse livre.
function Input.clickGui(g, manual)
    if not manual and not Input.mouseOk() then return end
    local c = g.AbsolutePosition + g.AbsoluteSize / 2 + GuiService:GetGuiInset()
    local covered = Input.hubCovers(c.X, c.Y)
    if covered and CONFIG.Eco.Black then covered.Visible = false elseif covered then State.gui.Enabled = false end
    VirtualInputManager:SendMouseMoveEvent(c.X, c.Y, game)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, true, game, 0)
    task.wait(0.06)
    VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, false, game, 0)
    if covered and not State.gui.Enabled then State.gui.Enabled = true elseif covered then covered.Visible = true end
end

function Input.press(btn, manual)
    if not Input.signal(btn) then Input.clickGui(btn, manual) end
end

-- Segura de verdade, pelo tempo que o objeto pede. fireproximityprompt vem antes; isto e para quando o jogo confere o tempo.
Input.free = function() end -- desce da vassoura; definida junto com ela
function Input.hold(prompt)
    Input.free()
    local done = false
    local c = prompt.Triggered:Connect(function() done = true end)
    local time = (prompt.HoldDuration or 0) + 0.25
    prompt:InputHoldBegin()
    task.wait(time)
    prompt:InputHoldEnd()
    task.wait(0.1)
    if not done and prompt.Parent and prompt.Enabled then
        local key = prompt.KeyboardKeyCode or Enum.KeyCode.E
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(time)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end
    c:Disconnect()
end

-- Escolhe uma opcao do jogo. Cada nova tentativa no mesmo botao usa outra forma: funcao do botao, clique, tecla do atalho.
-- A que funcionar (Input.worked) passa a ser a primeira. Medido no relatorio da v3: a funcao do botao funcionou.
Input.best = "funcao"
local DIGIT_KEYS = { ["1"] = "One", ["2"] = "Two", ["3"] = "Three", ["4"] = "Four", ["5"] = "Five" }
Input.tries, Input.log = {}, {}
function Input.ways(c)
    local order = CONFIG.Farm.FreeMouse and {} or { "clique" }
    if DIGIT_KEYS[c.digit or ""] then table.insert(order, "tecla " .. c.digit) end
    if c.scene then table.insert(order, "tecla espaco") end
    if c.gui:IsA("GuiButton") and type(getconnections) == "function" then table.insert(order, "funcao") end
    if CONFIG.Farm.FreeMouse and Input.mouseOk() then table.insert(order, "clique") end
    return order
end

function Input.choose(c)
    local order = Input.ways(c)
    for i, how in ipairs(order) do
        if Input.best and string.sub(how, 1, #Input.best) == Input.best then table.insert(order, 1, table.remove(order, i)); break end
    end
    local n = Input.tries[c.gui] or 0
    Input.tries[c.gui] = n + 1
    local how = order[n % #order + 1]
    if how == "clique" then
        Input.clickGui(c.gui)
    elseif how == "funcao" then
        Input.signal(c.gui)
    else
        Input.key(c.scene and "Space" or DIGIT_KEYS[c.digit])
    end
    c.how = how
    table.insert(Input.log, ("%s em '%s'"):format(how, c.text))
    if #Input.log > 15 then table.remove(Input.log, 1) end
end

function Input.worked(c)
    Input.tries[c.gui] = nil
    Input.best = string.match(c.how, "^%a+")
    Input.log[#Input.log] = Input.log[#Input.log] .. " -> funcionou"
end

function Input.prompt(prompt)
    Input.free()
    if type(fireproximityprompt) == "function" then
        fireproximityprompt(prompt)
    else
        prompt:InputHoldBegin()
        task.wait(prompt.HoldDuration + 0.1)
        prompt:InputHoldEnd()
    end
end

-- Comeca uma interacao de um jeito diferente a cada tentativa: pedido direto, a tecla que o jogador apertaria (E) e segurar
-- pelo proprio objeto. No video da v10 a fogueira sagrada nao abriu com um pedido so, e o jogador teve de apertar E.
function Input.start(prompt, n)
    Input.free()
    local way = (n - 1) % 3 + 1
    if way == 1 and type(fireproximityprompt) == "function" then
        fireproximityprompt(prompt)
        return "pedido direto"
    end
    local time = (prompt.HoldDuration or 0) + 0.12
    if way == 2 then
        local key = prompt.KeyboardKeyCode or Enum.KeyCode.E
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(time)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
        return "tecla " .. key.Name
    end
    prompt:InputHoldBegin()
    task.wait(time)
    prompt:InputHoldEnd()
    return "segurar o objeto"
end

------------------------------------------------------------------------------------------------
-- Movimento: so voando, com velocidade limitada e sem colisao
------------------------------------------------------------------------------------------------
-- Quem bateu no personagem; as funcoes ficam na parte do ciclo do farm. list: por Model; recent: o que mudou no personagem ha pouco; traces: quantas
-- vezes cada coisa mudou na hora de um golpe levado.
local Foe = { list = {}, skip = setmetatable({}, { __mode = "k" }), swingAt = setmetatable({}, { __mode = "k" }), snap = setmetatable({}, { __mode = "k" }),
    recent = {}, traces = {}, log = {}, how = {}, at = -99, hits = 0, swings = 0, busy = false }
local Move = { goal = nil, follow = nil, offset = Vector3.new(0, 5, 0), side = Vector3.new(0, 0, 1), collide = {}, noclipParts = {}, open = {}, opened = 0, pulls = {}, slow = 1,
    combat = false, castAt = -99, followAt = -99, groundAt = -99, pullCount = 0, pullFight = 0, dashes = 0, yields = 0, trail = {}, log = {},
    tally = {}, skills = {} }

local function flatDist(a, b) return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude end

------------------------------------------------------------------------------------------------
-- Vassoura do jogo: faz toda viagem, com W e Q apertados e a camera virada para o destino; o hub so ajusta a posicao no fim, montado. MEDIDO pelo Pedro: R monta e desmonta, e ela so anda com W e Q juntos. MEDIDO nos relatorios da v17 a
-- v20: montado, o personagem tem o atributo Broom = "Fly", mesmo com o grimorio na mao.
-- DA WIKI grimoireseras.wiki/guides/broom-flight, lida em 23/12/2026 e NAO conferida no jogo: acelerar gasta mana.
-- MEDIDO no relatorio da v25 (nivel 2006, 3 viagens): segue a camera (5 graus de diferenca), 134 studs por segundo no plano e 97 descendo com a
-- camera para baixo, mana igual do comeco ao fim e 0 puxoes. Com o noclip ligado parou duas vezes no caminho, e o Pedro viu que era em parede.
-- NAO MEDIDO: se sobe com a camera para cima (a v25 so olhava depois de 1,5 s, com a subida ja feita) e o que segura na parede: colisao que o jogo
-- religa ou checagem da propria vassoura. Broom.snag anota as duas coisas e o relatorio mostra.
------------------------------------------------------------------------------------------------
-- MIN: acima desta distancia so W e Q levam; NEAR e REACH: a que distancia solta as teclas; mine: foi o hub que montou
local Broom = { MIN = 40, NEAR = 10, REACH = 35, held = false, flying = false, mine = false, fails = 0, nextAt = -99, offAt = -99, flownAt = -99, leaving = -99, trips = 0, arrived = 0, log = {}, hits = 0, misses = 0, benched = false, noFight = false,
    turn = { n = 0, sum = 0 }, bumps = 0, climb = -99 }

function Broom.state()
    local char = World.character()
    if char then
        local b = char:GetAttribute("Broom")
        if b ~= nil then return b ~= false and b ~= 0 and b ~= "" end
        if char:FindFirstChild("BroomVisual") then return true end
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") and string.find(string.lower(t.Name), "broom") then return true end
        end
    end
    -- atributos no jogador: nenhum foi visto mudando ao montar (GrimoireFlight e sempre "Own")
    local b = LocalPlayer:GetAttribute("Broom")
    if b ~= nil then return b ~= false and b ~= 0 and b ~= "" end
    local f = LocalPlayer:GetAttribute("Flight")
    if type(f) == "boolean" then return f end
    if type(f) == "number" then return f > 0 end
    local gf = LocalPlayer:GetAttribute("GrimoireFlight")
    if type(gf) == "string" and gf ~= "Own" and gf ~= "" then return true end
    return nil
end

-- W e Q juntos. So Broom.travel aperta, e todo caminho de saida (chegada, morte, erro, farm desligado) passa por hands(false).
function Broom.hands(on)
    if on and Broom.held then
        if os.clock() - Broom.pressAt < 1 then return end
        Broom.pressAt = os.clock()
        for _, k in ipairs({ "W", "Q" }) do -- outra coisa soltou a tecla: aperta de novo, sem soltar a que continua
            if not UserInputService:IsKeyDown(Enum.KeyCode[k]) then VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[k], false, game) end
        end
        return
    end
    if on == Broom.held then return end
    Broom.held, Broom.pressAt = on, os.clock()
    for _, k in ipairs({ "W", "Q" }) do VirtualInputManager:SendKeyEvent(on, Enum.KeyCode[k], false, game) end
end

-- Quem ja montou nesta sessao ganha um segundo R: o primeiro pode se perder.
function Broom.mount(alive)
    if Broom.state() == true then Broom.ok = true; return true end
    for _ = 1, Broom.ok and 2 or 1 do
        if not alive() or Broom.blocked() then break end
        Broom.mine = true
        Input.key("R")
        local limit = os.clock() + (Broom.ok and 1.5 or 1) -- nas versoes v18 a v22 a leitura ja tinha mudado 0,6 s depois do R
        repeat task.wait(0.05) until Broom.state() == true or os.clock() > limit
        if Broom.state() == true then break end
    end
    Broom.mine = Broom.state() == true
    Broom.ok = Broom.mine or Broom.ok
    return Broom.mine
end

-- Altura do piso logo embaixo, ou nil se nao houver onde pisar.
function Broom.floor(at, reach)
    local params = RaycastParams.new()
    params.RespectCanCollide, params.FilterDescendantsInstances = true, { LocalPlayer.Character }
    local hit = workspace:Raycast(at + Vector3.new(0, 1, 0), Vector3.new(0, -reach, 0), params)
    return hit and hit.Position.Y
end

-- Sai da vassoura antes de o script mexer no personagem. Se o R nao tirar, segue assim mesmo e so tenta de novo em 10 s.
function Broom.dismount()
    Broom.hands(false)
    Broom.flying = false
    if Broom.state() ~= true then Broom.mine = false; return end
    if os.clock() < Broom.offAt or UserInputService:GetFocusedTextBox() then return end
    local _, _, root = World.character()
    local floor = root and Broom.floor(root.Position, State.farming and 25 or 1000)
    if root and not floor then return end -- no alto ou no vazio: descer seria cair
    Broom.leaving = os.clock() + 2 -- a colisao volta antes de descer, para ele nao passar pelo piso
    if not Move.sunk then
        local up = floor and floor + 3 - root.Position.Y or 0
        if up > 0 then -- os pes estao enterrados no piso: sobe antes, senao ele cai por dentro
            root.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, up, 0), root.Position + Vector3.new(0, up, 0) + Move.side * -1)
            if Move.goal and Move.goal.Y < floor + 3 then Move.goal = Vector3.new(Move.goal.X, floor + 3, Move.goal.Z) end
        end
        Move.solid()
    end
    for _ = 1, 2 do
        Input.key("R")
        local limit = os.clock() + 0.8
        repeat task.wait(0.03) until Broom.state() ~= true or os.clock() > limit
        if Broom.state() ~= true then Broom.mine = false; break end
    end
    Broom.leaving = -99
    if Broom.state() == true then Broom.offAt = os.clock() + 10 end
end

Input.free = Broom.dismount

-- Fica montado para tudo? Nao, se os golpes montado nao contarem (Broom.landed).
function Broom.rides()
    return State.farming and not Broom.noFight and not Broom.benched
end

-- Solta W e Q e segue montado, ou desce se nao for para ficar.
function Broom.leave()
    if not (Broom.rides() and Broom.state() == true) then Broom.dismount(); return end
    Broom.hands(false)
    Broom.flying = false
end

-- Monta para um trecho curto ou para a luta. Devolve true se tentou.
function Broom.saddle(alive)
    if not Broom.rides() or Broom.state() == true or os.clock() < Broom.nextAt or Move.sunk or Broom.blocked() then return false end
    if Broom.mount(alive) then Broom.fails = 0
    elseif alive() and not Broom.blocked() then Broom.fail(false, "o R não montou") end
    return true
end

-- Um golpe acertou. mounted: ele estava na vassoura. bench: { at, id } de quando desceu nesta luta porque montado nada acertava; a pe, da mesma posicao, acertou
-- logo em seguida: o problema era a vassoura.
function Broom.landed(mounted, bench, id)
    if mounted then Broom.hits, Broom.misses = Broom.hits + 1, 0; return end
    if not bench or bench.seen or bench.id ~= id or os.clock() - bench.at > 4 then return end
    bench.seen = true
    Broom.misses += 1
    if not Broom.noFight and (Broom.hits == 0 or Broom.misses >= 2) then
        Broom.noFight = true
        notify("Os golpes não contam em cima da vassoura. Vou lutar a pé e usar a vassoura só para viajar.")
    end
end

-- Nao deu. moved: chegou a andar bastante. Broom.waits: vale esperar e tentar de novo; false so quando o R falhou tres vezes seguidas, e ai o hub vai
-- andando enquanto ela descansa.
function Broom.fail(moved, why)
    Broom.fails = moved and 0 or Broom.fails + 1
    local seat = why == "o R não montou"
    Broom.waits = not seat or Broom.fails < 3
    Broom.nextAt = os.clock() + (moved and 0.5 or not seat and 1 or Broom.waits and 1 or math.min(4 * 2 ^ (Broom.fails - 3), 30))
    if seat and Broom.fails == 5 then notify("Não consegui montar na vassoura. Vou andando e tento de novo de tempos em tempos.") end
end

function Broom.far(from, goal) return flatDist(from, goal) > Broom.MIN end

function Broom.wants(from, goal)
    return Broom.far(from, goal) and os.clock() >= Broom.nextAt and not Broom.blocked()
end

-- Longe, com a vassoura so descansando ou com chat, cena ou minijogo na tela: espera onde esta. O limite so conta fora de minijogo, para uma cena que nunca
-- acaba nao parar o farm.
function Broom.wait(goal, alive)
    local _, _, root = World.character()
    if not root or not Broom.far(root.Position, goal) then return end
    local function resting() return Broom.waits and os.clock() < Broom.nextAt end
    if not (resting() or Broom.blocked()) then return end
    local limit = os.clock() + 40
    Move.rise()
    if not Move.paused then Move.goal, Move.follow = root.Position, nil end
    while alive() and root.Parent and (resting() or Broom.blocked()) and os.clock() < limit do
        if Move.paused then limit += Move.idle(alive) else task.wait(0.05) end
    end
end

-- Parede ou morro na altura em que ela esta voando: acha a menor altura, ate 400 studs acima, em que a frente esta livre, e passa por cima.
function Broom.scan(pos, goal)
    local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
    local far = math.min(flat.Magnitude - Broom.NEAR, 900)
    Broom.wall, Broom.high = nil, false
    if far < 10 then return end
    local params = RaycastParams.new()
    if os.clock() < Broom.climb then -- uma parede segurou mesmo aberta: por um tempo desvia de tudo
        params.FilterDescendantsInstances, params.RespectCanCollide = { LocalPlayer.Character }, true
    else -- parede e construcao ele atravessa (Move.clear); so o Terrain nao abre
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if not terrain then return end
        params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { terrain }
    end
    -- a descida comeca longe do destino: com um morro na linha ate ele, segue na altura em que esta
    local down = goal + Vector3.new(0, 8, 0) - pos
    Broom.high = down.Y < -10 and workspace:Raycast(pos, down.Unit * math.max(math.min(down.Magnitude - 20, 900), 1), params) ~= nil
    for _, up in ipairs({ 0, 40, 80, 160, 280, 400, 600, 900 }) do
        local hit = workspace:Raycast(pos + Vector3.new(0, up, 0), flat.Unit * far, params)
        if up == 0 then
            if not hit then return end
            Broom.wall = { name = hit.Instance:GetFullName(), dist = (hit.Position - pos).Magnitude }
        end
        if not hit or up == 900 then Broom.cruise = math.max(Broom.cruise, pos.Y + up + 15); return end
    end
end

-- Bateu e parou mesmo com o noclip (visto no relatorio da v25): desvia do que tiver colisao por 10 s e passa por cima. Anota em que bateu e se alguma parte do
-- personagem estava com colisao, para saber quem segura.
function Broom.snag(root, goal)
    local flat, solid = Vector3.new(goal.X - root.Position.X, 0, goal.Z - root.Position.Z), {}
    for p in pairs(Move.noclipParts) do if p.CanCollide and #solid < 4 then table.insert(solid, p.Name) end end
    Broom.bumps += 1
    Broom.climb = os.clock() + 10
    if not State.dungeon then Broom.cruise = math.max(Broom.cruise, root.Position.Y + 80) end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = workspace:Raycast(root.Position, flat.Unit * 30, params)
    if hit or not Broom.bump then Broom.bump = ("%s | %s"):format(hit and ("%s (%s) a %d studs"):format(hit.Instance:GetFullName(), hit.Instance.ClassName, (hit.Position - root.Position).Magnitude) or "nada visto na frente",
        #solid > 0 and "colisao ligada em " .. table.concat(solid, ", ") or "noclip ativo em todas as partes") end
end

-- Vai de vassoura ate perto do destino. Devolve true, ou false e o motivo.
function Broom.travel(goal, alive)
    Move.rise()
    local _, _, root = World.character()
    if Move.goal or Move.follow then Move.goal, Move.follow = root.Position, nil end -- estava no ar: fica parado enquanto monta
    if not Broom.mount(alive) then
        if not alive() or Broom.blocked() then return false, "largou" end -- interrompido: nao e falha dela
        Broom.note({ from = flatDist(root.Position, goal), at = os.clock(), top = 0 }, "o R não montou")
        Broom.fail(false, "o R não montou")
        return false, "o R não montou"
    end
    Move.goal, Move.follow, Move.last = nil, nil, nil -- um destino esquecido prenderia a vassoura no lugar
    local now = os.clock()
    local trip = { from = flatDist(root.Position, goal), at = now, top = 0, mana = LocalPlayer:GetAttribute("CurrentMana") }
    local best, bestAt, againAt, mark, markAt, speed, why = trip.from, now, now, nil, now, 0, nil
    local still, level, lookAt, fast = 0, 0, now, 0
    Broom.wall, Broom.flat, Broom.high = nil, false, false
    local cave = State.dungeon ~= nil -- la dentro vai em linha reta pelas paredes: subir sairia da dungeon
    Broom.goal, Broom.cruise = goal, cave and goal.Y + 4 or math.max(Broom.low and math.min(root.Position.Y, goal.Y + 60) or root.Position.Y, goal.Y) + CONFIG.Move.FlyAltitude
    repeat
        _, _, root = World.character()
        now = os.clock()
        local dist = root and flatDist(root.Position, goal)
        if not root then
            why = "morreu"
        elseif not alive() then
            why = "largou"
        elseif dist <= math.min(Broom.NEAR + speed * 0.2, Broom.REACH) then
            why = "chegou"
        elseif Broom.blocked() then
            Broom.hands(false)
            Broom.flying, bestAt, mark = false, now, nil
        elseif Broom.state() ~= true then
            why = "caiu da vassoura"
        else
            Broom.flying, Broom.flownAt = true, now
            Broom.hands(true)
            if not mark then mark, markAt = root.Position, now end
            if now - markAt >= 0.5 then
                local up
                speed, up = Broom.measure(root.Position - mark, now - markAt, now - trip.at)
                fast = (root.Position - mark).Magnitude / (now - markAt) -- subindo rente a uma parede ela anda, so que para cima
                trip.top, mark, markAt = math.max(trip.top, fast), root.Position, now
                still = fast < 6 and still + 1 or 0
                level = up and up < 3 and speed > 40 and level + 1 or 0
                if level >= 3 then Broom.flat = true end -- a camera aponta para cima e ela nao sobe: segue reto, que e mais rapido
            end
            if now >= lookAt and not cave then
                lookAt = now + 0.2
                Broom.scan(root.Position, goal)
            end
            if still >= 2 and (trip.top > 30 or cave or Broom.wall and Broom.wall.dist < 20) then Broom.snag(root, goal); still = 0 end
            if dist < best - 5 then best, bestAt = dist, now end
            if dist > best + 100 then
                why = "foi para o lado errado"
            elseif now - bestAt > 6 then
                why = "não avançou"
            elseif now - againAt > 4 and (now - bestAt > 2.5 or fast < trip.top * 0.5) then
                -- parou ou perdeu o embalo (a tecla se perdeu, ou a mana do Q acabou e voltou): solta e aperta de novo
                againAt = now
                Broom.hands(false)
            end
        end
        if not why then task.wait(0.05) end
    until why
    Broom.hands(false)
    Broom.flying = false
    trip.left = root and flatDist(root.Position, goal) or best
    Broom.note(trip, why)
    if why == "chegou" then
        Broom.fails = 0
        Broom.arrived += 1
        if trip.from > 150 then Broom.pace = (trip.from - trip.left) / math.max(os.clock() - trip.at, 1) end -- a curta e quase so arrancada
    elseif why ~= "largou" and why ~= "morreu" then
        Broom.fail(trip.from - best > 100, why)
    end
    if cave and root and not Move.goal then Move.goal = root.Position end -- desmontar leva um instante, e embaixo pode nao ter nada
    if why ~= "largou" or not State.farming then Broom.leave() end -- so trocou de destino: a proxima viagem pode comecar agora
    Move.stop()
    if root then Move.giveWay(root.Position, "vassoura") end -- o embalo dela acaba antes de o hub encostar no destino
    return why == "chegou", why
end

-- Velocidade no chao e, com a camera apontando para cima, a de subida. Para o relatorio, se a vassoura vai para onde a camera olha.
function Broom.measure(moved, seconds, age)
    local flat = Vector3.new(moved.X, 0, moved.Z)
    local speed, rise = flat.Magnitude / seconds, moved.Y / seconds
    local want = Broom.dir
    if not want or age < 1 then return speed end
    if speed > 15 and age > 1.5 then
        local look = Vector3.new(want.X, 0, want.Z).Unit
        Broom.turn.n += 1
        Broom.turn.sum += math.deg(math.acos(math.clamp((look.X * flat.X + look.Z * flat.Z) / flat.Magnitude, -1, 1)))
    end
    if want.Y > 0.2 then Broom.rise = math.max(Broom.rise or 0, rise) end
    if want.Y < -0.3 then Broom.sink = math.min(Broom.sink or 0, rise) end
    return speed, want.Y > 0.2 and rise or nil
end

function Broom.note(trip, why)
    Broom.trips, Broom.why = Broom.trips + 1, why
    local mana = tonumber(trip.mana) and (", mana %d para %d"):format(trip.mana, tonumber(LocalPlayer:GetAttribute("CurrentMana")) or 0) or ""
    table.insert(Broom.log, ("%s: %d studs, faltaram %d, %d s, até %d studs por segundo%s"):format(why, trip.from, trip.left or trip.from, os.clock() - trip.at, trip.top, mana))
    if #Broom.log > 8 then table.remove(Broom.log, 1) end
end

-- Vira a camera para o destino a cada quadro, atras do personagem. O tipo da camera nao muda, entao nao ha o que devolver depois:
-- assim que a viagem para, ela volta a ser do jogador.
function Broom.steer(dt)
    if not Broom.flying then return end
    local cam = workspace.CurrentCamera
    local _, _, root = World.character()
    local want = cam and root and Logic.broomAim(root.Position, Broom.goal, Broom.flat and math.min(Broom.cruise, root.Position.Y) or Broom.cruise,
        Broom.wall and Broom.wall.dist, Broom.high)
    if not want then return end
    Broom.dir = want
    local look = cam.CFrame.LookVector
    local dir = look + (want - look) * (1 - math.exp(-10 * dt))
    dir = dir.Magnitude > 0.05 and dir.Unit or want
    local pivot = root.Position + Vector3.new(0, 2, 0)
    local zoom = math.clamp((cam.CFrame.Position - pivot).Magnitude, 10, 30)
    cam.CFrame = CFrame.lookAt(pivot - dir * zoom, pivot)
end
RunService:BindToRenderStep("GrimoiresHubBroom", Enum.RenderPriority.Last.Value, Broom.steer)

------------------------------------------------------------------------------------------------
-- Movimento montado (encostar e acompanhar) e a pe
------------------------------------------------------------------------------------------------
-- Fecha as paredes que Move.clear abriu: todas, ou so as que ja ficaram para tras.
function Move.shut(all)
    local _, _, root = World.character()
    for part, o in pairs(Move.open) do
        if all or not root or not part.Parent or os.clock() - o.at > 6 or (part.Position - root.Position).Magnitude > part.Size.Magnitude / 2 + o.reach + 10 then
            Move.open[part] = nil
            if part.Parent then part.CanCollide, part.CanQuery = true, o.query end
        end
    end
end

-- Abre so neste cliente as paredes a frente do personagem. O chao fica de fora, para nem ele nem os mobs cairem.
function Move.clear(root)
    local goal = Broom.flying and Broom.goal or Move.goal or Move.follow and Move.follow.Parent and Move.follow.Position + Move.offset
    if not goal then return end
    local pos, to = root.Position, goal - root.Position
    local dir = Broom.flying and Broom.dir or to.Magnitude > 1 and to.Unit
    if not dir then return end
    local reach = Broom.flying and 60 or math.min(math.clamp(CONFIG.Move.FlySpeed * Move.slow * 0.4, 12, 60), to.Magnitude + 4)
    local params, skip = RaycastParams.new(), { LocalPlayer.Character }
    params.RespectCanCollide, params.FilterDescendantsInstances = true, skip
    -- comeca um pouco atras: o Blockcast nao acha o que ja encosta nele no comeco
    local from = pos - dir * 6 + Vector3.new(0, 1.5, 0)
    local box = CFrame.lookAt(from, from + dir, math.abs(dir.Y) > 0.98 and Vector3.new(0, 0, 1) or Vector3.new(0, 1, 0))
    for _ = 1, 12 do
        local hit = workspace:Blockcast(box, Vector3.new(6, 6, 2), dir * (reach + 6), params)
        if not hit then break end
        local part = hit.Instance
        local floor = hit.Normal.Y > 0.7 and hit.Position.Y < pos.Y - 1 and hit.Position.Y < goal.Y
        if floor or part:IsA("Terrain") or not part.Anchored then
            table.insert(skip, part)
            params.FilterDescendantsInstances = skip
        else
            Move.open[part] = { at = os.clock(), reach = reach, query = part.CanQuery }
            Move.opened += 1
            part.CanCollide, part.CanQuery = false, false
        end
    end
end

function Move.solid()
    for part, was in pairs(Move.collide) do if part.Parent then part.CanCollide = was end end
    table.clear(Move.collide)
    Move.shut(true)
end

-- Fora da vassoura o hub so anda, como o jogador andaria. O chao, as paredes e a gravidade valem.
function Move.walk(root, goal, look)
    local _, hum = World.character()
    local pos, now = root.Position, os.clock()
    local w = Move.walking
    if not w or w.root ~= root then w = { root = root, at = -99, pos = pos, since = now }; Move.walking = w end
    local far = flatDist(pos, goal)
    local step = far > 1.5 and Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z).Unit * 5
    if step and State.dungeon and Broom.floor(pos, 25) and not Broom.floor(pos + step, 25) then -- beirada da dungeon: dali para baixo e so ceu
        if now - w.at > 0.2 then w.at = now; hum:MoveTo(pos) end
        w.pos, w.since = pos, now
    elseif step then
        if now - w.at > 0.2 then w.at = now; hum:MoveTo(goal) end
        if flatDist(pos, w.pos) > 2 then w.pos, w.since = pos, now
        elseif now - w.since > 1 then w.since, hum.Jump = now, true end -- degrau ou pedra no caminho
    else
        w.pos, w.since = pos, now
    end
    if look and far < 4 and flatDist(look, pos) > 0.5 then root.CFrame = CFrame.lookAt(pos, Vector3.new(look.X, pos.Y, look.Z)) end -- so vira para o mob
end
function Move.halt()
    local w = Move.walking
    Move.walking = nil
    local _, hum, root = World.character()
    if w and root and w.root == root then hum:MoveTo(root.Position) end
end

-- Solta o personagem para o jogo: em pe e com colisao.
function Move.release()
    Move.last = nil
    if Move.tilted then -- estava olhando para baixo: fica em pe antes de cair
        Move.tilted = false
        local _, _, root = World.character()
        if root then root.CFrame = CFrame.lookAt(root.Position, root.Position + Move.side * -1) end
    end
    Move.solid()
end

-- Piso firme embaixo de `from`, contando os lados: a beirada de uma parede nao serve. Devolve onde ficar em pe nele.
Move.FEET = { Vector3.new(0, 0, 0), Vector3.new(3, 0, 0), Vector3.new(-3, 0, 0), Vector3.new(0, 0, 3), Vector3.new(0, 0, -3) }
function Move.firm(from, reach)
    local params, skip, y = RaycastParams.new(), { LocalPlayer.Character }, nil
    params.RespectCanCollide, params.FilterDescendantsInstances = true, skip
    for _, side in ipairs(Move.FEET) do
        local hit
        for _ = 1, 8 do
            hit = workspace:Raycast(from + side, Vector3.new(0, -reach, 0), params)
            if not hit or hit.Instance.Anchored or hit.Instance:IsA("Terrain") then break end
            table.insert(skip, hit.Instance) -- mob, player ou peca solta nao e piso
            params.FilterDescendantsInstances, hit = skip, nil
        end
        if not hit or hit.Normal.Y < 0.7 or y and math.abs(hit.Position.Y - y) > 3 then return nil end
        y = y or hit.Position.Y
    end
    return Vector3.new(from.X, y + 3, from.Z)
end

-- Onde soltar o personagem sem ele cair no vazio, ou nil se pode soltar aqui mesmo. bad: lugares que ja nao serviram.
-- MEDIDO pelo Pedro na v36: a dungeon fica no ceu (Y perto de 6000) e soltar no meio do caminho entre as salas e morrer.
function Move.perch(root, bad)
    local d, pos = State.dungeon, root.Position
    Move.shut(true) -- parede ou piso que o hub abriu nao aparece no raio
    local list, up = { Move.ground }, Vector3.new(0, 6, 0)
    if d then
        local here = Move.firm(pos + Vector3.new(0, 1, 0), 14)
        if here and not bad then return here end
        table.insert(list, d.from)
        for _, at in ipairs(d.spots or {}) do table.insert(list, at) end
    else
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        if workspace:Raycast(pos, Vector3.new(0, -1000, 0), params) then return nil end -- no mapa aberto ele so desce ate o chao
        if not Move.ground or (Move.ground - pos).Magnitude > 600 then return nil end
    end
    table.sort(list, function(a, b) return (a - pos).Magnitude < (b - pos).Magnitude end)
    for i = 1, math.min(#list, 60) do
        local at = Move.firm(list[i] + up, 20)
        for _, no in ipairs(bad or {}) do if at and (at - no).Magnitude < 6 then at = nil end end
        if at then return at end
    end
    return Move.firm(pos, 300) or pos -- nada conhecido por perto: o que houver embaixo, ou segura no ar
end

-- Devolve o controle ao jogador: antes, leva ate um piso firme se embaixo nao houver onde cair. O Heartbeat solta quando chegar.
Move.LANDING = "Levando você até um piso firme antes de soltar."
Move.HOLDING = "Não achei piso firme por perto e estou segurando você no ar. Ligue o farm de novo ou monte na vassoura (R)."
function Move.drop(root)
    local spot = root and Move.perch(root)
    if not spot then Move.release(); return end
    Move.goal, Move.last = spot, nil
    Move.landing = { pos = spot, root = root, at = -99, bad = {}, from = root.Position, since = os.clock() }
    if (spot - root.Position).Magnitude > 15 then State.hint = Move.LANDING end
end

-- Um quadro da descida. Devolve true se soltou.
function Move.land(root, riding)
    local l, now = Move.landing, os.clock()
    if not l then return false end
    if not riding and not Move.sunk then -- a pe nao ha o que levar: so solta
        Move.landing, Move.goal = nil, nil
        Move.release()
        return true
    end
    if Move.goal ~= l.pos or Move.follow or root ~= l.root then -- outro voo assumiu, ou morreu
        if Move.goal == l.pos then Move.goal = nil end
        Move.landing = nil
        return false
    end
    if (root.Position - l.pos).Magnitude > 1 or now - Move.castAt < 1.2 or now - l.at < 0.5 then return false end -- a ultima skill ainda pode empurrar
    l.at = now
    if Move.firm(l.pos + Vector3.new(0, 1, 0), 8) or Broom.state() == true and not Broom.mine then -- montado pelo jogador
        Move.landing, Move.goal = nil, nil
        Move.landed = ("a %d studs de onde parou, em %.1f s, %d lugar(es) sem piso"):format((l.pos - l.from).Magnitude, now - l.since, #l.bad)
        if State.hint == Move.LANDING or State.hint == Move.HOLDING then State.hint = nil end
        Move.release()
        return true
    end
    table.insert(l.bad, l.pos)
    l.pos = Move.perch(root, l.bad) or root.Position
    Move.goal = l.pos
    if (l.pos - root.Position).Magnitude < 1 then State.hint = Move.HOLDING end
    return false
end

function Move.stop()
    local _, _, root = World.character()
    Broom.hands(false)
    Broom.flying = false
    Move.follow = nil
    if Move.landing and Move.goal == Move.landing.pos and not State.farming then return end -- ja esta descendo
    Move.goal = nil
    if Move.sunk then return end -- dentro do chao: o Heartbeat sobe ate a superficie e so la solta
    if State.dungeon and State.farming and root then Move.goal = root.Position else Move.drop(root) end -- na dungeon ele espera parado no ar
end

-- Sai de dentro do chao, no ritmo do voo, e espera chegar.
function Move.rise()
    if not Move.sunk then return end
    Move.goal, Move.follow = nil, nil
    local limit = os.clock() + 4
    while Move.sunk and os.clock() < limit do task.wait(0.05) end
end
-- Espera ate o personagem estar solto em cima de um piso.
function Move.settle()
    Move.rise()
    local limit = os.clock() + 40
    while Move.landing and os.clock() < limit do task.wait(0.05) end
end
-- Onde ele esta, ou a superficie logo acima se estiver dentro do chao.
function Move.here(root)
    local pos = root.Position
    return Move.sunk and Vector3.new(pos.X, math.max(pos.Y, Move.sunk.y), pos.Z) or pos
end

-- Enquanto um minijogo esta aberto o hub nao toca no personagem. MEDIDO no video da v10: o jogo leva o personagem para uns 10 m
-- da fogueira, e a etapa so contou nas vezes em que ele continuou la; quando o hub voou para longe, nao contou.
function Move.pause(on)
    if on and not Move.paused then
        Broom.hands(false)
        Broom.flying = false
        if Move.sunk then Move.goal, Move.follow = nil, nil else Move.release() end -- dentro do chao: sobe antes de soltar
    end
    Move.paused, Move.last = on, nil
end
-- Espera a pausa acabar; devolve quanto tempo passou.
function Move.idle(alive)
    local from = os.clock()
    while Move.paused and alive() do task.wait(0.05) end
    return os.clock() - from
end

-- Segundos para andar essa distancia de vassoura, pela media da ultima viagem que chegou. MEDIDO: ate 107 e 134 studs por segundo.
function Move.eta(dist)
    local fly = math.max(CONFIG.Move.FlySpeed * Move.slow, 1)
    if dist <= Broom.MIN then return dist / fly end
    return 1 + (dist - Broom.NEAR) / math.max(Broom.pace or 100, 1) + Broom.NEAR / fly
end

-- Fica parado onde esta enquanto segura ou espera alguma coisa.
function Move.stay()
    Broom.leave()
    local _, _, root = World.character()
    if root then Move.goal, Move.follow = Move.here(root), nil end
end

-- Noclip: desliga colisao das partes do personagem. Cache para nao chamar GetDescendants todo frame.
do
    local noclipChar, added, clearAt = nil, nil, -99
    connect(RunService.Stepped, function()
        if next(Move.open) then Move.shut(false) end
        local riding = Move.sunk or Broom.state() == true and os.clock() > Broom.leaving
        if not riding and next(Move.collide) then Move.solid() end -- a pe ele precisa do chao
        if not riding or not Move.sunk and (Move.paused or not (Move.goal or Move.follow or Broom.flying)) then return end
        local char, _, root = World.character()
        if not char then return end
        if root and os.clock() - clearAt > 0.08 and not Move.clearErr then
            clearAt = os.clock()
            local ok, err = pcall(Move.clear, root)
            if not ok then Move.clearErr = err; State.fault("noclip", err) end
        end
        if char ~= noclipChar then
            table.clear(Move.noclipParts)
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then Move.noclipParts[p] = true end
            end
            noclipChar = char
            if added then added:Disconnect() end
            added = connect(char.DescendantAdded, function(p) if p:IsA("BasePart") then Move.noclipParts[p] = true end end) -- vassoura e arma entram depois
        end
        for p in pairs(Move.noclipParts) do
            if not p.Parent then
                Move.noclipParts[p] = nil
            elseif p.CanCollide then
                Move.collide[p] = true
                p.CanCollide = false
            end
        end
    end)
end

-- O servidor puxou de volta: desacelera, ate o minimo de MIN studs por segundo.
Move.MIN = 27
function Move.onPull()
    local now = os.clock()
    Move.pullCount += 1
    if Move.combat then Move.pullFight += 1 end
    table.insert(Move.pulls, now)
    while now - Move.pulls[1] > 10 do table.remove(Move.pulls, 1) end
    if #Move.pulls < 3 then return end
    table.clear(Move.pulls)
    local floor = math.min(1, Move.MIN / CONFIG.Move.FlySpeed)
    if Move.slow <= floor then return end
    Move.slow = math.max(Move.slow * 0.75, floor)
    if Move.slow == floor then notify("O jogo está puxando o personagem de volta. O voo ficou no mínimo.") end
end

-- O jogo tambem move o personagem (skill que avanca, golpe com impulso, embalo da vassoura). Escrever a posicao por cima faz as duas brigarem, e o
-- servidor devolve o personagem. Entao o hub para de escrever ate ele ficar quieto por um instante, na luta ou fora dela. hold: espera pelo menos isso.
function Move.giveWay(pos, why, hold)
    if Broom.flying then return end -- atravessando uma parede montado: quem anda e o hub
    Move.yields += 1
    Move.yield = { at = os.clock(), quiet = os.clock(), pos = pos, from = pos, why = why, hold = hold or 0 }
end

-- Skill apertada: da a vez. A que costuma andar com ele depois de um tempo parada (Move.late) ganha mais tempo.
function Move.cast(key, pos)
    local s = Move.skills[key] or { casts = 0, late = 0 }
    Move.skills[key] = s
    s.casts += 1
    Move.castAt, Move.castKey = os.clock(), key
    if pos then Move.giveWay(pos, "skill", s.hold) end
end
-- O personagem saltou depois que o hub ja tinha voltado a escrever: conta uma vez por aperto. So vale como costume da tecla se passar de 3 em cada 10.
function Move.late()
    local s, since = Move.skills[Move.castKey], os.clock() - Move.castAt
    if not s or since > 2.2 or s.at == Move.castAt then return end
    s.at = Move.castAt
    s.late += 1
    if s.late >= 3 and s.late >= s.casts * 0.3 then s.hold = math.min(math.max(s.hold or 0, since + 0.2), 2.4) end
end

-- Por onde o personagem passou nos ultimos 4 s, quem quer que o estivesse levando.
function Move.mark(pos)
    local now, last = os.clock(), Move.trail[#Move.trail]
    if now - (Move.trailAt or -99) < 0.2 then return end
    if last and (last.pos - pos).Magnitude > 200 + 600 * (now - last.at) then Move.warpAt = now end -- o jogo levou ele para outro lugar de uma vez
    Move.trailAt = now
    table.insert(Move.trail, { at = Move.trailAt, pos = pos })
    if #Move.trail > 20 then table.remove(Move.trail, 1) end
end

-- Para o relatorio: o que acontecia em cada salto que nao foi o hub, de que tamanho, e se ele voltou para onde estava (o servidor devolvendo) ou
-- foi para um lugar novo (o proprio jogo andando com ele). A conta por motivo vale para a sessao toda.
function Move.note(pos, dist, goal)
    local now, back, last = os.clock(), nil, nil
    for _, t in ipairs(Move.trail) do
        if now - t.at > 0.15 and Logic.legDist(pos, (last or t).pos, t.pos) < 4 then back = now - t.at end
        last = t
    end
    local cast, swap, broom, kind, when = now - Move.castAt, now - Move.followAt, now - Broom.flownAt, nil, nil
    if broom < 2 then
        kind, when = "saindo da vassoura", broom
    elseif cast < 4 then
        kind, when = "skill " .. tostring(Move.castKey), cast
    elseif Move.sunk and not Move.follow then
        kind = "saindo do chao"
    elseif not Move.combat then
        kind = "viajando"
    elseif swap < 1.5 then
        kind, when = "troca de mob", swap
    else
        kind = (goal - pos).Magnitude > dist + 8 and "aproximando" or "batendo"
    end
    local t = Move.tally[kind] or { n = 0, back = 0, sunk = 0, out = 0 }
    Move.tally[kind] = t
    t.n += 1
    if back then t.back += 1 end
    if Move.sunk then t.sunk += 1 end
    if not Move.combat then t.out += 1 end
    table.insert(Move.log, ("%d studs (%d para cima), %s%s%s%s, %s"):format(dist, pos.Y - Move.last.Y, kind, when and (" ha %.1f s"):format(when) or "",
        Move.combat and "" or ", fora da luta", Move.sunk and ", dentro do chao" or "",
        back and ("voltou para onde estava ha %.1f s"):format(back) or "foi para um lugar novo"))
    if #Move.log > 8 then table.remove(Move.log, 1) end
end
function Move.reasons()
    local list = {}
    for kind, t in pairs(Move.tally) do table.insert(list, { kind = kind, t = t }) end
    table.sort(list, function(a, b) return a.t.n > b.t.n end)
    for i, x in ipairs(list) do list[i] = ("%s %d (voltou %d, no chao %d, fora da luta %d)"):format(x.kind, x.t.n, x.t.back, x.t.sunk, x.t.out) end
    return table.concat(list, " | ")
end
-- Das skills que ainda andavam com ele depois que o hub voltou a escrever: quantas vezes, e quanto o hub espera por elas.
function Move.lateText()
    local list = {}
    for key, s in pairs(Move.skills) do
        if s.late > 0 then table.insert(list, ("%s %d de %d%s"):format(key, s.late, s.casts, s.hold and (", espera %.1f s"):format(s.hold) or "")) end
    end
    table.sort(list)
    return table.concat(list, " | ")
end

connect(RunService.Heartbeat, function(dt)
    local _, _, root = World.character()
    if root then Move.mark(root.Position) end
    if Move.paused and not Move.sunk then return end
    local goal, look, riding = Move.goal, nil, Broom.state() == true
    if Move.follow then
        if not Move.follow.Parent then
            Move.follow, Move.last = nil, nil
            if State.dungeon and State.farming and root then Move.goal = Move.here(root) end
            return
        end
        look = Move.follow.Position
        goal = look + Move.offset
        if Move.upright then look = nil end
    end
    if Move.follow and not riding then -- a pe: do lado do mob, no chao
        goal, look = Move.follow.Position + Move.side * 3, Move.follow.Position
        if Move.sunk and root then goal = Vector3.new(root.Position.X, Move.sunk.y, root.Position.Z) end
    end
    if Move.follow and root and riding and Move.offset.Y < 0 then
        Move.sunk = { y = Move.follow.Position.Y + 1, low = goal.Y - 3, root = root } -- o mob esta de pe na superficie
    elseif Move.sunk and (Move.sunk.root ~= root or root.Position.Y >= Move.sunk.y - 0.5) then -- renasceu, ou ja saiu do chao
        Move.sunk = nil
        if not goal then Move.stop(); return end
    elseif Move.sunk and not goal then
        goal = Move.here(root)
    end
    if not root then Move.last, Move.yield = nil, nil; return end
    if Move.land(root, riding) then return end
    if not riding and not Move.sunk then
        Move.last, Move.yield = nil, nil
        if goal then Move.walk(root, goal, look) elseif Move.walking then Move.halt() end
        return
    end
    if Move.walking then Move.halt() end
    if goal and os.clock() - Move.groundAt > 1 and not Move.sunk and not Move.landing then
        Move.groundAt = os.clock()
        Move.ground = Move.firm(root.Position, 60) or Move.ground
    end
    local pos, now, y = root.Position, os.clock(), Move.yield
    if y then -- continua contando com o mob morto e entre um destino e outro: a skill nao para junto com a luta
        if (pos - y.pos).Magnitude > 12 * math.max(dt, 1 / 240) then y.quiet = now end
        y.pos, Move.last = pos, nil
        if now - y.at >= 2.5 or now - y.quiet >= 0.2 and now - y.at >= y.hold then
            if y.why == "skill" and (pos - y.from).Magnitude > 8 then Move.dashes += 1 end
            Move.yield, y = nil, nil
        end
    end
    if not goal then Move.last = nil; return end -- o que ele andar sem o hub segurar nao e puxao
    if y and not (Move.sunk and pos.Y < Move.sunk.low) then -- dentro do chao nao ha onde parar de cair
        local v = root.AssemblyLinearVelocity
        if v.Y < 0 then root.AssemblyLinearVelocity = Vector3.new(v.X, 0, v.Z) end -- so nao deixa cair: as partes estao sem colisao
        return
    end
    Move.yield = nil
    local jump = Move.last and (pos - Move.last).Magnitude or 0
    if jump > 8 then
        if now - Move.castAt < 1.2 then Move.dashes += 1 else Move.note(pos, jump, goal); Move.onPull() end -- skill que avanca tambem muda a posicao
    end
    if jump > 3 then Move.late(); Move.last = nil; Move.giveWay(pos, "salto"); if Move.yield then return end end
    local delta = goal - pos
    if Move.follow and delta.Magnitude < 1 then goal, delta = pos, Vector3.zero end -- desvio pequeno nao se corrige
    local step = (Move.sunk and math.min(CONFIG.Move.FlySpeed, 40) or CONFIG.Move.FlySpeed) * Move.slow * math.min(dt, 0.1) -- entra e sai do chao devagar
    local new = delta.Magnitude <= step and goal or pos + delta.Unit * step
    if look and (look - new).Magnitude > 0.5 then
        -- O golpe sai na frente do personagem: vira o corpo inteiro para o mob, inclusive para baixo.
        local dir = (look - new).Unit
        Move.tilted = math.abs(dir.Y) > 0.3
        root.CFrame = CFrame.lookAt(new, look, math.abs(dir.Y) > 0.98 and Move.side * -1 or Vector3.new(0, 1, 0))
    else
        local face = new + Vector3.new(delta.X, 0, delta.Z)
        if (face - new).Magnitude < 0.05 then
            local flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            face = new + (flat.Magnitude > 0.05 and flat or Move.side * -1)
        end
        root.CFrame = CFrame.lookAt(new, face)
    end
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    Move.last = new
end)

local function groundAt(x, z, fromY)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = workspace:Raycast(Vector3.new(x, fromY + 120, z), Vector3.new(0, -1000, 0), params)
    return hit and hit.Position.Y
end

-- Pede ao Roblox para carregar o destino antes de chegar (sem esperar a resposta).
function Move.preload(pos)
    task.spawn(function() pcall(LocalPlayer.RequestStreamAroundAsync, LocalPlayer, pos, 3) end)
end

-- Termina o caminho: montado, encosta no destino; sem conseguir montar, vai andando. Devolve true, false ou "vassoura" se for hora de W e Q.
function Move.near(goal, within, alive, toGround)
    Move.rise()
    local _, _, root = World.character()
    if not root then return false end
    if (goal - root.Position).Magnitude > 25 and not Broom.far(root.Position, goal) and Broom.saddle(alive) then -- longe, quem monta e Broom.travel
        _, _, root = World.character()
        if not root then return false end
    end
    Broom.leave()
    local at = goal
    if toGround and not State.dungeon then at = Vector3.new(goal.X, (groundAt(goal.X, goal.Z, root.Position.Y) or goal.Y) + 3, goal.Z) end
    local dist = (at - root.Position).Magnitude
    local limit = os.clock() + (Broom.state() == true and dist / (CONFIG.Move.FlySpeed * Move.slow) * 2 or dist / 10) + 6
    Move.goal, Move.follow = at, nil
    local function there()
        if Broom.state() == true then return (root.Position - at).Magnitude <= within end
        return flatDist(root.Position, at) <= math.max(within, 2) and math.abs(root.Position.Y - at.Y) <= math.max(within, 4) -- a pe nao da para escolher a altura
    end
    while Move.paused or not there() do
        if Move.paused then limit += Move.idle(alive) end
        if not alive() or not root.Parent or os.clock() > limit then
            Move.stop()
            return false
        end
        if flatDist(root.Position, at) <= 4 and at.Y - root.Position.Y > 4 then Broom.saddle(alive) end -- esta no alto: so montado
        if Broom.far(root.Position, goal) and (Broom.state() == true or Broom.wants(root.Position, goal)) then
            Move.goal = Move.here(root)
            return "vassoura"
        end
        task.wait(0.05)
    end
    Move.stop()
    return true
end

-- Presentes do evento de Natal; as funcoes ficam antes do ciclo do farm.
local Gift = { skip = setmetatable({}, { __mode = "k" }), info = setmetatable({}, { __mode = "k" }), first = setmetatable({}, { __mode = "k" }), fails = setmetatable({}, { __mode = "k" }), ended = setmetatable({}, { __mode = "k" }),
    mine = setmetatable({}, { __mode = "k" }), shy = setmetatable({}, { __mode = "k" }), foes = {}, usual = {}, fell = {}, fellN = 0, slain = 0, picked = 0, lag = 1.2, lives = {}, notes = {}, drops = {}, raw = {}, sightAt = -999, taken = 0, lost = 0, failed = 0,
    WORDS = { present = true, presente = true, gift = true, candy = true, doce = true }, EVENT = { christma = true, xma = true, natal = true, holiday = true }, -- sem o "s" do fim: Logic.key tira o plural
    EVIL = { santa = true, noel = true, krampu = true, christma = true, xma = true, natal = true, gift = true, present = true },
    GET = { open = true, collect = true, claim = true, grab = true, take = true, pick = true, loot = true, abrir = true, pegar = true, coletar = true, coleta = true, recolher = true },
    NO = { shop = true, store = true, loja = true, talk = true, speak = true, falar = true, conversar = true, buy = true, comprar = true, trade = true, trocar = true, exchange = true, portal = true, enter = true, entrar = true, purchase = true, robux = true, send = true, enviar = true, chest = true, bau = true } }

-- Vai ate `within` studs do destino: W e Q ate perto, e Move.near no fim. calm: nao para para revidar.
function Move.to(goal, within, alive, toGround, calm)
    local _, _, root = World.character()
    if not root then return false end
    if flatDist(root.Position, goal) > 150 then Move.preload(goal) end
    local function due() return not calm and Foe.due() ~= nil end
    local function go() return alive() and not due() end -- apanhou no caminho: para, revida e segue viagem
    local stalls, idle, fights = 0, 0, 0
    while true do
        _, _, root = World.character()
        if not root or not alive() then Move.stop(); return false end
        if due() then
            Foe.fight(alive)
            fights += 1
            calm = fights >= 3 -- mob atras de mob batendo: segue viagem, senao nunca chega na missao
            continue
        end
        if Broom.far(root.Position, goal) then
            Broom.wait(goal, go)
            if go() and Broom.wants(root.Position, goal) then
                local ok, why = Broom.travel(goal, go)
                idle = 0
                if why == "não avançou" or why == "foi para o lado errado" then
                    stalls += 1
                    if stalls >= 4 then Move.stop(); return false end
                end
                if not ok and Broom.waits then continue end
            elseif go() and (Broom.state() == true or Broom.waits) then -- cena que nao acaba
                idle += 1
                if idle >= 2 then Move.stop(); return false end
                continue
            end
            if not go() then continue end
        end
        local result = Move.near(goal, within, go, toGround)
        if result == true then return true end
        if result == false and alive() and not due() then return false end
        if result == "vassoura" then task.wait() end
    end
end

------------------------------------------------------------------------------------------------
-- Nivel e missao (lidos do jogo)
------------------------------------------------------------------------------------------------
local Quest = {}
local Track = { fails = {}, misses = {}, prompts = {}, useMarker = {}, starts = {}, used = {}, tries = {} } -- funcoes na parte do marcador
local Park = { list = {}, log = {}, bad = {}, deaths = {}, misses = {} } -- etapas deixadas de lado por um tempo; funcoes na parte do ciclo do farm
-- Minijogos da missao; as funcoes ficam depois das de Quest. hud: o que ja fazia parte da tela normal do jogo.
local Act = { hud = {}, tried = {}, since = {}, rest = {}, down = {}, strikes = {}, cleanAt = 0,
    at = -99, done = -99, busy = false, mouse = false, log = {}, notes = {}, noted = {}, ringFails = 0, ringAt = -99 }

function Quest.readLevel()
    local own = LocalPlayer:GetAttribute(NAMES.Level)
    if type(own) == "number" then return own, "atributo " .. NAMES.Level end
    local stats = LocalPlayer:FindFirstChild("leaderstats")
    local value = stats and stats:FindFirstChild("Level")
    if value and value:IsA("ValueBase") and tonumber(value.Value) then return tonumber(value.Value), "leaderstats" end
    for _, t in ipairs(Screen.scan().texts) do
        local n, fromBar = Logic.levelFromText(t.Text)
        if fromBar then
            Quest.barLevel = n
            break
        end
    end
    if Quest.barLevel then return Quest.barLevel, "barra de XP" end -- vale mesmo com a barra escondida por um dialogo
    local found -- na tela so vale se todos os textos "Lv. N" concordarem (marcadores de missao tambem usam isso)
    for _, t in ipairs(Screen.scan().texts) do
        local n = Logic.levelFromText(t.Text)
        if n and found and found ~= n then return nil end
        found = found or n
    end
    return found, found and "tela" or nil
end

function Quest.level()
    if CONFIG.Quest.Level > 0 then return CONFIG.Quest.Level, "digitado" end
    if not Quest.levelAt or os.clock() - Quest.levelAt > 1.5 then -- a varredura e pesada para rodar a cada volta
        Quest.levelAt = os.clock()
        Quest.levelValue, Quest.levelSource = Quest.readLevel()
    end
    return Quest.levelValue, Quest.levelSource
end

function Quest.extraMobs()
    local list = {}
    for part in string.gmatch(CONFIG.Farm.ExtraMobs, "[^,]+") do
        local n = Logic.trim(part)
        if n ~= "" then table.insert(list, n) end
    end
    return list
end

function Quest.selectedMobs()
    local list = Quest.extraMobs()
    for name, on in pairs(CONFIG.Farm.Mobs) do if on then table.insert(list, name) end end
    return list
end

-- Vale por 1 s: passa por todos os mobs do mapa, e a leitura da missao pergunta o tempo todo.
function Quest.knownNames()
    if Quest.names and os.clock() - Quest.namesAt < 1 then return Quest.names end
    local names, seen = {}, {}
    local function add(name)
        if not seen[name] then seen[name] = true; table.insert(names, name) end
    end
    for _, n in ipairs(Quest.extraMobs()) do add(n) end
    for _, e in ipairs(ROUTE) do for _, m in ipairs(e.mobs) do add(m) end end
    for name in pairs(Store.place().bosses) do if type(name) == "string" then add(name) end end -- morto ele some do mapa, e a missao continua sendo dele
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and not seen[model.Name] and not World.isPlayer(model) and World.hostile(model)
            and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then add(model.Name) end
    end
    Quest.names, Quest.namesAt = names, os.clock()
    return names
end

local function labelsUnder(parent)
    local parts = {}
    for _, d in ipairs(parent:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text ~= "" and Screen.isVisible(d) then table.insert(parts, d.Text) end
        if #parts > 12 then return nil end
    end
    return table.concat(parts, " ")
end

-- Contador num texto so dele ("3/6"). O "(3/4)" do titulo do capitulo conta etapas, nao abates.
local function countUnder(parent)
    for _, d in ipairs(parent:GetDescendants()) do
        if d:IsA("TextLabel") and not string.find(Logic.fold(d.Text), "%a") and Logic.parseCount(d.Text) and Screen.isVisible(d) then
            return Logic.parseCount(d.Text)
        end
    end
    return nil
end

-- Objetivos de matar que estao na tela: { mob, cur, max }. O nome pode estar no mesmo texto ou ao lado dele.
-- Vetor vindo de um atributo: Vector3, "x, y, z", [x,y,z] ou {X,Y,Z}.
local function toVector(v)
    if typeof(v) == "Vector3" then return v end
    local x, y, z
    if type(v) == "string" then
        x, y, z = string.match(v, "^%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*$")
    elseif type(v) == "table" then
        x, y, z = v[1] or v.X or v.x, v[2] or v.Y or v.y, v[3] or v.Z or v.z
    end
    x, y, z = tonumber(x), tonumber(y), tonumber(z)
    return x and y and z and Vector3.new(x, y, z) or nil
end

-- Posicao que o proprio jogo da para a etapa rastreada. So vale se o texto for o dela ou se a bussola concordar.
-- MEDIDO no relatorio da v58: o texto da etapa era "Defeat Shriek Bats" e QuestAlvoNome, so "Shriek Bat".
function Quest.points(obj, name) return type(name) == "string" and (Logic.key(name) == obj.key or obj.kind == "kill" and Logic.hasWords(obj.text, name)) end
function Quest.target(obj)
    local pos = toVector(LocalPlayer:GetAttribute(NAMES.QuestPos))
    if not pos or not obj then return nil end
    local name = LocalPlayer:GetAttribute(NAMES.QuestText)
    if Quest.points(obj, name) then return pos end
    local _, _, root = World.character()
    local d = root and Quest.compass()
    if d and math.min(math.abs((pos - root.Position).Magnitude - d), math.abs(flatDist(pos, root.Position) - d)) <= math.max(6, d * 0.02) then return pos end
    return nil
end

-- Guia que o jogo da para a etapa rastreada: "Mob", "Water Wizard".
function Quest.guide(obj)
    local g, name = LocalPlayer:GetAttribute(NAMES.Guide), LocalPlayer:GetAttribute(NAMES.QuestText)
    if type(g) ~= "string" or not Quest.points(obj, name) then return nil end
    return string.match(g, "^(%a+):(.+)$")
end

-- Missoes ativas segundo o proprio jogo (lista vazia: nenhuma); nil se o atributo nao existir ou nao der para ler.
function Quest.active()
    local raw = LocalPlayer:GetAttribute(NAMES.Active)
    if type(raw) ~= "string" then return nil end
    local ok, list = pcall(HttpService.JSONDecode, HttpService, raw)
    return ok and type(list) == "table" and list or nil
end
-- Missao desse mob ou desse NPC em ActiveQuests. O Id pode ser mais curto que o nome: "Hollow King" (MEDIDO).
function Quest.inActive(mob, npc)
    for _, a in ipairs(Quest.active() or {}) do
        local id = type(a) == "table" and a.Id
        if type(id) == "string" and id ~= "" and (Logic.hasWords(mob, id) or Logic.hasWords(id, mob) or npc ~= nil and a.Npc == npc) then
            return { mob = mob, cur = tonumber(a.Progress) or 0, max = tonumber(a.Goal) or 1, npc = type(a.Npc) == "string" and a.Npc ~= "" and a.Npc or nil }
        end
    end
    return nil
end
function Quest.none()
    local list = Quest.active()
    return list ~= nil and next(list) == nil
end

-- Cena da historia na tela agora (o botao CUT apareceu ha pouco): o painel da missao some, mas nao falta missao.
function Quest.inScene() return Quest.sceneAt ~= nil and os.clock() - Quest.sceneAt < 5 end

-- Hora de tirar a mao da vassoura: minijogo, cena da historia ou texto sendo digitado (o W e o Q iriam para o chat). Uma caixa esquecida
-- aberta e fechada depois de 30 s sem ninguem no teclado, para nao parar o farm da noite.
function Broom.blocked()
    local box = UserInputService:GetFocusedTextBox()
    if box and os.clock() - Input.pressedAt > 30 then box:ReleaseFocus() end
    return box ~= nil or Move.paused == true or Quest.inScene()
end

-- Escolta disponivel: nome de quem se protege, raio e posicao.
function Quest.escort()
    local raw = LocalPlayer:GetAttribute(NAMES.Escort)
    if type(raw) ~= "string" or #raw < 3 then return nil end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok or type(data) ~= "table" then return nil end
    return { name = type(data.Name) == "string" and data.Name or nil, radius = tonumber(data.Radius), pos = toVector(data.Pos) }
end

function Quest.objectives()
    local out, names = {}, nil
    for _, t in ipairs(Screen.scan().texts) do
        local cur, max = Logic.parseCount(t.Text)
        if cur then
            names = names or Quest.knownNames()
            local text, mob = t.Text, Logic.findName(t.Text, names)
            local parent = not string.find(Logic.fold(t.Text), "%a") and t.Parent or nil
            for _ = 1, 2 do
                if mob or not parent or parent:IsA("LayerCollector") then break end
                text = labelsUnder(parent) or ""
                mob = Logic.findName(text, names)
                parent = parent.Parent
            end
            mob = Logic.fullName(text, mob, LocalPlayer:GetAttribute(NAMES.QuestText))
            if mob and Logic.isKillText(text) then table.insert(out, { mob = mob, cur = cur, max = max }) end
        end
    end
    local t = State.tracked
    local alias = t and t.kind == "kill" and t.cur and Store.place().alias[t.key]
    if alias then table.insert(out, 1, { mob = alias, cur = t.cur, max = t.max }) end
    return out
end

-- Missao rastreada: o texto que comeca por verbo de missao, de preferencia no painel que mostra a recompensa em XP.
function Quest.readTracked()
    local t = Quest.readStep()
    if t then Quest.panelAt = os.clock()
    elseif os.clock() - Quest.panelAt > 20 and not Quest.talking and not Act.busy and not Quest.inScene() then t = Quest.readActive() end
    local level = t and Logic.needLevel(t.text)
    if level and level > (Quest.level() or math.huge) then t.kind, t.level = "level", level end
    if t and t.kind == "kill" and Logic.breaks(t.text) then -- "Destrua": so e mob se o jogo disser ou se houver um com esse nome
        local guide = Quest.guide(t)
        if guide and guide ~= "Mob" or not guide and not Quest.mobOf(t) then t.kind = "other" end
    end
    return t
end
-- O painel da missao sumiu da tela (rastreio desligado, por exemplo): vale o texto da etapa que o jogo guarda no jogador.
Quest.panelAt = os.clock()
function Quest.readActive()
    local a = (Quest.active() or {})[1]
    local step = type(a) == "table" and type(a.Step) == "string" and Logic.trim(a.Step) or ""
    if #step < 3 then return nil end
    local kind, subject = Logic.objective(step)
    local cur, max = Logic.parseCount(step)
    return { kind = kind or "other", subject = subject or Logic.fold(step), text = step, key = Logic.key(step), cur = cur, max = max }
end
function Quest.readStep()
    local best, bestScore
    for _, t in ipairs(Screen.scan().texts) do -- lugar medido: QuestDisplay.Conteudo.Tasks.Ongoing.Label
        if t.Name == "Label" and t.Parent and t.Parent.Name == "Ongoing" and not string.find(t.Text, "<s>", 1, true) then
            local text = Logic.trim((string.gsub(t.Text, "<[^>]->", "")))
            local kind, subject = Logic.objective(text)
            local cur, max = Logic.parseCount(text)
            if not cur then cur, max = countUnder(t.Parent) end
            local left = not cur or cur < max
            if #text > 2 and (not best or left and not bestScore) then
                best, bestScore = { kind = kind or "other", subject = subject or Logic.fold(text), text = text, key = Logic.key(text), cur = cur, max = max, label = t }, left
            end
        end
    end
    if best then return best end
    for _, t in ipairs(Screen.scan().texts) do
        local kind, subject = Logic.objective(t.Text)
        if kind and t:IsA("TextLabel") and not string.find(t.Text, "<s>", 1, true) then
            local cur, max = Logic.parseCount(t.Text)
            local score, box = kind == "other" and 0 or 1, t.Parent
            if cur and cur >= max then score -= 1.5 end -- etapa pronta: a proxima linha vale mais
            for _ = 1, 4 do
                if not box or box:IsA("LayerCollector") then break end
                local around = labelsUnder(box)
                if not around then break end
                if not cur then cur, max = countUnder(box) end
                if string.find(" " .. Logic.fold(around) .. " ", "%Wxp%W") then score += 2; break end
                box = box.Parent
            end
            if score > (bestScore or 0) then
                best, bestScore = { kind = kind, subject = subject, text = Logic.trim((string.gsub(t.Text, "<[^>]->", ""))), key = Logic.key(t.Text), cur = cur, max = max, label = t }, score
            end
        end
    end
    return best or Quest.readPanel()
end

-- Objetivo com verbo desconhecido: no painel que mostra "XP 8,209,260", o texto mais baixo com duas palavras ou mais que
-- nao seja o titulo nem a recompensa.
function Quest.readPanel()
    for _, t in ipairs(Screen.scan().texts) do
        if string.find(Logic.fold(t.Text), "^xp [%d%.,]+$") then
            local box = t.Parent
            for _ = 1, 3 do
                if not box or box:IsA("LayerCollector") or not labelsUnder(box) then break end
                local pick
                for _, d in ipairs(box:GetDescendants()) do
                    local f = d:IsA("TextLabel") and Screen.isVisible(d) and Logic.fold(d.Text) or ""
                    if #f >= 8 and string.find(f, "%a+ %a") and not string.find(f, "^capitulo") and not string.find(f, "^chapter")
                        and not string.find(f, "^rastrear") and not string.find(f, "^track") and not string.find(f, "^xp ")
                        and (not pick or d.AbsolutePosition.Y > pick.AbsolutePosition.Y) then
                        pick = d
                    end
                end
                if pick then
                    local cur, max = Logic.parseCount(pick.Text)
                    return { kind = "other", subject = Logic.fold(pick.Text), text = Logic.trim((string.gsub(pick.Text, "<[^>]->", ""))),
                        key = Logic.key(pick.Text), cur = cur, max = max, label = pick }
                end
                box = box.Parent
            end
        end
    end
    return nil
end

function Quest.entryOf(mob)
    for _, e in ipairs(ROUTE) do if Logic.matchesAny(mob, e.mobs) then return e end end
    return nil
end

function Quest.start(entry, mob, cur, max, source)
    State.quest = { entry = entry, mob = mob, cur = cur, max = max, source = source, since = os.clock() }
    State.spiral = {}
    local p = Store.place()
    if (p.lastMob ~= mob or max and p.lastMax ~= max) and not Boss.isQuest(State.quest) then p.lastMob, p.lastMax = mob, max; markDirty() end -- a "missao anterior" quando vier uma de boss
end

function Quest.finish()
    local q = State.quest
    if not q or q.done then return end
    q.done, q.doneAt, q.cur = true, os.clock(), q.max or q.cur
    State.missions += 1
end

function Quest.targets()
    if State.world and CONFIG.Farm.Mode == "World" then return State.world end -- cacando um world boss
    if State.mode() == "Mobs" then return Quest.selectedMobs() end
    if State.mode() == "Boss" then return Boss.targets() end
    local q = State.quest
    if not q then return {} end
    local list = q.entry and q.entry.mobs or { q.mob }
    local forms = Boss.forms(q.mob)
    if #forms == 0 then return list end
    list = table.clone(list) -- a missao do Hollow King comeca no Elf Leader; o nome da missao fica em primeiro
    for _, form in ipairs(forms) do table.insert(list, form) end
    return list
end

function Quest.refresh()
    if Quest.followMain() then return end
    local list, q = Quest.objectives(), State.quest
    Quest.most = math.max(Quest.most or 0, #(Quest.active() or {})) -- para o relatorio: em todos ate a v22 havia uma so
    local pick
    for _, o in ipairs(list) do
        local stale = o.cur >= o.max and os.clock() - State.repeatAt < 3 -- contador antigo logo depois de repetir
        if not stale then
            local same = q and Logic.matchesAny(o.mob, q.entry and q.entry.mobs or { q.mob })
            if same then pick = o; break end
            if not pick and o.cur < o.max then pick = o end
        end
    end
    if pick then
        local same = q and Logic.matchesAny(pick.mob, q.entry and q.entry.mobs or { q.mob })
        if not same or (q.done and pick.cur < pick.max) then
            Quest.start(Quest.entryOf(pick.mob), pick.mob, pick.cur, pick.max, "tela")
            q = State.quest
        end
        q.source, q.cur, q.max, q.seenAt = "tela", pick.cur, pick.max, os.clock()
        Quest.readable = true
        if pick.cur >= pick.max then Quest.finish() end
    elseif q and q.source == "tela" and not q.done and os.clock() - q.seenAt > 1.5 then
        -- sumiu da tela: no ultimo abate conta como completa; antes disso foi abandonada
        if q.max and q.cur >= q.max - 1 then Quest.finish() else State.quest = nil end
    end
end

function Quest.known(entry) return Store.position("givers", entry.model) ~= nil or World.giver(entry.model) ~= nil end

-- Melhor missao que da para pegar agora (NPC ja visto) e a melhor do nivel (mesmo sem o NPC visto).
function Quest.best(level)
    if not level then return nil, nil end
    local o = { bosses = CONFIG.Quest.Bosses, blocked = State.blocked, now = os.clock() }
    local best = Logic.pickQuest(ROUTE, level, o)
    if not best or Quest.known(best) then return best, best end
    o.known = Quest.known
    return Logic.pickQuest(ROUTE, level, o), best
end

-- Nivel da missao desse mob: da placa do NPC, do boss visto vivo ("Vaelith, the Hollow King" para "Hollow King") ou do mob vivo por perto.
function Quest.levelOf(mob, npc)
    local e = Quest.entryOf(mob)
    for _, x in ipairs(ROUTE) do if not e and x.model == npc then e = x end end
    if e then return e.level, e end
    for name, level in pairs(Store.place().bosses) do
        if tonumber(level) and type(name) == "string" and (Logic.hasWords(name, mob) or Logic.hasWords(mob, name)) then return tonumber(level), nil end
    end
    local _, _, root = World.character()
    local m = root and World.mobs({ mob }, root.Position, math.huge)[1]
    return m and tonumber(m.model:GetAttribute("MobLevel")), nil
end

-- Missao de NPC (as da historia ficam de fora: "Quest Giver" no nome do NPC, MEDIDO) que ja ficou abaixo do nivel dele: devolve a de maior nivel que
-- serve e que o hub sabe onde pegar. So no modo Missao atual; o Por nivel ja escolhe assim.
function Quest.nextUp()
    local s, level = Quest.sub, Quest.level()
    if State.mode() ~= "Current" or not CONFIG.Quest.AutoRepeat or not CONFIG.Quest.NextUp or not s or not level then return nil end
    local at, e = Quest.levelOf(s.mob, s.npc)
    local best, wanted = Quest.best(level)
    if at and best and best.level > at and best.model ~= s.npc then return best end
    if at and wanted and wanted.level > at and wanted.model ~= s.npc then
        Quest.nextNote = ("Depois de %s vem %s (nível %d), mas não sei onde fica o NPC %s"):format(s.mob, wanted.id, wanted.level, wanted.giver)
    elseif e and e.top and level <= e.top then
        Quest.nextNote = nil
        return nil
    else
        Quest.nextNote = ("Não conheço missão acima da de %s (nível %s) para o nível %d"):format(s.mob, tostring(at or "?"), level)
    end
    if Quest.toldFor ~= s.mob then
        Quest.toldFor = s.mob
        notify(("O jogo ainda não marcou outra missão. Fico na de %s."):format(s.mob))
    end
    Quest.scanTables()
    return nil
end

-- Uma vez por sessao, procura nas tabelas que o jogo ja carregou linhas com um NPC "<mob> Quest Giver" e um nivel. O formato NAO foi medido: linha sem
-- os dois campos so vai para o relatorio.
function Quest.scanTables()
    if Quest.rows or type(getloadedmodules) ~= "function" then return end
    Quest.rows = {}
    task.spawn(function()
        local seen, n, suffix = {}, 0, NAMES.GiverSuffix
        local LOW = { level = true, minlevel = true, requiredlevel = true, levelrequired = true, reqlevel = true, lvl = true, min = true }
        local function named(x) return type(x) == "string" and #x > #suffix and string.sub(x, -#suffix) == suffix and x or nil end
        local function walk(t, key, depth)
            if seen[t] or depth > 6 or n > 150000 then return end
            seen[t] = true
            local npc, level, top, inner = named(key), nil, nil, {}
            for k, v in pairs(t) do
                n += 1
                npc = npc or named(v)
                local f = type(k) == "string" and type(v) == "number" and string.lower(k)
                if f and LOW[f] then level = v elseif f == "maxlevel" or f == "max" then top = v end
                if type(v) == "table" then table.insert(inner, { k, v }) end
            end
            if npc and #Quest.rows < 80 then table.insert(Quest.rows, { npc = npc, level = level, top = top }) end
            if n % 50 == 0 then task.wait() end
            for _, x in ipairs(inner) do walk(x[2], x[1], depth + 1) end
        end
        local ok, list = pcall(getloadedmodules)
        for _, m in ipairs(ok and type(list) == "table" and list or {}) do
            local name = string.lower(m.Name)
            if string.find(name, "quest", 1, true) or string.find(name, "mission", 1, true) or string.find(name, "npc", 1, true) or string.find(name, "giver", 1, true) then
                local loaded, value = pcall(require, m)
                if loaded and type(value) == "table" then pcall(walk, value, m.Name, 1) end
            end
        end
        for _, x in ipairs(Quest.rows) do
            local have = x.level == nil
            for _, e in ipairs(ROUTE) do have = have or e.model == x.npc end
            if not have then
                local mob = string.sub(x.npc, 1, -#suffix - 1)
                table.insert(ROUTE, { model = x.npc, giver = x.npc, mobs = { mob }, id = mob, level = x.level, top = x.top })
            end
        end
    end)
end

-- O que o jogo marca agora na bussola: o nome (QuestAlvoNome) e o ponto (QuestAlvo) da etapa rastreada. Devolve so o que NAO e da missao atual, da do boss
-- nem da ultima, parado ha 1,5 s; active: ja esta em ActiveQuests, entao nao falta pegar.
Quest.markBad, Quest.markLog, Quest.soon = {}, {}, -99
function Quest.markKey(text) return Logic.key((string.gsub(text, "%(?%d+%s*/%s*%d+%)?", ""))) end
function Quest.readMark()
    local name, pos = LocalPlayer:GetAttribute(NAMES.QuestText), toVector(LocalPlayer:GetAttribute(NAMES.QuestPos))
    local key = type(name) == "string" and Quest.markKey(name) or ""
    if key == "" or not pos then Quest.mark = nil; return nil end
    local m = Quest.mark
    if not m or m.key ~= key then
        m = { key = key, at = os.clock() }
        Quest.mark = m
        local q = State.quest
        table.insert(Quest.markLog, ("%s em %d, %d, %d | CurrentQuest %s | %s"):format(name, pos.X, pos.Y, pos.Z, tostring(LocalPlayer:GetAttribute("CurrentQuest")),
            q and q.done and ("%d s depois de completar %s"):format(os.clock() - q.doneAt, q.mob) or Boss.activeText()))
        if #Quest.markLog > 8 then table.remove(Quest.markLog, 1) end
    end
    m.name, m.pos, m.active = name, pos, nil
    return m
end
function Quest.marker()
    local m = Quest.readMark()
    if not m or State.mode() ~= "Current" or not CONFIG.Quest.NextUp or os.clock() - m.at < 1.5
        or (Quest.markBad[m.key] or 0) > os.clock() and not (Quest.menuBad == m.key and Screen.menu() == nil) then return nil end -- fechou o menu: tenta ja
    if (Logic.needLevel(m.name) or 0) > (Quest.level() or math.huge) or Park.on(Logic.key(m.name)) then return nil end -- "Reach level 2200": continua farmando
    local p, s, q = Store.place(), Quest.sub, State.quest
    local w, main = p.swap, p.main
    local function mine(mob, npc)
        if type(mob) ~= "string" then return false end
        for _, name in ipairs(Boss.forms(mob)) do if Logic.sameQuest(name, m.name) then return true end end
        if Logic.sameQuest(mob, m.name) or npc and Logic.sameQuest(npc, m.name) then return true end
        for _, at in ipairs({ Store.position("mobs", mob) or false, npc and Store.position("givers", npc) or false, Boss.place(mob) or false }) do
            if at and (at - m.pos).Magnitude < 40 then return true end
        end
        return false
    end
    if w and (mine(w.boss, w.npc) or mine(w.last, w.lastNpc)) or s and mine(s.mob, s.npc) or q and mine(q.mob) or main and (mine(main.id, main.npc) or mine(main.track)) then return nil end
    for _, a in ipairs(Quest.active() or {}) do
        if type(a) == "table" and (Logic.sameQuest(a.Id, m.name) or Logic.sameQuest(a.Npc, m.name) or type(a.Step) == "string" and Quest.markKey(a.Step) == m.key) then m.active = true end
    end
    local t = State.tracked
    if t and t.kind ~= "talk" and Quest.markKey(t.text) == m.key then m.active = true end
    return m
end

-- Vai ate o ponto marcado e pega a missao com quem estiver la.
function Quest.goMarked(m)
    local p, before, name, died, talk = Store.place(), {}, m.name, State.died, nil
    for _, id in ipairs(Boss.activeIds()) do before[id] = true end
    local function alive()
        local now = Quest.readMark()
        return State.running and State.farming and not Gift.cut() and State.mode() == "Current" and now ~= nil and now.key == m.key
    end
    local function new()
        for _, a in ipairs(Quest.active() or {}) do if type(a) == "table" and type(a.Id) == "string" and not before[a.Id] then return a end end
        return nil
    end
    local function near()
        local best, bestD
        for prompt in pairs(World.prompts) do
            local at = prompt.Enabled and World.promptPos(prompt)
            local d = at and (at - m.pos).Magnitude
            if d and d <= 45 and not World.isTrade(prompt) and not World.isLoot(prompt) then
                local model = prompt:FindFirstAncestorOfClass("Model")
                if not (model and string.sub(model.Name, -#NAMES.GiverSuffix) == NAMES.GiverSuffix) then d += 45 end -- NPC de missao primeiro
                if not best or d < bestD then best, bestD = prompt, d end
            end
        end
        return best
    end
    State.status, State.hint = "Indo até a próxima missão", ("O jogo marcou %s."):format(name)
    local got = Move.to(m.pos, 10, function() return alive() and near() == nil end)
    local prompt, why = nil, "não consegui chegar no ponto marcado"
    for _ = 1, got and 8 or 1 do
        prompt = near()
        if prompt or not alive() then break end
        task.wait(0.75)
    end
    if not prompt and alive() then -- o ponto pode ser o dos mobs: procura o NPC pelo nome
        local g = World.giver(Boss.npcOf(name), true)
        if got then why = "não apareceu ninguém para conversar no ponto marcado" end
        if g and Move.to(g.pos, 7, alive) then
            g = World.giver(Boss.npcOf(name), true)
            prompt = g and g.prompt
        end
    end
    if prompt and alive() and Move.to(World.promptPos(prompt), 7, alive) then
        task.wait(0.4)
        World.readRoute()
        State.status = "Falando com " .. prompt.ObjectText
        talk = Quest.dialog(prompt, function() return State.running and State.farming and not Gift.cut() and State.mode() == "Current" end, function() return new() ~= nil or not alive() end)
        if not new() then task.wait(1) end
        why = "conversei, e a missão não entrou"
    end
    local a, now = new(), Quest.readMark()
    if a then
        local model = prompt and prompt:FindFirstAncestorOfClass("Model")
        local kill = tonumber(a.Goal) and (type(a.Step) ~= "string" or a.Step == "") -- as de etapas seguem pela rastreada
        p.main = kill and { id = a.Id, npc = type(a.Npc) == "string" and a.Npc ~= "" and a.Npc or model and model.Name or "", track = LocalPlayer:GetAttribute("CurrentQuest") } or nil
        p.swap = nil
        markDirty()
        Quest.ups, Quest.misses[m.key] = (Quest.ups or 0) + 1, nil
        Quest.nextNote = ("O jogo marcou %s e o hub pegou %s"):format(name, a.Id)
        Quest.followMain() -- ja troca a missao em andamento, antes da proxima volta do farm
        notify("Próxima missão: " .. a.Id .. ".")
    elseif State.farming and not Gift.cut() and now and now.key == m.key then
        local soft = State.died ~= died and "dead" or talk == "menu" and "menu" or nil
        local rest = Quest.again(m.key, soft, 600)
        Quest.markBad[m.key], Quest.menuBad = os.clock() + rest, soft == "menu" and m.key or nil
        Quest.soon = rest < 600 and os.clock() + rest or -99
        if soft then why = Quest.WHY[soft]:format(prompt and prompt.ObjectText or name) end
        State.hint = soft and why .. (rest < 600 and ". Já vou tentar de novo." or ". Tento de novo em 10 minutos.") or ("O jogo marcou %s, mas %s. Tento de novo em 10 minutos."):format(name, why)
        table.insert(Quest.markLog, ("nao pegou %s: %s"):format(name, why))
        local t = State.tracked
        if soft and rest >= 600 and t and t.kind == "talk" then Park.park(t, why, 2) end -- senao a etapa "Talk to" levava ele de novo ao mesmo lugar
        if rest >= 600 then Quest.retake() end
    end
end

-- Nao deu para pegar a proxima: volta para a de antes, pelo aviso de repetir (Quest.tryRepeat) ou pelo NPC dela.
function Quest.retake()
    task.wait(3)
    local s, q = Quest.sub, State.quest
    if not s or Store.place().swap or q and not q.done or Quest.inActive(s.mob, s.npc) then return end
    Quest.accept({ model = s.npc, giver = s.npc, mobs = { s.mob }, id = s.mob }, function() return State.running and State.farming and not Gift.cut() and State.mode() == "Current" end)
end

-- A missao nova que o hub pegou vale mesmo sem ser a rastreada (MEDIDO na v29: pegar uma nao muda a rastreada). Le o andamento em ActiveQuests.
function Quest.followMain()
    local p, m = Store.place(), Store.place().main
    if type(m) ~= "table" or type(m.id) ~= "string" then return false end
    local track, a, q = LocalPlayer:GetAttribute("CurrentQuest"), Quest.inActive(m.id, m.npc), State.quest
    local other = type(track) == "string" and track ~= "" and track ~= m.track and not Logic.hasWords(m.id, track) and not Logic.hasWords(track, m.id)
        and string.sub(m.npc, 1, #track) ~= track
    if State.mode() == "Current" and not other then
        if a then
            if not (q and q.main) or q.done and a.cur < a.max then
                Quest.start(Quest.entryOf(m.id), m.id, a.cur, a.max, "tela")
                q = State.quest
                q.main = true
            end
            q.source, q.cur, q.max, q.seenAt, Quest.readable = "tela", a.cur, a.max, os.clock(), true
            if a.cur >= a.max then Quest.finish() end
            return true
        end
        if p.swap then return true end -- a da espera do boss pode ter tirado a dele da lista; o hub pega de novo quando ele nascer
        if q and q.main and not q.done and Quest.active() then Quest.finish() end -- saiu da lista: completou
        if q and q.mob == m.id and (not q.done or os.clock() - q.doneAt < 20) then return true end -- esperando o Repetir valer
    end
    p.main = nil
    markDirty()
    return false
end

function Quest.goNext(e)
    local from, p = Quest.sub.mob, Store.place()
    State.hint = ("Nível %d: a de %s já passou. Vou pegar a de %s (nível %d)."):format(Quest.level() or 0, from, e.id, e.level)
    local ok, err, soft = Quest.accept(e, function() return State.running and State.farming and not Gift.cut() and State.mode() == "Current" end)
    if not ok then task.wait(1) end
    if ok or Quest.inActive(e.id, e.model) then
        p.main, p.swap = { id = e.id, npc = e.model, track = LocalPlayer:GetAttribute("CurrentQuest") }, nil
        markDirty()
        Quest.ups = (Quest.ups or 0) + 1
        Quest.nextNote = ("Subiu de %s para %s (nível %d)"):format(from, e.id, e.level)
        notify("Próxima missão: " .. e.id .. ".")
        return
    end
    if State.farming and not Gift.cut() then
        local rest = Quest.again(e.id, soft, 600)
        State.blocked[e.id] = os.clock() + rest
        State.hint = (err or "Não consegui pegar a de " .. e.id) .. (rest < 600 and ". Já vou tentar de novo." or ". Tento de novo em 10 minutos.")
        Quest.nextNote = ("Tentou pegar %s (nível %d) e não conseguiu: %s"):format(e.id, e.level, err or "?")
        if rest >= 600 then Quest.retake() end
    end
end

-- Sem acento e em minusculas, como Logic.fold devolve.
local REPEAT_WORDS = { "repeat quest", "repeat", "repetir missao", "repetir" }
Quest.REPEAT = REPEAT_WORDS
local ACCEPT_WORDS = { "accept quest", "accept", "accept job", "take quest", "start quest", "yes", "intervene",
    "aceitar missao", "aceitar", "iniciar missao", "sim", "intervir" }
local NEXT_WORDS = { "next", "continue", "cut", "skip", "pular", "cortar", "proximo", "proxima", "continuar", "avancar", "seguinte" }

-- O aviso de missao completa fica poucos segundos na tela.
function Quest.tryRepeat()
    if not State.farming or not CONFIG.Quest.AutoRepeat or State.mode() == "Mobs" or State.mode() == "Boss" then return end
    if Store.place().swap or os.clock() - Boss.swapEnd < 8 then return end -- o aviso e o da missao feita na espera do boss
    local q, since, last = State.quest, os.clock() - State.repeatAt, Quest.repeatBtn
    if not q or since < (last and 1.2 or 3) then return end
    local btn = Quest.pickWord(Screen.choices(), REPEAT_WORDS)
    if last then
        if btn and btn.gui == last.gui and since < 8 then -- o aviso continua la: tenta de outro jeito
            State.repeatAt, Quest.repeatBtn = os.clock(), btn
            Input.choose(btn)
            return
        end
        if not btn and since < 2.5 then Input.worked(last) end
        Quest.repeatBtn = nil
    end
    if not btn or since < 3 then return end
    local a = not q.done and Quest.inActive(q.mob)
    if a and a.cur < a.max then return end -- o aviso e o da missao de antes, nao o desta
    Quest.finish()
    if State.mode() == "Current" and (os.clock() - q.doneAt < 2 or Quest.mark and os.clock() - Quest.mark.at < 1.6 or Quest.marker()) then return end -- o jogo marca a proxima ao completar: Farm.step vai nela
    if Quest.sub and Quest.sub.mob == q.mob and Quest.nextUp() then return end -- subiu de nivel: Farm.step vai pegar a proxima
    if State.mode() == "Auto" then
        local entry = Quest.best((Quest.level()))
        if entry and q.entry and entry.id ~= q.entry.id then return end -- subiu de nivel: troca de missao
    end
    State.repeatAt, Quest.repeatBtn = os.clock(), btn
    Input.choose(btn)
    Quest.start(q.entry, q.mob, 0, q.max, "contado")
end

function Quest.hasOnScreen(entry)
    for _, o in ipairs(Quest.objectives()) do
        if o.cur < o.max and Logic.matchesAny(o.mob, entry.mobs) then return o end
    end
    return nil
end

-- Primeira opcao cujo texto e uma das palavras, na ordem de prioridade.
function Quest.pickWord(choices, words, skip)
    for _, w in ipairs(words) do
        for _, c in ipairs(choices) do
            if c.word == w and not (skip and skip[c.gui]) and Logic.isSafeButton(c.text) and #Input.ways(c) > 0 then return c end
        end
    end
    return nil
end

-- Ultima pagina da conversa: no print da v7 a etapa "Fale com o Guia da Montanha" so avanca depois do "1 FECHAR".
local FINISH_WORDS = { "fechar", "close", "finish", "end", "done", "ok", "okay", "concluir", "terminar", "encerrar", "sair", "leave", "exit",
    "adeus", "goodbye", "bye", "tchau", "ate logo" }
local CLOSE_WORDS = { cancelar = true, cancel = true, recusar = true, decline = true }
for _, w in ipairs(FINISH_WORDS) do CLOSE_WORDS[w] = true end

-- Texto da pagina da conversa: o maior rotulo na mesma caixa do botao. O botao costuma ser o mesmo objeto em todas as paginas.
function Quest.page(c)
    local box = c.gui.Parent
    for _ = 1, 4 do
        if not box or box:IsA("LayerCollector") then break end
        local best = ""
        for _, d in ipairs(box:GetDescendants()) do
            if d:IsA("TextLabel") and #d.Text >= 15 and #d.Text > #best and Screen.isVisible(d) then best = d.Text end
        end
        if best ~= "" then return best end
        box = box.Parent
    end
    return ""
end

-- Virou a pagina? Texto que so cresceu e o efeito de digitacao, nao outra pagina.
function Quest.turned(old, new)
    return old ~= "" and new ~= "" and string.sub(new, 1, #old) ~= old and string.sub(old, 1, #new) ~= new
end

-- O que apertar agora: aceitar, avancar, a primeira opcao que nao feche a conversa e, quando so sobrar ele, o botao de fechar.
-- before: botoes que ja estavam na tela antes dela; desses so vale opcao numerada ou
-- a conversa que ja estava aberta (open): um botao de fechar que ja estava la e de outra janela, e o que esta na caixa dele tambem. Botao solto que nao e de conversa nunca e apertado. asked: opcoes ja escolhidas
-- em cada pagina, para nao repetir a mesma pergunta em vez de fechar.
function Quest.pickChoice(choices, before, idle, open, asked)
    local others = {}
    for _, x in ipairs(choices) do if before[x.gui] and not open and not x.digit then others[x.gui] = true end end
    local c = Quest.pickWord(choices, ACCEPT_WORDS, before) or idle > 1 and Quest.pickWord(choices, ACCEPT_WORDS, others)
    if c then return c, true end
    c = Quest.pickWord(choices, NEXT_WORDS, before) or idle > 3 and Quest.pickWord(choices, NEXT_WORDS, others)
    if c or idle < 1.5 then return c or nil, false end
    local boxes = {}
    for _, x in ipairs(choices) do
        if CLOSE_WORDS[x.word] and (open or not before[x.gui]) or x.digit and not before[x.gui] then boxes[x.gui.Parent] = true end
    end
    local list, texts = {}, {}
    for _, x in ipairs(choices) do
        local mine = boxes[x.gui.Parent] or not before[x.gui] and (x.digit or Quest.isCut(x))
        if x.button and mine and not CLOSE_WORDS[x.word] and not (x.scene and not Quest.isCut(x)) and not (asked and asked[x.word .. "|" .. Quest.page(x)]) and #Input.ways(x) > 0 then
            table.insert(list, x)
            table.insert(texts, x.text)
        end
    end
    local i = Logic.pickAnyChoice(texts)
    if i then return list[i], false end
    for _, w in ipairs(FINISH_WORDS) do
        for _, x in ipairs(choices) do
            if x.word == w and (x.digit or boxes[x.gui.Parent] and not before[x.gui]) and #Input.ways(x) > 0 then return x, false end
        end
    end
    return nil, false
end

-- "CUT (SPACE)" sempre e cena. Outro botao de espaco ("LIFT (SPACE)") so vale numa etapa que nao e de matar ou logo depois
-- de o hub interagir com algo da missao; comandos de movimento, nunca.
local MOVE_WORDS = { jump = true, fly = true, dash = true, run = true, glide = true, climb = true, dismount = true, pular = true, voar = true, correr = true }
function Quest.isCut(c) return c.scene and (c.word == "cut" or c.word == "skip" or c.word == "cortar") end
function Quest.isSceneButton(c)
    if not c.scene or not Logic.isSafeButton(c.text) or #Input.ways(c) == 0 then return false end
    if Quest.isCut(c) then return true end
    if MOVE_WORDS[c.word] then return false end
    local t = Quest.lastStep()
    return t ~= nil and t.kind ~= "kill" or os.clock() - (Quest.talkedAt or -99) < 20
end

-- Etapa rastreada, ou a ultima vista: cenas e minijogos podem esconder o painel da missao.
function Quest.lastStep()
    return State.tracked or State.step and os.clock() - State.stepAt < 90 and State.step or nil
end

-- Pagina que sobrou da conversa que o hub acabou de ter ("1 FECHAR" depois de a etapa ja ter mudado).
function Quest.isLeftover(c)
    return c.digit ~= nil and os.clock() - (Quest.talkedAt or -99) < 30 and (Quest.pickWord({ c }, NEXT_WORDS) or Quest.pickWord({ c }, FINISH_WORDS)) ~= nil
end

function Quest.skipScene()
    if not State.farming or Quest.talking or State.dungeon then return end -- la dentro a conversa pode ser a do espirito
    for _, c in ipairs(Screen.choices()) do
        if Quest.isCut(c) and Quest.isSceneButton(c) or Quest.isLeftover(c) then
            local old = Quest.scene
            Quest.sceneAt = os.clock()
            if old and old.gui == c.gui and os.clock() - old.at < 1 then return end
            c.at, Quest.scene = os.clock(), c
            Input.choose(c)
            return
        end
    end
    if Quest.scene then Input.worked(Quest.scene); Quest.scene = nil end
end

-- Conversa com um NPC ate done() dar verdadeiro. Depois de cada toque confere se o botao saiu da tela; se ficou, tenta de
-- outra forma. Devolve "done", "accepted" ou "timeout". quiet: o prompt e de um objeto da missao, e esse e o tempo em
-- segundos sem abrir nada para desistir dele.
-- Com NPC tambem devolve "dead" (morreu na conversa) e "menu" (ela nao abriu, com o menu de configuracoes do jogo na tela): nenhum dos dois e recusa.
-- Quem estiver batendo perto do NPC morre antes; apanhou no meio, larga a conversa, luta e volta. Na quarta vez vai ate o fim.
Quest.talks = {}
function Quest.dialog(prompt, alive, done, quiet)
    local ok, result, status = true, nil, State.status
    for round = 1, 4 do
        if not quiet then
            Quest.clear(prompt, alive)
            State.status = status
        end
        Quest.talking = true
        Act.touch()
        ok, result = pcall(Quest.converse, prompt, alive, done, quiet, round < 4)
        Act.touch()
        Quest.talking, Quest.talkedAt = false, os.clock()
        if not ok then error(result, 0) end
        if result ~= "hurt" then break end
    end
    return result
end

-- Quanto descansar antes de tentar de novo. Morrer ou ter o menu do jogo por cima nao e recusa: volta logo, ate tres vezes seguidas.
Quest.misses = {}
function Quest.again(key, why, rest)
    local n = why and (Quest.misses[key] or 0) + 1 or 3
    Quest.misses[key] = n < 3 and n or nil
    return n < 3 and (why == "menu" and 15 or 2) or rest
end

function Quest.converse(prompt, alive, done, quiet, leave)
    Screen.scan(true)
    local died, _, hum = State.died, World.character()
    local top, name, menu = hum and World.health(hum) or 1, prompt.ObjectText, Screen.menu()
    local life, menuNote = top, menu and "ja aberto (" .. Screen.path(menu) .. ")" or nil
    local before, open = {}, false
    for _, c in ipairs(Screen.choices()) do
        before[c.gui] = true
        open = open or c.digit ~= nil and (CLOSE_WORDS[c.word] or Quest.pickWord({ c }, NEXT_WORDS) or Quest.pickWord({ c }, ACCEPT_WORDS)) ~= nil -- MEDIDO: as opcoes da conversa tem numero
    end
    table.clear(Input.tries)
    local asked, closed = {}, false
    local started, idleAt = os.clock(), os.clock()
    local fired, opened, accepted, last, waits = false, false, false, nil, 0
    local starts, startAt, from, how = 0, os.clock(), nil, {}
    local function start() -- objeto da missao: insiste, cada vez de um jeito, ate o jogo mostrar que comecou
        local _, _, root = World.character()
        Act.gather = Logic.isGather(prompt.ActionText) and { key = (prompt.KeyboardKeyCode or Enum.KeyCode.E).Name, at = os.clock() } or nil
        starts, from = starts + 1, root and root.Position
        table.insert(how, Input.start(prompt, starts))
        startAt = os.clock()
    end
    local function began()
        local c = Act.sceneButton()
        if not prompt.Parent or not prompt.Enabled or c and not Act.hud[c.gui] or Quest.readTracked() == nil then return true end
        local _, _, root = World.character()
        return root ~= nil and from ~= nil and Move.goal == nil and flatDist(root.Position, from) > 4 -- o jogo levou o personagem
    end
    if not open then -- conversa ja aberta: apertar o NPC de novo poderia fecha-la
        fired = true
        if quiet then start() else Input.prompt(prompt) end
    end
    local function finish(result)
        Quest.opened = opened
        if quiet then
            table.insert(Track.starts, ("%s: %s -> %s"):format(prompt.ObjectText, #how > 0 and table.concat(how, ", ") or "ja estava aberto",
                result == "done" and "a etapa andou" or opened and "abriu, a etapa nao andou" or "nada aconteceu"))
            if #Track.starts > 8 then table.remove(Track.starts, 1) end
            return result
        end
        if result == "timeout" and not opened and Screen.menu() then result = "menu" end
        local new = {}
        for _, c in ipairs(result == "timeout" and Screen.choices() or {}) do
            if not before[c.gui] and #new < 5 then table.insert(new, ("'%s' em %s"):format(string.sub(c.text, 1, 30), Screen.path(c.gui))) end
        end
        table.insert(Quest.talks, ("%s: %s em %d s | vida %d%% para %d%% | %s | menu de configuracoes %s%s"):format(name, result, os.clock() - started, top * 100, life * 100,
            Quest.talkAt and opened and "botoes em " .. Quest.talkAt or "nenhuma opcao", menuNote or "fechado", #new > 0 and " | apareceu: " .. table.concat(new, ", ") or ""))
        if #Quest.talks > 6 then table.remove(Quest.talks, 1) end
        return result
    end
    while alive() and (os.clock() - started < 40 or opened and os.clock() - idleAt < 8) do
        task.wait(0.35)
        Screen.scan(true)
        if done() then
            if last then Input.worked(last) end
            return finish("done")
        end
        if not quiet then
            local _, now = World.character()
            life = now and World.health(now) or 0
            if State.died ~= died then return finish("dead") end
            menuNote = menuNote or Screen.menu() and ("abriu aos %d s (%s)"):format(os.clock() - started, Screen.path(Screen.menu())) or nil
            if leave and now and top - life > 0.06 and not accepted and not (last and last.accept) and Quest.clear(prompt, alive, true) then return finish("hurt") end
            top = math.max(top, life)
        end
        if Act.busy or quiet and not opened and began() then opened, idleAt = true, os.clock() end -- abriu um minijogo ou uma cena: espera terminar
        local choices, still, closer = Act.busy and {} or Screen.choices(), false, false
        for _, c in ipairs(choices) do
            still = still or last ~= nil and c.gui == last.gui and c.text == last.text and not Quest.turned(last.page, Quest.page(c))
            closer = closer or CLOSE_WORDS[c.word] == true
        end
        if last and not still then
            Input.worked(last)
            asked[last.word .. "|" .. last.page] = true
            accepted, closed = accepted or last.accept, table.find(FINISH_WORDS, last.word) ~= nil
            last, idleAt = nil, os.clock()
        end
        if not last or os.clock() - last.at > 1.2 then
            local idle = os.clock() - idleAt
            local c, accept = Quest.pickChoice(choices, before, last and 9 or idle, open, asked)
            if c and (Input.tries[c.gui] or 0) < 9 then
                local page = Quest.page(c)
                Input.choose(c)
                c.accept, c.at, opened = accept, os.clock(), opened or open or not before[c.gui]
                c.page = page
                if not quiet then Quest.talkAt = Screen.path(c.gui.Parent) end
                last, idleAt = c, os.clock()
                State.lastChoice = c.text
            elseif accepted and idle > 4 then
                return finish("accepted")
            elseif closed and idle > 4 then
                return finish("closed") -- a conversa acabou e a etapa nao mudou
            elseif not fired and idle > 2 then
                fired = true
                if quiet then start() else Input.prompt(prompt) end
            elseif quiet and not opened and starts < 6 and os.clock() - startAt > 1.6 then
                start()
            elseif quiet and opened and idle > 8 then
                return finish("timeout")
            elseif idle > 3 and not closer and waits < 3 and not quiet then
                waits += 1
                Input.key("E") -- conversa sem botao: avanca pela tecla de interagir
                idleAt = os.clock() - 1.5
            elseif not opened and os.clock() - started > (quiet or 12) then
                return finish("timeout") -- nenhuma opcao apareceu: nao abriu conversa
            end
        end
    end
    return finish(accepted and "accepted" or "timeout")
end

Quest.assumed = {}
Quest.WHY = { dead = "Morri antes de terminar a conversa com %s", menu = "A conversa com %s não abriu, com o menu de configurações do jogo na tela. Feche o menu" }
-- Devolve true, ou false, o motivo e, quando nao foi recusa do NPC, "dead" ou "menu".
function Quest.accept(entry, alive)
    local g, died = World.giver(entry.model), State.died
    if not g then return false end
    State.status = "Indo até " .. entry.giver
    if (World.character()) == nil or not Move.to(g.pos, 7, alive) then return false, "não consegui chegar em " .. entry.giver, State.died ~= died and "dead" or nil end
    task.wait(0.4)
    g = World.giver(entry.model, true)
    if not g or not g.prompt then return false, entry.giver .. " não apareceu com botão de interagir" end
    State.status = "Falando com " .. entry.giver
    local got
    local result = Quest.dialog(g.prompt, alive, function()
        got = Quest.hasOnScreen(entry) or Quest.inActive(entry.id, entry.model) -- a tela mostra so a rastreada
        return got ~= nil and got.cur < got.max
    end)
    if result == "done" then
        Quest.start(entry, got.mob, got.cur, got.max, "tela")
        State.quest.seenAt = os.clock()
        return true
    elseif result == "dead" or result == "menu" then
        return false, Quest.WHY[result]:format(entry.giver), result
    elseif result == "accepted" then
        -- o contador ja foi lido antes e agora nao apareceu: o NPC nao deu a missao
        if Quest.readable or not entry.count then return false, entry.giver .. " não deu a missão" end
        Quest.start(entry, entry.id, 0, entry.count, "contado")
        return true
    end
    if alive() and entry.count and not Quest.assumed[entry.id] then -- sem botao de aceitar: a missao ja pode estar ativa de antes
        Quest.assumed[entry.id] = true
        Quest.start(entry, entry.id, 0, entry.count, "contado")
        return true
    end
    return false, "não achei o botão de aceitar de " .. entry.giver
end

------------------------------------------------------------------------------------------------
-- Etapas que nao sao conversa nem luta: segurar, apertar varias vezes, clicar e soltar na hora certa, equilibrar, clicar em
-- alvos. O hub nao conhece esses minijogos pelo nome (as telas deles nao foram medidas): olha so o que apareceu na tela
-- depois de mexer com a missao e decide pelo comportamento - o que se move, qual e a faixa certa, que tecla o jogo pede.
-- MEDIDO: "LIFT  (SPACE)" (mineiros da STORY_3) aceitou apertos repetidos. Da wiki grimoireseras.wiki, sem medicao: barra com
-- centro verde tres vezes, marcador para manter no centro por seis segundos, circulos vermelhos que ficam verdes.
------------------------------------------------------------------------------------------------
Act.LEAD, Act.WINDOW, Act.BEAT = 0.03, 45, 0.12 -- adianto do aperto; quanto dura o contexto da missao; intervalo entre apertos
Act.lead = Act.LEAD -- adianto para soltar na faixa; Act.release corrige com o que mediu em cada erro

function Act.touch() Act.at = os.clock() end

-- So vale perto de uma interacao da missao rastreada, e nunca numa etapa de matar.
function Act.active()
    local t = Quest.lastStep()
    return State.farming and os.clock() - Act.at < Act.WINDOW and not (t and (t.kind == "kill" or t.kind == "defend"))
end

-- boards: tambem os letreiros presos em objetos do mapa, perto do personagem.
function Act.walk(visit, boards)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local layer
    local function down(o)
        for _, c in ipairs(o:GetChildren()) do
            if not c:IsA("GuiObject") then
                if not c:IsA("LayerCollector") then down(c) end
            elseif c.Visible and not (c:IsA("CanvasGroup") and c.GroupTransparency > 0.95) and not Screen.isMenuName(c.Name) then
                visit(c, layer)
                down(c)
            end
        end
    end
    local function open(parent)
        for _, l in ipairs(parent:GetChildren()) do
            if l:IsA("LayerCollector") then -- a classe vem antes de Enabled: pasta nao tem Enabled, e ler dava erro (v10)
                if l ~= State.gui and l.Enabled and (l:IsA("ScreenGui") or boards and l:IsA("BillboardGui")) then
                    layer = l
                    down(l)
                end
            elseif not l:IsA("GuiObject") then
                open(l)
            end
        end
    end
    if pg then open(pg) end
    local _, _, root = World.character()
    for l in pairs(boards and root and World.boards or {}) do
        local on = l.Enabled and (l.Adornee or l.Parent)
        local at = on and (on:IsA("Attachment") and on.WorldPosition or World.partPos(on))
        if at and (at - root.Position).Magnitude < 60 then
            layer = l
            down(l)
        end
    end
end

-- Fora do contexto da missao, tudo que esta na tela e a HUD normal do jogo.
function Act.learn()
    if os.clock() - Act.cleanAt > 30 then
        Act.cleanAt = os.clock()
        for _, list in ipairs({ Act.hud, Act.tried, Act.since, Act.rest }) do
            for g in pairs(list) do if not g.Parent then list[g] = nil end end
        end
    end
    if not State.farming or Act.busy or Act.active() then return end
    local new = {}
    Act.walk(function(g) if not Act.hud[g] then table.insert(new, g) end end)
    if not new[1] then return end
    Screen.scan(true) -- a leitura guardada pode ser de antes de o botao nascer, e ai o minijogo viraria HUD
    local c = Act.sceneButton()
    if c and not Act.hud[c.gui] then return end -- minijogo que o proprio jogador abriu
    for _, g in ipairs(new) do Act.hud[g] = true end
end

-- O que apareceu depois, separado por painel: { root = , items = {...} }.
function Act.scenes()
    local by, list = {}, {}
    local vp = workspace.CurrentCamera.ViewportSize
    Act.walk(function(g)
        local p, z = g.AbsolutePosition, g.AbsoluteSize -- barra ainda vazia tem largura zero, e conta
        if Act.hud[g] or math.max(z.X, z.Y) < 4 or p.X + z.X < 0 or p.X > vp.X or p.Y + z.Y < -60 or p.Y > vp.Y then return end
        local root = g
        while root.Parent and root.Parent:IsA("GuiObject") and not Act.hud[root.Parent] do root = root.Parent end
        local box = root.Parent
        if box and box:IsA("GuiObject") and (box.AbsoluteSize.X < vp.X * 0.7 or box.AbsoluteSize.Y < vp.Y * 0.7) then root = box end
        local s = by[root]
        if not s then
            s = { root = root, items = {} }
            by[root] = s
            table.insert(list, s)
        end
        if #s.items < 250 then table.insert(s.items, g) end
    end)
    return list
end

function Act.rect(g)
    local p, z = g.AbsolutePosition, g.AbsoluteSize
    return { x = p.X, y = p.Y, w = z.X, h = z.Y, r = g.Rotation or 0 }
end

function Act.color(g)
    local tint = g:FindFirstChildOfClass("UIGradient")
    if tint and tint.Enabled and ((g.BackgroundTransparency or 0) < 0.9 or g:IsA("ImageLabel")) then
        local list = tint.Color.Keypoints
        local c, base = list[math.ceil(#list / 2)].Value, g:IsA("ImageLabel") and g.ImageColor3 or g.BackgroundColor3
        return Color3.new(c.R * base.R, c.G * base.G, c.B * base.B)
    end
    if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and (g.ImageTransparency or 0) < 0.9 and g.ImageColor3
        and not (g.ImageColor3.R > 0.95 and g.ImageColor3.G > 0.95 and g.ImageColor3.B > 0.95) then return g.ImageColor3 end
    if (g.BackgroundTransparency or 0) < 0.9 and g.BackgroundColor3 then return g.BackgroundColor3 end
    local stroke = g:FindFirstChildOfClass("UIStroke")
    return stroke and stroke.Enabled ~= false and (stroke.Transparency or 0) < 0.9 and stroke.Color or nil
end
function Act.isGreen(g)
    local c = Act.color(g)
    return c ~= nil and c.G > 0.4 and c.G > c.R * 1.25 and c.G > c.B * 1.15
end
function Act.isRed(g)
    local c = Act.color(g)
    return c ~= nil and c.R > 0.4 and c.R > c.G * 1.5 and c.R > c.B * 1.5
end

local ZONE_WORDS = { "zone", "band", "faixa", "target", "green", "safe", "sweet", "perfect", "good", "goal", "center", "centre", "alvo", "zona", "centro", "verde" }
function Act.zoneScore(g)
    local name, score = Logic.fold(g.Name), Act.isGreen(g) and 2 or 0
    for _, w in ipairs(ZONE_WORDS) do if string.find(name, w, 1, true) then return score + 2 end end
    return score
end

-- Observa o painel por um instante: { [elemento] = { axis = "x"|"y"|"r", fill = cresce em vez de andar } }.
function Act.movers(items, seconds)
    local first, span, moving = {}, {}, {}
    for _, g in ipairs(items) do first[g], span[g] = Act.rect(g), { x = 0, y = 0, w = 0, h = 0, r = 0 } end
    local limit = os.clock() + seconds
    repeat
        task.wait()
        for _, g in ipairs(items) do
            if g.Parent then
                local a, b, s = first[g], Act.rect(g), span[g]
                s.x = math.max(s.x, math.abs(b.x + b.w / 2 - a.x - a.w / 2))
                s.y = math.max(s.y, math.abs(b.y + b.h / 2 - a.y - a.h / 2))
                s.w, s.h = math.max(s.w, math.abs(b.w - a.w)), math.max(s.h, math.abs(b.h - a.h))
                s.r = math.max(s.r, math.abs(b.r - a.r))
            end
        end
    until os.clock() >= limit
    for g, s in pairs(span) do
        if s.w > 3 or s.h > 3 then moving[g] = { axis = s.w >= s.h and "x" or "y", fill = true }
        elseif s.x > 3 or s.y > 3 then moving[g] = { axis = s.x >= s.y and "x" or "y", both = s.x > 3 and s.y > 3 }
        elseif s.r > 3 then moving[g] = { axis = "r" } end
    end
    for g in pairs(moving) do -- quem anda junto com o pai nao conta
        local up = g.Parent
        while up and up:IsA("GuiObject") do
            if moving[up] and not moving[up].fill then moving[g] = nil; break end
            up = up.Parent
        end
    end
    return moving
end

function Act.span(g, axis)
    local r = Act.rect(g)
    if axis == "x" then return r.x, r.x + r.w, r.y, r.y + r.h end
    return r.y, r.y + r.h, r.x, r.x + r.w
end

-- A faixa certa para um marcador: cruza o caminho dele, e menor que a barra e e verde ou tem nome de alvo. Sem isso, so serve
-- se houver uma unica faixa possivel.
function Act.zoneFor(m, how, items)
    local cands, track = {}, 0
    if how.axis == "r" then
        for _, g in ipairs(items) do
            if g ~= m and Act.zoneScore(g) >= 2 and (g.Rotation or 0) ~= 0 then return g, 360 end
        end
        return nil
    end
    local mlo, mhi, clo, chi = Act.span(m, how.axis)
    local up = m.Parent
    if up and up:IsA("GuiObject") then local a, b = Act.span(up, how.axis); track = b - a end
    for _, g in ipairs(items) do
        if g ~= m and not g:IsDescendantOf(m) then
            local lo, hi, glo, ghi = Act.span(g, how.axis)
            if glo < chi and ghi > clo then
                track = math.max(track, hi - lo)
                if not m:IsDescendantOf(g) and hi - lo >= 4 then
                    table.insert(cands, { g = g, size = hi - lo, score = Act.zoneScore(g), text = g:IsA("TextLabel") and g.Text ~= "" })
                end
            end
        end
    end
    local best, plain, count = nil, nil, 0
    for _, c in ipairs(cands) do
        if c.size < track * 0.75 then
            if c.score >= 2 and (not best or c.score > best.score or c.score == best.score and c.size < best.size) then best = c end
            if c.score < 2 and not c.text and not c.g:IsA("GuiButton") and c.size > (how.fill and 0 or mhi - mlo) then plain, count = c, count + 1 end
        end
    end
    best = best or count == 1 and plain or nil
    return best and best.g, track
end

------------------------------------------------------------------------------------------------
-- Roda de coleta: um ponto gira em volta de um circulo e o aperto vale quando ele passa pela parte verde. Descrita em
-- grimoires-era.wiki/materials (E em Gather, e E de novo no verde), sem medicao. O ponto pode andar em circulo ou estar preso numa peca
-- que gira, entao tudo vira angulo em volta do centro.
------------------------------------------------------------------------------------------------
function Act.center(g) return g.AbsolutePosition + g.AbsoluteSize / 2 end
-- Diferenca entre dois valores do marcador; angulo da a volta em 360.
function Act.delta(a, b, how)
    if how.axis == "r" or how.axis == "o" then return (a - b + 180) % 360 - 180 end
    return a - b
end
function Act.angle(g, how)
    local turn, up = 0, g
    while up and up:IsA("GuiObject") do turn += up.Rotation or 0; up = up.Parent end
    local d = Act.center(g) - how.center
    if d.Magnitude < how.radius * 0.35 then return turn % 360 end -- peca do tamanho da roda: so a rotacao diz
    return (math.deg(math.atan2(d.X, -d.Y)) + turn - (g.Rotation or 0)) % 360
end
-- Devolve o marcador, como le-lo e a parte verde, ou nil se nao for uma roda.
function Act.dial(items, moving)
    local green = false
    for _, g in ipairs(items) do green = green or Act.zoneScore(g) >= 2 and not Act.hasText(g) end
    if not green then return nil end
    for m, h in pairs(moving) do
        local how, dot
        if h.axis == "r" then -- peca que gira: o ponto e o pedaco dela fora do centro
            how, dot = { axis = "o", center = Act.center(m), radius = math.max(m.AbsoluteSize.X, m.AbsoluteSize.Y) / 2 }, m
            for _, g in ipairs(items) do
                if g:IsDescendantOf(m) and Act.color(g) and (Act.center(g) - how.center).Magnitude > how.radius * 0.35 then dot = g end
            end
        elseif h.both then -- ponto que anda em circulo: a distancia ate o centro de alguma peca maior nao muda
            local path = {}
            for i = 1, 8 do path[i] = Act.center(m); task.wait() end
            for _, g in ipairs(items) do
                if not how and g ~= m and not moving[g] and not g:IsDescendantOf(m) and math.min(g.AbsoluteSize.X, g.AbsoluteSize.Y) > m.AbsoluteSize.X * 2 then
                    local c, lo, hi = Act.center(g), math.huge, 0
                    for _, p in ipairs(path) do lo, hi = math.min(lo, (p - c).Magnitude), math.max(hi, (p - c).Magnitude) end
                    if lo > 10 and hi - lo < hi * 0.08 and hi < math.max(g.AbsoluteSize.X, g.AbsoluteSize.Y) then how, dot = { axis = "o", center = c, radius = hi }, m end
                end
            end
        end
        if how then
            local zone, best = nil, 1
            for _, g in ipairs(items) do
                local off = (Act.center(g) - how.center).Magnitude
                if g ~= dot and g ~= m and not g:IsDescendantOf(m) and not Act.hasText(g) and Act.zoneScore(g) > best and off < how.radius * 1.5
                    and (off > how.radius * 0.35 or (g.Rotation or 0) ~= 0) then zone, best = g, Act.zoneScore(g) end
            end
            if zone then
                local off = (Act.center(zone) - how.center).Magnitude
                how.half = off > how.radius * 0.35 and math.clamp(math.deg(math.atan2(math.max(zone.AbsoluteSize.X, zone.AbsoluteSize.Y) / 2, off)), 5, 40) or 10
                return dot, how, zone
            end
        end
    end
    return nil
end

function Act.value(m, how)
    if how.axis == "r" then return m.Rotation or 0 end
    if how.axis == "o" then return Act.angle(m, how) end
    local lo, hi = Act.span(m, how.axis)
    if not how.fill then return (lo + hi) / 2 end
    if how.from == nil and how.lo and (lo ~= how.lo or hi ~= how.hi) then how.from = math.abs(lo - how.lo) < math.abs(hi - how.hi) and "hi" or "lo" end
    how.lo, how.hi = how.lo or lo, how.hi or hi
    return how.from == "lo" and lo or hi -- a ponta que cresce
end

-- Marcador na faixa daqui a LEAD segundos, com folga das bordas.
function Act.inZone(x, v, zone, how)
    if how.axis == "r" then return math.abs((x + v * Act.LEAD - (zone.Rotation or 0) + 180) % 360 - 180) < 10 end
    if how.axis == "o" then return math.abs(Act.delta(x + v * Act.LEAD, Act.angle(zone, how), how)) < how.half * 0.7 end
    local lo, hi = Act.span(zone, how.axis)
    local pad, at = (hi - lo) * 0.15, x + v * Act.LEAD
    return at >= lo + pad and at <= hi - pad
end

------------------------------------------------------------------------------------------------
-- Jeitos de apertar: tecla, funcao do botao ou (so com o mouse livre desligado) clique
------------------------------------------------------------------------------------------------
function Act.connected(g, names)
    if type(getconnections) ~= "function" then return false end
    for _, n in ipairs(names) do
        local ok, conns = pcall(function() return getconnections(g[n]) end)
        if ok and type(conns) == "table" then
            for _, c in ipairs(conns) do if c.Function then return true end end
        end
    end
    return false
end

function Act.fire(g, down)
    local c = g.AbsolutePosition + g.AbsoluteSize / 2
    local input = { UserInputType = Enum.UserInputType.MouseButton1, KeyCode = Enum.KeyCode.Unknown, Delta = Vector3.zero,
        UserInputState = down and Enum.UserInputState.Begin or Enum.UserInputState.End, Position = Vector3.new(c.X, c.Y, 0) }
    for _, n in ipairs(down and { "InputBegan", "MouseButton1Down" } or { "InputEnded", "MouseButton1Up", "MouseButton1Click", "Activated" }) do
        local ok, conns = pcall(function() return getconnections(g[n]) end)
        for _, k in ipairs(ok and type(conns) == "table" and conns or {}) do
            if k.Function then
                if n == "InputBegan" or n == "InputEnded" or n == "Activated" then task.spawn(k.Function, input, n == "Activated" and 1 or false)
                else task.spawn(k.Function, c.X, c.Y) end
            end
        end
    end
end

function Act.send(way, down)
    Act.down[way.key or way.gui or way.mouse] = down and way or nil
    if way.key then
        VirtualInputManager:SendKeyEvent(down, Enum.KeyCode[way.key], false, game)
    elseif way.gui then
        Act.fire(way.gui, down)
    else
        local c = way.mouse.AbsolutePosition + way.mouse.AbsoluteSize / 2 + GuiService:GetGuiInset()
        if down then VirtualInputManager:SendMouseMoveEvent(c.X, c.Y, game) end
        VirtualInputManager:SendMouseButtonEvent(c.X, c.Y, 0, down, game, 0)
    end
end
function Act.tap(way)
    Act.send(way, true)
    task.wait(0.03)
    Act.send(way, false)
end

-- Solta o que ficou apertado, mesmo se o minijogo parou no meio.
function Act.letGo()
    for _, way in pairs(table.clone(Act.down)) do Act.send(way, false) end
end

-- O "X" vermelho que abandona o minijogo (visto no video): nem botao para apertar, nem tecla X.
function Act.isExit(g)
    local text, name = Logic.fold(g:IsA("GuiButton") and Screen.buttonText(g) or g:IsA("TextLabel") and g.Text or ""), Logic.fold(g.Name)
    local button = g:IsA("GuiButton") or g.Parent and g.Parent:IsA("GuiButton")
    return button and (text == "x" or text == "×" or text == "" and (name == "x" or name == "close" or name == "exit" or name == "fechar" or name == "sair"))
end

function Act.ways(s, guess)
    local list, down = {}, { "InputBegan", "MouseButton1Down", "MouseButton1Click", "Activated" }
    local function add(w) table.insert(list, w) end
    for _, h in ipairs(s.hints) do
        if h.key ~= "Mouse" and not list[1] then add({ key = h.key, name = "tecla " .. h.key }) end
    end
    local own = s.button and s.button.gui
    local big = own and Act.connected(own, down) and own or nil
    for _, g in ipairs(own and {} or s.items) do
        if g:IsA("GuiButton") and not Act.isExit(g) and Logic.isSafeButton(Screen.buttonText(g)) and not CLOSE_WORDS[Logic.choice(Screen.buttonText(g))] and Act.connected(g, down) then
            if not big or g.AbsoluteSize.X * g.AbsoluteSize.Y > big.AbsoluteSize.X * big.AbsoluteSize.Y then big = g end
        end
    end
    if not big and not own then -- painel inteiro que escuta o clique
        for _, g in ipairs(s.items) do
            if not g:IsA("GuiButton") and not Act.isExit(g) and Act.connected(g, { "InputBegan" }) then big = g; break end
        end
    end
    if big then add({ gui = big, name = "funcao de " .. big.Name }) end
    if guess and (not list[1] or not list[1].key) then
        local keys = { "Space" } -- a tecla de todos os minijogos medidos; na coleta, segundo a wiki, e a mesma que comecou (E)
        if Act.gather and os.clock() - Act.gather.at < 30 then table.insert(keys, 1, Act.gather.key) end
        for _, k in ipairs(keys) do add({ key = k, name = "tecla " .. k }) end
    end
    -- com o jogador longe, o mouse so entra quando nao ha outro jeito ou quando os outros ja falharam: junto deles seria um aperto a mais
    if not CONFIG.Farm.FreeMouse or Input.mouseOk() and (not list[1] or Act.last) then add({ mouse = big or own or s.root, name = "clique" }) end
    return list
end

-- Aparencia do painel sem os numeros que correm sozinhos: serve para saber se o aperto teve efeito.
function Act.look(s)
    local out, n = {}, 0
    for _, g in ipairs(s.items) do
        if g.Parent and Screen.isVisible(g) then
            n += 1
            local c = Act.color(g)
            if c then table.insert(out, ("%d%d%d"):format(c.R * 9, c.G * 9, c.B * 9)) end
            if (g:IsA("TextLabel") or g:IsA("TextButton")) and not string.find(g.Text, "^%s*%d+[%.,:]%d+%s*s?%s*$") then table.insert(out, g.Text) end
        end
    end
    return n .. "|" .. table.concat(out, ",")
end

function Act.open(s)
    return s.root.Parent ~= nil and Screen.isVisible(s.root) and Screen.onScreen(s.root)
end
function Act.going(s) return (s.loose and State.farming or Act.active()) and Act.open(s) end

------------------------------------------------------------------------------------------------
-- Um jogador para cada tipo. Devolvem o jeito que funcionou, ou nil.
------------------------------------------------------------------------------------------------
-- Apertar varias vezes ("LIFT (SPACE)"): cada batida usa todos os jeitos, entao o que o jogo aceitar conta.
function Act.mash(s, open)
    local ways, started, n = Act.ways(s, false), os.clock(), 0
    if #ways == 0 then return nil end
    while Act.running(s, open) and os.clock() - started < 20 do
        if n % 4 == 0 and Act.findRing(Act.sceneButton()) then return "parou: e um anel" end
        if n % 4 == 0 and s.button and Act.band(Act.panel(s.button).items) then return "parou: tem faixa verde" end
        n += 1
        for _, way in ipairs(ways) do if Act.running(s, open) then Act.tap(way) end end
        task.wait(Act.BEAT)
    end
    return not Act.running(s, open) and ways[1].name .. " x" .. n or nil
end
function Act.running(s, open)
    if open then return State.farming and open() end
    return Act.going(s)
end

-- Barra com marcador andando: aperta quando ele entra na faixa certa.
function Act.timing(s, m, how, zone, track)
    local ways, wi, blind, hits = Act.ways(s, true), 1, 0, 0
    if #ways == 0 then return nil end
    local started, x, at, v, ready = os.clock(), Act.value(m, how), os.clock(), 0, 0
    local function place() -- onde a faixa esta: se mudar depois do aperto, ele contou
        if how.axis == "o" then return math.round(Act.angle(zone, how)) end
        return (Act.span(zone, how.axis == "r" and "x" or how.axis))
    end
    while Act.going(s) and os.clock() - started < 40 do
        task.wait()
        local now, nx = os.clock(), Act.value(m, how)
        if now > at then
            local d = Act.delta(nx, x, how)
            if math.abs(d) < track * 0.3 then v = d / (now - at) end -- salto de volta ao comeco nao e velocidade
        end
        x, at = nx, now
        if not m.Parent or not zone.Parent or not Screen.isVisible(m) or not Screen.isVisible(zone) then
            if hits > 0 then break end
        elseif now >= ready and Act.inZone(x, v, zone, how) then
            local look, speed, z0 = Act.look(s), v, place()
            Act.tap(ways[wi])
            local limit, jumped, px, pt = os.clock() + 0.3, false, Act.value(m, how), os.clock()
            repeat
                task.wait()
                local qx, qt = Act.value(m, how), os.clock()
                if math.abs(speed) > 20 and qt > pt then -- parou ou pulou sem estar na ponta da barra
                    local step = math.abs(Act.delta(qx, px, how))
                    jumped = jumped or step < math.abs(speed) * (qt - pt) * 0.2 or step > track * 0.3 and qt - pt < 0.1
                end
                px, pt = qx, qt
            until os.clock() >= limit
            if not Act.open(s) or jumped or Act.look(s) ~= look or z0 ~= place() then
                hits, blind = hits + 1, 0
                Act.touch()
            else
                blind += 1
                if blind >= 2 then wi, blind = wi % #ways + 1, 0 end
            end
            x, at, ready = Act.value(m, how), os.clock(), os.clock() + 0.1
        end
    end
    return hits > 0 and ("%s, %d acertos"):format(ways[wi].name, hits) or nil
end

-- Segurar: solta quando a barra que comecou a andar entra na faixa certa, enche, ou o painel some ou manda soltar.
function Act.hold(s, explicit)
    for _, way in ipairs(Act.ways(s, true)) do
        if not Act.going(s) then break end
        local look, started, why = Act.look(s), os.clock(), nil
        Act.send(way, true)
        local moving = Act.movers(s.items, 0.25)
        local m, how, zone, track
        for g, h in pairs(moving) do
            local z, t = Act.zoneFor(g, h, s.items)
            if z and (not zone or Act.zoneScore(z) > Act.zoneScore(zone)) then m, how, zone, track = g, h, z, t end
            if not m then m, how = g, h end
        end
        local x, at, still = m and Act.value(m, how), os.clock(), os.clock()
        while not why do
            task.wait()
            local now = os.clock()
            if not Act.going(s) then why = "sumiu"
            elseif now - started > 15 then why = "demorou"
            elseif m and not zone and how.fill and now - still > 0.8 then why = "encheu"
            elseif not m and now - started > (explicit and 4 or 1.2) and Act.look(s) == look then why = "nada" -- este jeito nao faz efeito
            else
                for _, h in ipairs(Act.hints(s)) do if h.how == "release" then why = "mandou soltar" end end
            end
            if m and m.Parent then
                local nx = Act.value(m, how)
                local v = now > at and (nx - x) / (now - at) or 0
                if math.abs(nx - x) > 0.2 then still = now end
                x, at = nx, now
                if zone and zone.Parent and Act.inZone(x, v, zone, how) then why = "na faixa" end
            end
        end
        Act.send(way, false)
        if why ~= "nada" and why ~= "demorou" then
            Act.touch()
            task.wait(0.4)
            return way.name .. ", " .. why
        end
    end
    return nil
end

------------------------------------------------------------------------------------------------
-- Segurar e soltar dentro da faixa. MEDIDO no video da v10 (CAPITULO 5, "Light the holy braziers", titulo "HOLD THE FLAME, LET
-- GO INSIDE THE BAND", botao "FLAME (SPACE)"): barra deitada logo acima do botao; segurando ESPACO ela enche da esquerda, entre
-- 0,8 e 1,5 barra por segundo; a faixa verde (122,253,141) mede uns 24% da barra e muda de lugar a cada erro (vista entre 0,47 e
-- 0,86); passar dela escreve "TOO MUCH" e zera; soltar dentro uma vez termina. Nomes e classes dos elementos nao foram medidos.
------------------------------------------------------------------------------------------------
function Act.hasText(g)
    return g:IsA("TextLabel") and g.Text ~= "" or g:IsA("GuiButton") and Screen.buttonText(g) ~= ""
end

-- Faixa parada dentro de uma barra comprida, sem encostar na ponta de onde a barra enche (assim barra de vida nao conta).
-- asked: o titulo manda segurar e soltar, entao vale ate a faixa que nao e verde nem tem nome de alvo.
function Act.band(items, asked)
    local best
    for _, g in ipairs(items) do
        local score = g.Parent and not Act.hasText(g) and Act.zoneScore(g) or -1
        if score >= (asked and 0 or 2) and Screen.isVisible(g) then
            for _, t in ipairs(items) do
                if t ~= g and t.Parent and not Act.hasText(t) and not t:IsDescendantOf(g) then
                    local size = t.AbsoluteSize
                    local axis, long, short = size.X >= size.Y and "x" or "y", math.max(size.X, size.Y), math.min(size.X, size.Y)
                    if long >= 60 and long >= short * 3 then
                        local lo, hi, clo, chi = Act.span(g, axis)
                        local tlo, thi, tclo, tchi = Act.span(t, axis)
                        local mid, free = (clo + chi) / 2, axis == "x" and lo - tlo or thi - hi
                        if mid > tclo - 2 and mid < tchi + 2 and chi - clo <= short * 2.5 + 4 and free > long * 0.04 and lo > tlo - 4 and hi < thi + 4
                            and hi - lo >= long * 0.02 and hi - lo <= long * 0.6 and (not best or score > best.score or score == best.score and long < best.long) then
                            best = { g = g, bar = t, axis = axis, long = long, from = tlo, score = score, items = items }
                        end
                    end
                end
            end
        end
    end
    return best
end

-- Espera a barra ficar parada e vazia: depois de um erro ela ainda desce e a faixa troca de lugar.
function Act.calm(fresh, open, asked)
    local limit, since, last, band = os.clock() + 2.5, os.clock(), nil, nil
    while open() and os.clock() < limit do
        local items = fresh()
        band = Act.band(items) or asked and Act.band(items, true) or nil
        local sig, filled = "", false
        if band then
            local parts = {}
            local lo, _, clo, chi = Act.span(band.g, band.axis)
            table.insert(parts, math.round(lo))
            for _, g in ipairs(band.items) do
                if g ~= band.g and g ~= band.bar and g.Parent and not Act.hasText(g) and not band.bar:IsDescendantOf(g) then
                    local a, b, c, d = Act.span(g, band.axis)
                    if c < chi and d > clo and a >= band.from - 4 and b <= band.from + band.long + 4 then
                        table.insert(parts, math.round(a) .. ":" .. math.round(b))
                        filled = filled or a <= band.from + band.long * 0.02 and b - a > band.long * 0.04 and b - a < band.long * 0.96
                    end
                end
            end
            sig = table.concat(parts, ",")
        end
        if not band or sig ~= last or filled and os.clock() < limit - 1 then last, since = sig, os.clock() end
        if band and os.clock() - since >= 0.12 then break end
        task.wait(0.04)
    end
    return band
end

-- Uma tentativa: aperta, segue a ponta que cresce e solta quando ela for estar no ponto pedido da faixa daqui a `lead` segundos.
-- pace: nada se mexeu nas tentativas anteriores (a barra pode encher so na pintura), entao solta pelo tempo, em barras por segundo.
function Act.charge(band, way, lead, aim, open, fresh, pace)
    local g, axis = band.g, band.axis
    local lo, hi, clo, chi = Act.span(g, axis)
    local first, late = {}, false
    local function watch(items, from) -- tudo que cruza a altura da faixa; from: nasceu depois do aperto
        for _, o in ipairs(items) do
            if o ~= g and not first[o] and o.Parent and not Act.hasText(o) then
                local a, b, c, d = Act.span(o, axis)
                if c < chi and d > clo then first[o] = from and { from, from } or { a, b } end
            end
        end
    end
    watch(band.items)
    local shot, started = { v = 0, half = (hi - lo) / 2 }, os.clock()
    local m, edge, at
    local function value(o)
        local a, b = Act.span(o, axis)
        return edge == "lo" and a or edge == "hi" and b or (a + b) / 2
    end
    shot.value = function() return m and m.Parent and value(m) or nil end
    Act.send(way, true)
    local ok, err = pcall(function()
        while not shot.why do
            task.wait()
            local now = os.clock()
            if not open() then shot.why = "fechou"; break end
            if not g.Parent or math.abs((Act.span(g, axis)) - lo) > 3 then shot.why = "mudou"; break end
            if not m then
                local most, from = 1.5, nil
                for o, f in pairs(first) do
                    if o.Parent then
                        local a, b = Act.span(o, axis)
                        local da, db = math.abs(a - f[1]), math.abs(b - f[2])
                        if math.max(da, db) > most then
                            most, m = math.max(da, db), o
                            edge = math.min(da, db) > most * 0.7 and "mid" or da > db and "lo" or "hi"
                            from = edge == "lo" and f[1] or edge == "hi" and f[2] or (f[1] + f[2]) / 2
                        end
                    end
                end
                if not m and not late and now - started > 0.25 then
                    late = true
                    watch(fresh(), band.from)
                end
                if m then shot.x, at = value(m), now; shot.v = (shot.x - from) / math.max(now - started, 0.01) end
            else
                local x = value(m)
                if x ~= shot.x and now > at then
                    local v = (x - shot.x) / (now - at)
                    shot.v, shot.x, at = shot.fine and shot.v * 0.4 + v * 0.6 or v, x, now
                    shot.fine = true
                end
            end
            if m then
                shot.dir = shot.v >= 0 and 1 or -1
                shot.goal = shot.dir > 0 and lo + (hi - lo) * aim or hi - (hi - lo) * aim
                if (shot.x + shot.v * lead - shot.goal) * shot.dir >= 0 then shot.why = "soltou"
                elseif now - at > 0.6 then shot.why = "parou de encher" end
            elseif pace then
                local far = (axis == "x" and lo + hi - 2 * band.from or 2 * (band.from + band.long) - lo - hi) / 2 / band.long
                if now - started >= far / pace - lead then shot.why, shot.x, shot.v = "soltou", band.from + band.long * (axis == "x" and far or 1 - far), pace * band.long end
            elseif now - started > 0.8 then
                shot.why = "nada"
            end
            if now - started > 8 then shot.why = shot.why or "demorou" end
        end
    end)
    Act.send(way, false)
    if not ok then error(err, 0) end
    return shot
end

local LATE = { ["too much"] = true, ["too late"] = true, ["too long"] = true, ["too strong"] = true, ["too hot"] = true, demais = true, ["muito tarde"] = true, ["tarde demais"] = true, passou = true }
local EARLY = { ["too little"] = true, ["too early"] = true, ["too soon"] = true, ["too weak"] = true, ["too short"] = true, ["too cold"] = true, ["not enough"] = true, pouco = true, ["muito cedo"] = true, ["cedo demais"] = true }
function Act.release(s, open, fresh, asked)
    local ways, wi, deaf, tries, hits, info, pace = Act.ways(s, true), 1, 0, 0, 0, nil, nil
    if #ways == 0 then return nil end
    local started, aim = os.clock(), 0.5
    while open() and os.clock() - started < 75 and tries < 14 + hits * 3 do
        local band = Act.calm(fresh, open, asked)
        if not band then break end
        local before = Act.labels()
        local shot = Act.charge(band, ways[wi], Act.lead, aim, open, fresh, pace)
        local top, limit, look, verdict, word, waited = shot.x, os.clock() + 1.2, 0, nil, nil, nil
        if shot.why == "nada" or shot.why == "fechou" then
            if shot.why == "nada" then deaf += 1; wi = wi % #ways + 1 end
            if deaf >= #ways * 2 then pace, deaf = 1.1, 0 end -- velocidade medida no video: entre 0,8 e 1,5
        else
            tries, deaf = tries + 1, 0
            Act.touch()
            local lo = Act.span(band.g, band.axis)
            local size = band.long
            local function part(x) x = (x - band.from) / size * 100; return band.axis == "y" and 100 - x or x end
            local a, b = part(lo), part(lo + shot.half * 2)
            info = ("soltou a %d%% da barra, faixa de %d%% a %d%%, %.1f barra por segundo"):format(part(shot.x or band.from), math.min(a, b), math.max(a, b), math.abs(shot.v) / size)
            while open() and os.clock() < limit do -- o que o jogo respondeu
                task.wait()
                local x = shot.value()
                if x and shot.dir and (x - top) * shot.dir > 0 then top = x end
                if os.clock() >= look then
                    look = os.clock() + 0.08
                    verdict, word = Act.verdict(before)
                    if verdict ~= nil or band.g.Parent and math.abs((Act.span(band.g, band.axis)) - lo) > 3 then break end
                end
                -- parou dentro da faixa e o jogo ainda nao disse nada: da mais tempo para a tela fechar
                if waited == nil and os.clock() >= limit - 0.05 and shot.goal and math.abs(top - shot.goal) < shot.half then waited = true; limit += 1.5 end
            end
            if not open() or verdict then
                hits += 1
            else -- errou: acerta o ponto de soltar pelo lugar onde a barra parou de verdade
                local over = shot.goal and (top - shot.goal) * shot.dir or 0
                if pace then
                    pace = LATE[word or ""] and pace * 1.25 or EARLY[word or ""] and pace * 0.8 or ({ 0.8, 1.5, 1.1, 2 })[tries % 4 + 1]
                    if tries >= 10 then break end
                elseif shot.why == "mudou" then Act.lead = math.min(0.4, Act.lead + 0.08)
                elseif math.abs(over) > shot.half * 0.6 and math.abs(shot.v) > 1 then Act.lead = math.clamp(Act.lead + over / math.abs(shot.v), -0.05, 0.4)
                elseif LATE[word or ""] then aim = math.max(0.15, aim - 0.2)
                elseif EARLY[word or ""] then aim = math.min(0.85, aim + 0.2)
                else aim = aim == 0.5 and 0.3 or aim < 0.5 and 0.7 or 0.5 end
            end
        end
    end
    if hits == 0 or not info then return nil end
    return ("%s, %s, %d tentativa(s)"):format(ways[wi].name, info, tries)
end

-- Manter o marcador no centro com esquerda e direita. Aprende o sentido se a primeira tentativa afastar.
function Act.balance(s, m, how, zone, track, left, right)
    local held, sign, bad, started, x, at = nil, 1, 0, os.clock(), Act.value(m, how), os.clock()
    local v, since, from, pinned = 0, 0, 0, os.clock()
    local function press(key)
        if key == held then return end
        if held then VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[held], false, game) end
        if key then VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game) end
        held, since, from = key, os.clock(), v
    end
    while Act.going(s) and m.Parent and Screen.isVisible(m) and os.clock() - started < 40 do
        task.wait()
        local now, nx = os.clock(), Act.value(m, how)
        if now > at then v = v * 0.5 + (nx - x) / (now - at) * 0.5 end
        x, at = nx, now
        local center
        if zone and zone.Parent then local lo, hi = Act.span(zone, how.axis); center = (lo + hi) / 2
        else local lo, hi = Act.span(m.Parent, how.axis); center = (lo + hi) / 2 end
        local e = (x + v * 0.15 - center) / track
        if held and now - since > 0.25 then
            local push = held == left and -sign or sign -- para onde o marcador deveria acelerar
            if (v - from) * push < 0 then bad += 1 else bad = math.max(0, bad - 1) end
            if bad >= 3 then sign, bad = -sign, 0 end
            since, from = now, v
        end
        if not held or math.abs(v) > 3 or math.abs(e) < 0.15 then pinned = now end
        if now - pinned > 0.5 then sign, bad, pinned = -sign, 0, now end -- encostado na ponta com a tecla apertada: o lado e o outro
        local dir = e > 0.03 and -1 or e < -0.03 and 1 or 0
        press(dir == 0 and nil or dir * sign < 0 and left or right)
        if now - started > 1 then Act.touch() end
    end
    press(nil)
    return not Act.open(s) and left .. "/" .. right or nil
end

-- Manter no meio com uma tecla so: segurar sobe, soltar desce ("lift" do exame, segundo grimoires-era.wiki/arcane-knight-exam, sem
-- medicao). Se segurar fizer descer, inverte.
function Act.hover(s, m, how, zone)
    for _, way in ipairs(Act.ways(s, true)) do
        local held, sign, wrong, started, x, at, v = false, 1, 0, os.clock(), Act.value(m, how), os.clock(), 0
        local since, from, still, flips = os.clock(), 0, os.clock(), 0
        local function press(on)
            if on ~= held then
                Act.send(way, on)
                held, since, from = on, os.clock(), v
            end
        end
        while Act.going(s) and m.Parent and Screen.isVisible(m) and os.clock() - started < 40 do
            task.wait()
            if not m.Parent then break end
            local now, nx = os.clock(), Act.value(m, how)
            if now > at then v = v * 0.5 + (nx - x) / (now - at) * 0.5 end
            x, at = nx, now
            local lo, hi = Act.span(zone and zone.Parent and zone or m.Parent, how.axis)
            if now - since > 0.3 then -- segurando, a velocidade tem de ir para cima (y menor)
                if held and (v - from) * sign > 1 then wrong += 1 else wrong = 0 end
                if wrong >= 2 then sign, wrong = -sign, 0 end
                since, from = now, v
            end
            if math.abs(v) > 2 or x > lo and x < hi then still = now end
            if now - still > 1 then -- encostado na ponta: ou o lado e o outro, ou esta tecla nao faz nada
                sign, still, flips = -sign, now, flips + 1
                if flips >= 2 then break end
            end
            press((x + v * 0.2 - (lo + hi) / 2) * sign > 0)
            if now - started > 1 then Act.touch() end
        end
        press(false)
        if not Act.open(s) then return way.name end
        if flips < 2 then break end
    end
    return nil
end

-- "Click the glowing line": sem marcador nenhum para seguir, clica na marca. So o mouse faz isso.
function Act.strike(s)
    local n = 0
    while Act.going(s) and Input.mouseOk() and n < 15 do
        local zone, best = nil, 1
        for _, g in ipairs(s.items) do
            if g.Parent and Screen.isVisible(g) and not Act.hasText(g) and Act.zoneScore(g) > best then zone, best = g, Act.zoneScore(g) end
        end
        if not zone then break end
        n += 1
        Act.tap({ mouse = zone })
        task.wait(0.45)
    end
    return n > 0 and not Act.open(s) and ("%d cliques na marca"):format(n) or nil
end

-- Alvos sem texto (circulos vermelhos que ficam verdes): aperta um por um ate mudarem ou sumirem.
function Act.targets(s)
    local groups = {}
    for _, g in ipairs(s.items) do
        if g:IsA("GuiButton") and Screen.buttonText(g) == "" then
            local z = g.AbsoluteSize
            if z.X >= 12 and z.X <= 220 and z.X / z.Y > 0.6 and z.X / z.Y < 1.6 then
                groups[g.Parent] = groups[g.Parent] or {}
                table.insert(groups[g.Parent], g)
            end
        end
    end
    local asked = false
    for _, g in ipairs(s.items) do
        if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" then
            local t = " " .. Logic.fold(g.Text) .. " "
            if not Logic.isSafeButton(g.Text) then return nil end -- painel de loja ou giro
            for _, w in ipairs({ "click", "clique", "tap", "toque", "circle", "circulo", "target", "alvo" }) do asked = asked or string.find(t, w, 1, true) ~= nil end
        end
    end
    for box, list in pairs(groups) do
        local red, size = 0, list[1].AbsoluteSize.X
        for _, g in ipairs(list) do
            if Act.isRed(g) then red += 1 end
            if math.abs(g.AbsoluteSize.X - size) > size * 0.4 then red = -99 end
        end
        if red >= 0 and (red >= 1 and red >= #list * 0.4 or asked and red + #list >= 2) then return box end
    end
    return nil
end
function Act.tapAll(s, box)
    local tries, hit, started, idle = {}, 0, os.clock(), os.clock()
    while Act.going(s) and os.clock() - started < 60 and os.clock() - idle < 3 do
        for _, g in ipairs(box:GetChildren()) do
            if g:IsA("GuiButton") and Screen.buttonText(g) == "" and not Act.isExit(g) and g.Visible and Screen.isVisible(g) and not Act.isGreen(g) and (tries[g] or 0) < 4 then
                tries[g], hit, idle = (tries[g] or 0) + 1, hit + 1, os.clock()
                local way = not Act.connected(g, { "InputBegan", "MouseButton1Down", "MouseButton1Click", "Activated" }) and Input.mouseOk() and { mouse = g } or { gui = g }
                Act.tap(way)
            end
        end
        task.wait(0.05)
    end
    return hit > 0 and ("%d alvos"):format(hit) or nil
end

-- Letras que o jogo manda apertar, da esquerda para a direita.
function Act.keys(s)
    local started, n = os.clock(), 0
    while Act.going(s) and os.clock() - started < 30 do
        local list = {}
        for _, h in ipairs(Act.hints(s)) do if h.alone and h.key ~= "Mouse" and not Act.isGreen(h.gui) then table.insert(list, h) end end
        if #list == 0 then break end
        table.sort(list, function(a, b) return a.gui.AbsolutePosition.X < b.gui.AbsolutePosition.X end)
        Act.tap({ key = list[1].key })
        n += 1
        task.wait(0.15)
    end
    return n > 0 and n .. " teclas" or nil
end

------------------------------------------------------------------------------------------------
-- Anel que fecha ate outro anel parado. MEDIDO no video de 22/12/2026 (CHAPTER 4, "Ataque no batimento cardiaco", botao
-- "ATAQUE (ESPACO)"): o anel branco nasce com 2,7x o raio do amarelo e fecha em linha reta, 2 raios por segundo; fica verde a
-- partir de 1,4x; os quatro apertos aceitos foram entre 1,14x e 1,26x; o texto vai de "1 / 4" a "PAUSA!", e "AGAIN" e errar.
-- Nome, classe e lugar desses elementos nao foram medidos, entao vale qualquer par redondo com o mesmo centro.
------------------------------------------------------------------------------------------------
-- Folga ate o anel parado (em raios dele) em que o hub aperta, na ordem de teste. O primeiro valor veio do video. Se a cor
-- avisar mais tarde do que la, o aperto vai para o meio do que falta (no video: verde a 0,4, apertos entre 0,14 e 0,26).
Act.GAPS = { 0.2, 0.06, 0.32, -0.08 }
local GOOD_WORDS = { ["break"] = true, pausa = true, quebra = true, perfect = true, perfeito = true, great = true, otimo = true, good = true, bom = true, nice = true,
    success = true, sucesso = true, complete = true, completo = true, hit = true, acertou = true }
local BAD_WORDS = { again = true, ["de novo"] = true, ["outra vez"] = true, novamente = true, miss = true, missed = true, errou = true, fail = true, failed = true, falhou = true,
    ["try again"] = true, ["tente de novo"] = true, ["tente novamente"] = true }
for _, list in ipairs({ LATE, EARLY }) do for w in pairs(list) do BAD_WORDS[w] = true end end

-- Cores visiveis de um elemento: fundo, imagem e contorno.
function Act.paints(g)
    local out = {}
    if (g.BackgroundTransparency or 0) < 0.95 and g.BackgroundColor3 then table.insert(out, g.BackgroundColor3) end
    if (g:IsA("ImageLabel") or g:IsA("ImageButton")) and g.Image ~= "" and (g.ImageTransparency or 0) < 0.95 and g.ImageColor3 then table.insert(out, g.ImageColor3) end
    for _, c in ipairs(g:GetChildren()) do
        if c:IsA("UIStroke") and c.Enabled ~= false and (c.Transparency or 0) < 0.95 and c.Color then table.insert(out, c.Color) end
    end
    return out
end
local function greenish(c) return c.G > 0.4 and c.G > c.R * 1.25 and c.G > c.B * 1.15 end

-- Tamanho e centro de um elemento redondo (ou quadrado) desenhado; nil se nao for.
function Act.circle(g)
    local z = g.AbsoluteSize
    if z.X < 4 or math.abs(z.X - z.Y) > math.max(2, z.X * 0.06) or g:IsA("TextLabel") or g:IsA("GuiButton") and Screen.buttonText(g) ~= "" then return nil end
    local c = g.AbsolutePosition + z / 2
    return z.X, c.X, c.Y
end

-- Os pares com o mesmo centro que estao no meio da tela, ou num letreiro perto do personagem.
function Act.circles()
    local vp, list, pairsOf = workspace.CurrentCamera.ViewportSize, {}, {}
    Act.walk(function(g, layer)
        local d, x, y = Act.circle(g)
        if d and (layer:IsA("BillboardGui") or math.abs(x - vp.X / 2) < vp.X * 0.35 and math.abs(y - vp.Y / 2) < vp.Y * 0.42) and #Act.paints(g) > 0 then
            table.insert(list, { g = g, d = d, x = x, y = y, layer = layer })
        end
    end, true)
    for i, a in ipairs(list) do
        for j, b in ipairs(list) do
            if i ~= j and a.layer == b.layer and b.d >= 40 and math.abs(a.d - b.d) > 4 and Act.sameCenter(a, b) then
                table.insert(pairsOf, { a, b }) -- a pode ser o que anda; b, o parado
            end
        end
    end
    return pairsOf
end
function Act.sameCenter(a, b)
    local slack = math.max(3, math.min(a.d, b.d) * 0.08)
    return math.abs(a.x - b.x) <= slack and math.abs(a.y - b.y) <= slack
end

-- Olha por um instante e devolve { t = anel parado, side = 1 fecha / -1 abre, box = o que contem os dois }.
-- Icone que pulsa na HUD nao conta. Se o minijogo ja estava aberto quando o farm ligou, o botao dele tambem parece HUD.
function Act.findRing(button)
    local found, anywhere = Act.circles(), button ~= nil and Act.hud[button.gui] == true
    if #found == 0 then return nil end
    local first, last = {}, {}
    for _, p in ipairs(found) do first[p[1].g], first[p[2].g] = p[1].d, p[2].d end
    local limit = os.clock() + 0.12
    repeat
        task.wait()
        for g in pairs(first) do last[g] = g.Parent and Screen.isVisible(g) and Act.circle(g) or nil end
    until os.clock() >= limit
    local best, score
    for _, p in ipairs(found) do
        local a, b = p[1].g, p[2].g
        if last[a] and last[b] and math.abs(last[b] - first[b]) < 2 and (anywhere or not Act.hud[a] and not Act.hud[b]) then
            local before, now = (first[a] - first[b]) / first[b], (last[a] - first[b]) / first[b]
            if math.abs(before) > 0.4 and math.abs(before) - math.abs(now) > 0.05 then -- esta indo na direcao do parado
                local stroke = b:FindFirstChildOfClass("UIStroke") ~= nil or b:IsA("ImageLabel")
                local n = Act.zoneScore(b) + (stroke and 2 or 0) - math.abs(now) * 0.1
                if not best or n > score then best, score = { m = a, t = b, side = before > 0 and 1 or -1, layer = p[1].layer }, n end
            end
        end
    end
    if best then
        local up = best.t.Parent
        while up and up ~= best.layer and not best.m:IsDescendantOf(up) do up = up.Parent end
        best.box = up or best.layer
    end
    return best
end

-- "(ESPACO)" que nao e pular cena, sair nem voar, e que nao esta de castigo por nao ter respondido.
function Act.sceneButton()
    Screen.scan()
    if Act.noneAt == Screen.at then return nil end -- mesma leitura de tela de antes, e nela nao havia nenhum
    for _, c in ipairs(Screen.choices()) do
        if c.scene and (Act.rest[c.gui] or 0) < os.clock() and Screen.isVisible(c.gui) and not Quest.isCut(c) and not MOVE_WORDS[c.word] and not CLOSE_WORDS[c.word] and Logic.isSafeButton(c.text) then return c end
    end
    Act.noneAt = Screen.at
    return nil
end

-- Com o que apertar: o botao "(ESPACO)", ou a tecla escrita em algum painel da missao.
function Act.ringWays(c)
    if c then return Act.ways({ root = c.gui, items = { c.gui }, hints = { { key = "Space", how = "tap", gui = c.gui } } }, true) end
    local s = { items = {}, hints = {} }
    for _, p in ipairs(Act.scenes()) do
        if not Act.mine(p, true) then return {} end
        s.root = s.root or p.root
        for _, h in ipairs(Act.hints(p)) do table.insert(s.hints, h) end
        for _, g in ipairs(p.items) do table.insert(s.items, g) end
    end
    return s.root and Act.ways(s, true) or {}
end

function Act.labels()
    local out = {}
    Act.walk(function(g) if g:IsA("TextLabel") and (g.TextTransparency or 0) < 0.95 then out[g] = g.Text end end, true)
    return out
end
-- O que o jogo escreveu depois do aperto: true acertou, false errou (e a palavra), nil nada. final: o mesmo texto repetido
-- tambem vale.
function Act.verdict(before, final)
    local bad, said
    for g, text in pairs(Act.labels()) do
        if text == before[g] then
            if final and GOOD_WORDS[Logic.choice(text)] then return true end
            if final and BAD_WORDS[Logic.choice(text)] then bad = true end
        else
            local n, m = Logic.parseCount(text)
            local n0, m0 = Logic.parseCount(before[g] or "")
            local word = Logic.choice(text)
            if n and n > 0 and m <= 30 and not Act.hud[g] and (m0 ~= m or n > n0) or GOOD_WORDS[word] then return true end
            if BAD_WORDS[word] or n and m0 == m and n < n0 then bad, said = true, word end
        end
    end
    if bad then return false, said end
    return nil
end

function Act.playRing(r, c)
    local ways, plan = Act.ringWays(c), {}
    for _, gap in ipairs(Act.GAPS) do for _, way in ipairs(ways) do table.insert(plan, { gap = gap, way = way }) end end
    if #plan == 0 then return nil end
    local k = math.min(Act.plan or 1, #plan)
    local seen, info = {}, { hits = 0, misses = 0, presses = 0 }
    local started, lastPress, row, gone, pending = os.clock(), -99, 0, nil, nil

    local function judge(final)
        local result = Act.verdict(pending.before, final)
        pending.look = os.clock() + 0.08
        if result == nil and not final then return end
        pending = nil
        if result then
            info.hits, row, Act.plan = info.hits + 1, 0, k
            Act.touch()
        else
            info.misses, row = info.misses + (result == false and 1 or 0), row + 1
            if row >= (result == nil and 3 or info.hits == 0 and 1 or 2) then k, row = k % #plan + 1, 0 end -- outro jeito ou outro momento
        end
    end

    while State.farming and os.clock() - started < 75 do
        task.wait()
        local now = os.clock()
        if pending and now >= pending.look then judge(now - pending.at > 0.5) end
        if info.hits == 0 and info.presses >= #plan * 3 then break end -- nada disso funciona aqui
        if not r.t.Parent then info.closed = true; break end
        local D, x, y = Act.circle(r.t)
        if not D or not Screen.isVisible(r.t) then
            gone = gone or now
            if now - gone > 1 then info.closed = true; break end
        else
            gone = nil
            for _, g in ipairs(r.box:GetDescendants()) do
                if g ~= r.t and g:IsA("GuiObject") then
                    local d, gx, gy = Act.circle(g)
                    local paints = d and Screen.isVisible(g) and Act.sameCenter({ d = d, x = gx, y = gy }, { d = D, x = x, y = y }) and Act.paints(g) or {}
                    if #paints == 0 then
                        seen[g] = nil
                    else
                        local gap, st = (d - D) / D * r.side, seen[g]
                        if not st or gap > st.low + 0.25 then -- nasceu ou voltou ao comeco: nova batida
                            seen[g] = { gap = gap, low = gap, from = gap, at = now, born = now, base = paints }
                        else
                            st.low = math.min(st.low, gap)
                            if gap > st.from then st.from, st.base = gap, paints end
                            if now > st.at and gap ~= st.gap then
                                local v = (gap - st.gap) / (now - st.at)
                                st.v, st.gap, st.at = st.v and st.v * 0.4 + v * 0.6 or v, gap, now
                            end
                            local lit = false -- o jogo avisou que e a hora: mudou de cor ou esta verde
                            for i, p in ipairs(paints) do
                                local b = st.base[i]
                                if greenish(p) or b and math.max(math.abs(p.R - b.R), math.abs(p.G - b.G), math.abs(p.B - b.B)) > 0.25 and not (p.R > 0.4 and p.R > p.G * 1.5) then lit = true end
                            end
                            if lit and not st.lit then
                                st.lit, Act.lights = true, true
                                info.green = math.max(info.green or -9, gap)
                            end
                            local at = gap + (st.v or 0) * (Act.LEAD + math.min(now - st.at, 0.05))
                            local goal = lit and (plan[k].gap > 0.3 and plan[k].gap or math.min(plan[k].gap, info.green * 0.5)) or Act.lights and math.min(plan[k].gap, 0) or math.min(plan[k].gap, 0.08)
                            if st.v and st.v < -0.05 and st.from > 0.15 and st.born > lastPress and at <= goal and at > -0.35 then
                                if pending then judge(true) end
                                pending = { at = now, look = now + 0.04, before = Act.labels() }
                                lastPress, info.presses = now, info.presses + 1
                                info.from, info.v, info.gap = st.from, st.v, gap
                                task.spawn(Act.tap, plan[k].way)
                            end
                        end
                    end
                end
            end
        end
    end
    if pending then judge(true) end
    if info.presses == 0 then return nil end
    local text = ("%s, %d apertos, %d acertos, nasce a %+.2f, verde a %s, %.1f por segundo, ultimo aperto a %+.2f"):format(plan[k].way.name, info.presses, info.hits,
        info.from, info.green and ("%+.2f"):format(info.green) or "?", math.abs(info.v), info.gap)
    if info.hits > 0 or info.closed and info.misses == 0 then return text end
    Act.note("anel sem acerto", { "  " .. text, "  " .. r.t:GetFullName(), "  " .. r.box:GetFullName() })
    return nil
end

------------------------------------------------------------------------------------------------
-- Escolher o tipo e jogar
------------------------------------------------------------------------------------------------
function Act.hints(s)
    local list = {}
    for _, g in ipairs(s.items) do
        if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" and #g.Text < 120 and Screen.isVisible(g) and not Act.isExit(g) then
            local key, how, alone = Logic.keyHint(g.Text)
            local word, digit = Logic.choice(g.Text)
            if key and not digit and not MOVE_WORDS[word] then table.insert(list, { gui = g, key = key, how = how, alone = alone }) end
        end
    end
    return list
end

-- Painel que o hub deve deixar quieto: conversa, loja, giro.
function Act.mine(s, exit)
    for _, g in ipairs(s.items) do
        if g:IsA("GuiButton") then
            local text = Screen.buttonText(g)
            local word, digit = Logic.choice(text)
            if digit or MOVE_WORDS[word] or not Logic.isSafeButton(text) or CLOSE_WORDS[word] and not exit or Quest.pickWord({ { word = word, text = text, gui = g } }, ACCEPT_WORDS) then return false end
        end
    end
    return true
end

-- O que ja se mexe sozinho e a faixa que ele cruza; por ultimo, qualquer coisa que se mexa.
function Act.pair(items, moving)
    local m, how, zone, track, any
    for g, h in pairs(moving) do
        local z, t = Act.zoneFor(g, h, items)
        if z and (not zone or Act.zoneScore(z) > Act.zoneScore(zone)) then m, how, zone, track = g, h, z, t end
        any = any or g
    end
    return m, how, zone, track, any
end

-- Devolve o tipo e a funcao que joga.
function Act.kind(s)
    s.hints = Act.hints(s)
    local words, keys = s.button and Logic.fold(s.button.text) or "", {}
    for _, g in ipairs(s.items) do if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text ~= "" then words ..= " " .. Logic.fold(g.Text) end end
    for _, h in ipairs(s.hints) do keys[h.key] = h end
    local box = Act.targets(s)
    if box then return "alvos", function() return Act.tapAll(s, box) end end

    local moving = Act.movers(s.items, 0.3)
    local dot, turn, green = Act.dial(s.items, moving)
    if dot then return "tempo certo na roda", function() return Act.timing(s, dot, turn, green, 360) end end
    local m, how, zone, track, any = Act.pair(s.items, moving)
    local sides = keys.A and keys.D and { "A", "D" } or (keys.Left and keys.Right) and { "Left", "Right" } or nil
    local steady = string.find(words, "balanc", 1, true) or string.find(words, "equilib", 1, true) or string.find(words, "centrado", 1, true)
        or string.find(words, "centered", 1, true) or string.find(words, "steady", 1, true)
    if (sides or steady) and not (m or any) then -- o marcador pode estar encostado na ponta: e a peca mais estreita da barra
        local band = Act.band(s.items)
        local thin = band and band.long * 0.2 or 0
        for _, g in ipairs(band and s.items or {}) do
            if g ~= band.g and not Act.hasText(g) then
                local lo, hi, clo, chi = Act.span(g, band.axis)
                local _, _, blo, bhi = Act.span(band.g, band.axis)
                if clo < bhi and chi > blo and lo >= band.from - 10 and hi <= band.from + band.long + 10 and hi - lo < thin and hi > lo then
                    m, how, zone, track, thin = g, { axis = band.axis }, band.g, band.long, hi - lo
                end
            end
        end
    end
    if (sides or steady) and (m or any) then
        m, how = m or any, how or moving[any]
        local lo, hi = Act.span(m.Parent, how.axis == "y" and "y" or "x")
        if not sides and how.axis == "y" and not how.fill then
            return "manter no meio", function() return Act.hover(s, m, how, zone) end
        end
        return "equilibrio", function() return Act.balance(s, m, how, zone, math.max(track or 0, hi - lo, 1), sides and sides[1] or "A", sides and sides[2] or "D") end
    end
    if keys.Mouse and keys.Mouse.how == "tap" and not zone and #s.hints == 1 and Input.mouseOk() then
        for _, g in ipairs(s.items) do
            if Act.zoneScore(g) >= 2 and not Act.hasText(g) then return "clicar na marca", function() return Act.strike(s) end end
        end
    end
    if not zone and not sides and not steady and #Act.ways(s, false) > 0 and Act.band(s.items) then
        return "segurar e soltar", function() return Act.release(s, function() return Act.going(s) end, function() return s.items end, false) end
    end
    local holdHint
    for _, h in ipairs(s.hints) do holdHint = holdHint or h.how == "hold" and h end
    if holdHint then return "segurar", function() return Act.hold(s, true) end end
    if zone then return "tempo certo", function() return Act.timing(s, m, how, zone, track) end end
    for _, g in ipairs(s.items) do -- faixa verde parada, esperando o jogador segurar para a barra encher
        if Act.zoneScore(g) >= 2 and not g:IsA("TextLabel") and #Act.ways(s, false) > 0 and g.Parent and g.Parent:IsA("GuiObject") and #g.Parent:GetChildren() >= 2 then
            return "clicar e soltar", function() return Act.hold(s, false) end
        end
    end
    local alone = 0
    for _, h in ipairs(s.hints) do if h.alone and h.key ~= "Mouse" then alone += 1 end end
    if alone > 0 and alone == #s.hints then return "teclas", function() return Act.keys(s) end end
    if s.hints[1] then return "apertar", function() return Act.mash(s) end end
    return nil
end

------------------------------------------------------------------------------------------------
-- Minijogo com botao "(SPACE)": e assim que o jogo mostra todos os que foram vistos ("LIFT", "ATAQUE", "FLAME"). O hub fica nele
-- do comeco ao fim e escolhe o jeito pelo que aparece: anel, faixa parada, marcador que anda ou so apertar.
------------------------------------------------------------------------------------------------
function Act.shown(c)
    local g = c.gui
    if not State.farming or not g.Parent or not Screen.isVisible(g) or not Screen.onScreen(g) then return false end
    local text = g:IsA("TextLabel") and g.Text or Screen.buttonText(g)
    local word = Logic.choice(text)
    if word ~= "" then return word == c.word or Screen.isScene(text) and not Quest.isCut({ scene = true, word = word }) end
    Screen.scan() -- botao vazio com o texto por cima
    for _, x in ipairs(Screen.choices()) do if x.gui == g and x.word == c.word then return true end end
    return false
end

-- O que apareceu junto com o botao (o que e da HUD normal fica de fora) e o que estiver encostado nele.
function Act.panel(c)
    local g, vp = c.gui, workspace.CurrentCamera.ViewportSize
    local p, z, old = g.AbsolutePosition, g.AbsoluteSize, Act.hud[g]
    local side, tall = math.max(z.X * 0.6, 120), math.max(z.Y * 2.5, 160)
    local _, how = Logic.keyHint(c.text)
    local s = { root = g, items = {}, near = {}, loose = true, button = c, hints = { { key = "Space", how = how, gui = g } } }
    Act.walk(function(o)
        if o == g or o:IsDescendantOf(g) then return end
        local q, w = o.AbsolutePosition, o.AbsoluteSize
        if math.max(w.X, w.Y) < 4 or q.X > vp.X or q.X + w.X < 0 or q.Y > vp.Y or q.Y + w.Y < -60 then return end
        local close = q.X + w.X >= p.X - side and q.X <= p.X + z.X + side and q.Y + w.Y >= p.Y - tall and q.Y <= p.Y + z.Y + tall
        if #s.items < 400 and (not Act.hud[o] or old and close) then table.insert(s.items, o) end
        if #s.near < 200 and close then table.insert(s.near, o) end
    end)
    return s
end

-- O que o titulo pede.
local TIMED = { ataque = true, attack = true, strike = true, hit = true, golpe = true, golpear = true, bater = true, bata = true }
function Act.says(s, c)
    local text = " " .. Logic.fold(c.text) .. " "
    for _, g in ipairs(s.items) do
        if g:IsA("TextLabel") and #g.Text > 3 and #g.Text < 100 and (not Act.hud[g] or Act.hud[c.gui]) then text ..= "| " .. Logic.fold(g.Text) .. " " end
    end
    local function any(list)
        for _, w in ipairs(list) do if string.find(text, "%f[%a]" .. w .. "%f[%A]") then return true end end
        return false
    end
    return { hold = any({ "hold", "segure", "segurar", "mantenha" }), release = any({ "let go", "release", "solte", "soltar" }),
        steady = any({ "steady", "balance", "balanced", "equilibre", "equilibrio", "centered", "centrado", "firme" }),
        timed = TIMED[c.word] or any({ "ring", "rings", "beat", "heartbeat", "rhythm", "anel", "aneis", "batimento", "ritmo", "timing" }) }
end

function Act.playButton(c)
    local started, born, fails, held, notes, done = os.clock(), os.clock(), 0, false, {}, false
    local function open() return Act.shown(c) end
    while open() and os.clock() - started < 75 and fails < 4 do
        Act.touch()
        Act.last = fails >= 2
        local s, age, kind, result = Act.panel(c), os.clock() - born, nil, nil
        local says = Act.says(s, c)
        local ring = Act.findRing(c)
        local asked = says.hold and says.release
        local band = not ring and age > 0.2 and (Act.band(s.items) or age > 1 and says.hold and (Act.band(s.near) or asked and Act.band(s.items, true)))
        local keep, fn = nil, nil
        if says.steady and not ring and age > 0.2 then
            keep, fn = Act.kind(s)
            if keep ~= "manter no meio" and keep ~= "equilibrio" then keep = nil end
        end
        if ring then
            kind = "anel"
            Act.name(kind)
            result = Act.playRing(ring, c)
        elseif keep then
            kind = keep
            Act.name(kind)
            result = fn()
        elseif band then
            local m, how, zone, track = Act.pair(s.items, Act.movers(s.items, 0.2))
            kind = m and "tempo certo" or "segurar e soltar"
            Act.name(kind)
            if m then
                result = Act.timing(s, m, how, zone, track)
            elseif open() then
                local hud = Act.band(s.items, asked) == nil -- a faixa ja estava na tela quando o farm ligou
                result = Act.release(s, open, function() local now = Act.panel(c); return hud and now.near or now.items end, asked)
            end
        elseif age > (says.timed and 4 or says.release and 2 or 0.5) then
            local m, how, zone, track = Act.pair(s.items, Act.movers(s.items, 0.2))
            if m then
                kind = "tempo certo"
                Act.name(kind)
                result = Act.timing(s, m, how, zone, track)
            elseif (s.hints[1].how == "hold" or says.hold) ~= held then -- se segurar nao adiantar, aperta varias vezes, e o contrario
                kind = "segurar"
                Act.name(kind)
                result = Act.hold(s, true)
            else
                kind = "apertar"
                Act.name(kind)
                result = Act.mash(s, open)
            end
            if not result then held = not held end
        end
        if kind then
            table.insert(notes, kind .. ": " .. (result or "sem efeito"))
            born = os.clock()
            if result then
                done, fails = done or string.sub(result, 1, 5) ~= "parou", fails + 0.25
            else
                fails += 1
                Act.note(("minijogo sem efeito (%s) em '%s'"):format(kind, c.text), Act.describe(Act.panel(c)))
            end
        else
            task.wait(0.05)
        end
    end
    if #notes == 0 then return false end -- fechou antes de o hub jogar
    return (done or not open()) and table.concat(notes, " > ", math.max(1, #notes - 3)) or nil
end

-- Etapa de matar com um minijogo por cima: so conta se tiver mesmo um anel ou uma faixa.
function Act.hasGame(c)
    return Act.findRing(c) ~= nil or not Act.hud[c.gui] and Act.band(Act.panel(c).items) ~= nil
end

-- Descreve um painel para o relatorio.
function Act.describe(s)
    local out = {}
    for _, g in ipairs(s.items) do
        if #out >= 30 then break end
        local r, c = Act.rect(g), Act.color(g)
        local text = (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Text or ""
        table.insert(out, ("  %s %s%s %d,%d %dx%d%s"):format(g.ClassName, g.Name, text ~= "" and " '" .. string.sub(text, 1, 60) .. "'" or "", r.x, r.y, r.w, r.h,
            c and (" cor %d,%d,%d"):format(c.R * 255, c.G * 255, c.B * 255) or ""))
    end
    return out
end
function Act.note(title, lines)
    local t = State.tracked
    local id = (t and t.key or "?") .. "/" .. title
    if Act.noted[id] then return end
    Act.noted[id] = true
    if #Act.notes >= 6 then table.remove(Act.notes, 1) end
    table.insert(Act.notes, { title = ("%s | etapa: %s"):format(title, t and t.text or "?"), lines = lines })
    if Store.available then
        local out = {}
        for _, n in ipairs(Act.notes) do table.insert(out, n.title .. "\n" .. table.concat(n.lines, "\n")) end
        pcall(writefile, Store.dir .. "/etapas.txt", table.concat(out, "\n\n"))
    end
end

function Act.name(kind) Act.current, State.status = kind, "Fazendo a etapa: " .. kind end

-- stay: depois de jogar, continua parado ate a etapa contar (no video a contagem so subiu depois de uma cena de uns 3 s).
function Act.play(kind, fn, where, stay)
    local was = Quest.lastStep()
    local cur = was and was.cur or 0
    Act.busy, State.hint = true, nil
    Act.name(kind)
    Move.pause(true)
    local ok, result = pcall(fn)
    Act.last = false
    local clean, err = pcall(Act.letGo)
    if not ok or not clean then State.fault("minijogo", ok and err or result); result = nil end
    if result and stay and was then
        State.status = "Esperando a etapa contar"
        local limit, max = os.clock() + 5, os.clock() + 12
        while State.farming and os.clock() < limit and os.clock() < max do
            local t = Quest.readTracked()
            if not t then limit = os.clock() + 2.5 elseif t.key ~= was.key or (t.cur or 0) > cur then break end
            if Act.sceneButton() then break end
            task.wait(0.15)
        end
    end
    Move.pause(false)
    Act.busy = false
    if result then Act.touch(); Act.done = os.clock() end
    if result == false then return false end
    table.insert(Act.log, ("%s em '%s': %s"):format(Act.current, where, result or "sem efeito"))
    if #Act.log > 10 then table.remove(Act.log, 1) end
    return result
end

function Act.tick()
    if not State.farming or Act.busy or State.dungeon then return end
    if Act.mouse ~= Input.mouseOk() then -- o jogador saiu ou voltou: o que falhou antes pode dar certo agora
        Act.mouse = not Act.mouse
        table.clear(Act.tried)
        table.clear(Act.rest)
    end
    local c = Act.sceneButton()
    if c and (Quest.isSceneButton(c) or Act.hasGame(c)) then
        Quest.scene, State.lastChoice = nil, c.text
        local result = Act.play("ver o que e", function() return Act.playButton(c) end, c.text, true)
        if result then
            Act.tried[c.gui], Act.strikes[c.word] = nil, nil
        elseif result == nil then
            Act.tried[c.gui] = (Act.tried[c.gui] or 0) + 1
            if Act.tried[c.gui] >= 2 or (Act.strikes[c.word] or 0) > 0 then -- nao e minijogo, ou nao deu: espera cada vez mais para nao parar o farm
                Act.strikes[c.word] = (Act.strikes[c.word] or 0) + 1
                Act.tried[c.gui], Act.rest[c.gui] = nil, os.clock() + 60 * 5 ^ (Act.strikes[c.word] - 1)
            end
            if CONFIG.Farm.FreeMouse then State.hint = Act.DEAF end
        end
        return
    end
    if not Act.active() then return end
    local r = (Act.ringFails < 4 or os.clock() - Act.ringAt > 60) and Act.findRing(nil)
    if r then
        local won = Act.play("anel", function() return Act.playRing(r, nil) end, r.t.Name)
        Act.ringFails, Act.ringAt = won and 0 or Act.ringFails + 1, os.clock()
        return
    end
    for _, s in ipairs(Act.scenes()) do if Act.try(s) then return end end
end
Act.DEAF = "Esse minijogo não respondeu à tecla nem ao botão. Se ele só aceita clique, tento com o mouse quando você sair do computador."

-- Espera a tela terminar de abrir.
function Act.settled(g)
    Act.since[g] = Act.since[g] or os.clock()
    return os.clock() - Act.since[g] > 0.5
end

-- Paineis que NAO sao minijogo (MEDIDO: Notifications/DropCard e um toast de missao/XP/nivel).
local SKIP_PANELS = { Notifications = true, DropCard = true, Lista = true, GuiaControles = true, CompletedQuestUI = true }

-- Joga o painel, se o tipo for conhecido. O que nao for conhecido vai para o relatorio.
function Act.try(s)
    local menu = Screen.menu()
    if SKIP_PANELS[s.root.Name] or menu and (Screen.inMenu(s.root) or menu:IsDescendantOf(s.root)) then return false end
    if (Act.tried[s.root] or 0) >= 4 or not Act.mine(s) or not Act.settled(s.root) then return false end
    for g, untilAt in pairs(Act.rest) do -- botao "(SPACE)" que ja foi testado e nao respondeu
        if os.clock() < untilAt and (g == s.root or g:IsDescendantOf(s.root)) then return false end
    end
    Act.last = (Act.tried[s.root] or 0) > 0
    local kind, fn = Act.kind(s)
    if not fn then Act.last = false end
    if fn then
        Act.tried[s.root] = (Act.tried[s.root] or 0) + 1
        if Act.play(kind, fn, s.root.Name) then
            Act.tried[s.root] = nil
        else
            Act.note("minijogo sem efeito (" .. kind .. ") em " .. s.root.Name, Act.describe(s))
            if CONFIG.Farm.FreeMouse then State.hint = Act.DEAF end
        end
        return true
    end
    if State.tracked and State.tracked.kind == "other" and #s.items >= 3 and os.clock() - Act.since[s.root] > 3 then
        Act.note("painel que o hub nao conhece: " .. s.root.Name, Act.describe(s))
    end
    return false
end

------------------------------------------------------------------------------------------------
-- Combate: M1 e skills. O hub mede quantas vezes acerta em cada posicao e fica com a melhor.
-- Acerto = a barra Mastery subiu (medido no video: sobe igual ao dano do proprio jogador). Sem a barra, vale a vida do mob.
------------------------------------------------------------------------------------------------
local Combat = { nextSkill = {}, held = {}, score = {}, log = {}, hits = 0, clicks = 0, foreign = 0, presses = 0, blind = 0, casts = 0, castAt = {}, lastCast = -99, hitAt = -99 }
-- TRY: segundos no alcance para medir uma posicao; DRY: segundos sem acertar para trocar; CAST: o que sobe a maestria
-- nesse tempo depois de uma skill e dela, nao do golpe comum que esta sendo medido
Combat.TRY, Combat.DRY, Combat.GOOD, Combat.CAST = 8, 3, 1, 1.2
local SLOT_KEYS = { ["1"] = "One", ["2"] = "Two" }
local SKILLS = { Z = true, X = true, C = true, V = true, E = true, B = true, G = true }
Combat.STANCES = {
    Above = { name = "em cima do mob", offset = function() return Vector3.new(0, CONFIG.Move.FlyHeight, 0) end },
    Low = { name = "colado em cima do mob", offset = function() return Vector3.new(0, 3, 0) end },
    Stick = { name = "colado do lado do mob", offset = function() return Move.side * 2.5 end },
    Side = { name = "do lado do mob", offset = function() return Move.side * 3.5 end },
    -- embaixo, dentro do chao: so com offset.Y negativo o voo guarda a superficie em Move.sunk
    Deep = { name = "por baixo do mob, no chão", offset = function() return Vector3.new(0, -8, 0) end },
    Under = { name = "colado por baixo do mob, no chão", offset = function() return Vector3.new(0, -5, 0) end },
    High = { name = "alto, em cima do mob", offset = function() return Vector3.new(0, math.clamp(CONFIG.Move.FlyHeight + 3, 8, 12), 0) end }, -- so entra quando ele apanha demais
    Upright = { name = "em cima do mob, em pé", upright = true, offset = function() return Vector3.new(0, 6, 0) end }, -- a da v2, que acertou no video
}

local FLY_STANCES = {
    Glue = { "Low", "Stick", "Above", "Upright" }, -- as duas ultimas so entram se colado nao acertar
    Above = { "Above", "Side", "Low", "Upright" },
    Side = { "Side", "Above", "Low", "Upright" },
    Under = { "Deep", "Under", "Above", "Low" },
}
Combat.SAFER = { "Deep", "Under", "High" } -- as que o hub testa quando ele apanha demais, nesta ordem

-- Combinacoes de slot e posicao, da preferida para a ultima: "2/Above", "2/Side", ...
function Combat.setups()
    local stances = table.clone(FLY_STANCES[CONFIG.Move.FlyPosition] or FLY_STANCES.Glue)
    if CONFIG.Move.FlyHeight <= 3 then table.remove(stances, table.find(stances, stances[1] == "Low" and "Above" or "Low")) end
    if not CONFIG.Combat.AutoStance then stances = { stances[1] } end
    local out = {}
    for _, st in ipairs(stances) do table.insert(out, CONFIG.Combat.Slot .. "/" .. st) end
    local g = Combat.guard
    for i, st in ipairs(CONFIG.Combat.AutoStance and Combat.SAFER or {}) do
        local id = CONFIG.Combat.Slot .. "/" .. st
        local at = table.find(out, id)
        if g and at then table.remove(out, at) end
        if g or CONFIG.Combat.Best == id and not at then table.insert(out, math.min(g and i or 2, #out + 1), id) end
    end
    if g then -- a que estava em uso ja foi medida: as outras se comparam com ela
        local at = table.find(out, g.id)
        if at then table.insert(out, 1, table.remove(out, at)) end
    end
    return out
end

function Combat.parts(id) return string.match(id, "^([^/]+)/(.+)$") end

-- Combinacao em uso. A salva vale enquanto existir na lista (a posicao escolhida em Combate > Voo muda a lista).
function Combat.setup()
    local list = Combat.setups()
    if not Combat.id or not table.find(list, Combat.id) then
        local saved = table.find(list, CONFIG.Combat.Best) ~= nil
        Combat.id, Combat.calibrated, Combat.score = saved and CONFIG.Combat.Best or list[1], saved, {}
    end
    return Combat.id
end

function Combat.recalibrate()
    Combat.id, Combat.calibrated, Combat.score, CONFIG.Combat.Best = nil, false, {}, ""
    Combat.guard, Combat.guardAt = nil, -99
    markDirty()
end

function Combat.describe(id)
    local slot, st = Combat.parts(id)
    return (slot == "2" and "grimório, " or slot == "1" and "arma, " or "") .. Combat.STANCES[st].name
end

-- Proxima combinacao a testar, ou a que mais acertou por segundo e true. A primeira que acerta GOOD vezes por segundo ja
-- serve; senao testa todas, e a preferida so perde para uma que acerte 1,5 vez mais. nil: nada acertou.
function Combat.choose(list, score)
    local best, bestRate
    for i, id in ipairs(list) do
        local sc = score[id]
        if not sc or sc.t < Combat.TRY and not sc.dry then return id, false end
        local rate, g = sc.hits / math.max(sc.t, 0.1), Combat.guard
        if g then -- ele esta apanhando demais: a que acerta pelo menos metade levando um quarto do dano ja serve
            local hurt = Combat.hurt(sc)
            if not sc.dry and rate >= g.rate * 0.5 and hurt <= g.hurt * 0.25 then return id, true end
            rate = rate >= g.rate * 0.35 and Logic.worth(rate, hurt) or 0
            if rate > 0 and (not bestRate or rate > bestRate) then best, bestRate = id, rate end
            continue
        end
        if rate >= Combat.GOOD and not sc.dry then return id, true end
        if i == 1 then rate *= 1.5 end
        if sc.hits > 0 and (not bestRate or rate > bestRate) then best, bestRate = id, rate end
    end
    return best, best ~= nil
end

-- Parte da vida perdida por segundo no alcance do mob.
function Combat.hurt(sc) return (sc.hurt or 0) / math.max(sc.near or 0, 1) end

-- Apanhando nessa posicao a ponto de morrer em menos de 100 s: mede as outras, sem parar de bater. No maximo uma vez a cada 10 minutos.
Combat.guardAt, Combat.deaths, Combat.vitals, Combat.deathLog = -99, 0, {}, {}
function Combat.watchHurt(id, sc)
    if (sc.near or 0) > 60 then sc.near, sc.hurt, sc.t, sc.hits = sc.near / 2, sc.hurt / 2, sc.t / 2, sc.hits / 2 end -- vale mais o que aconteceu agora
    if not Combat.calibrated or Combat.guard or not CONFIG.Combat.AutoStance or os.clock() < Combat.guardAt or sc.dry
        or (sc.near or 0) < 10 or sc.t < Combat.TRY or Combat.hurt(sc) < 0.01 or State.ward and os.clock() - State.ward.at < 30 then return false end -- defendendo alguem nao e hora de testar
    Combat.guard, Combat.guardAt = { id = id, rate = sc.hits / math.max(sc.t, 0.1), hurt = Combat.hurt(sc) }, os.clock() + 600
    Combat.score, Combat.calibrated = { [id] = sc }, false
    return true
end

-- Vida e mobs em volta nos ultimos segundos, para o relatorio dizer como foi cada morte.
function Combat.watch()
    local _, hum, root = World.character()
    if not State.farming or not hum or not root then return end
    local near, names = World.hostiles(root.Position, 30), {}
    for _, m in ipairs(near) do names[m.model.Name] = (names[m.model.Name] or 0) + 1 end
    table.insert(Combat.vitals, { at = os.clock(), hp = World.health(hum), near = #near, names = names, status = State.status, id = Combat.id })
    if #Combat.vitals > 16 then table.remove(Combat.vitals, 1) end
end
-- Perdeu vida nos ultimos 3 s.
function Combat.losing()
    local sum = 0
    for i = 2, #Combat.vitals do
        if os.clock() - Combat.vitals[i].at < 3 then sum += math.max(0, Combat.vitals[i - 1].hp - Combat.vitals[i].hp) end
    end
    return sum > 0.02
end
function Combat.died()
    Combat.deaths += 1
    local now, last, list, before, drop = os.clock(), Combat.vitals[#Combat.vitals], {}, {}, 0
    for i, v in ipairs(Combat.vitals) do
        if now - v.at < 8 then
            table.insert(before, ("%d%%"):format(v.hp * 100))
            local was = Combat.vitals[i - 1]
            if was then drop = math.max(drop, was.hp - v.hp) end
        end
    end
    for name, n in pairs(last and last.names or {}) do table.insert(list, n .. " " .. name) end
    table.insert(Combat.deathLog, ("%s | posicao %s | a 30 studs: %s | vida a cada meio segundo: %s | maior perda %d%%"):format(last and last.status or "?", last and tostring(last.id) or "?",
        #list > 0 and table.concat(list, ", ") or "ninguem", #before > 0 and table.concat(before, " ") or "nao lida", drop * 100))
    if #Combat.deathLog > 6 then table.remove(Combat.deathLog, 1) end
    table.clear(Combat.vitals)
end

function Combat.note(id, sc)
    table.insert(Combat.log, ("%s: %.1f s no alcance, %d acertos, perdeu %d%% da vida por minuto%s"):format(id, sc.t, sc.hits, Combat.hurt(sc) * 6000, sc.dry and " (parou de acertar)" or ""))
    if #Combat.log > 16 then table.remove(Combat.log, 1) end
end

-- Fim de um teste: anota e passa para a proxima posicao ou fica com a melhor.
function Combat.advance()
    Combat.note(Combat.id, Combat.score[Combat.id])
    local nextId, final = Combat.choose(Combat.setups(), Combat.score)
    if not nextId and Combat.guard then nextId, final = Combat.guard.id, true end
    if final then Combat.guard = nil end
    if not nextId then
        if Combat.way() == "Click" or CONFIG.Farm.FreeMouse then
            State.hint = "Nenhum golpe comum acertou ainda. Use Extras > Gravar meu ataque e me mande o relatório."
        end
        CONFIG.Combat.Way = (Combat.way() == "Click" or CONFIG.Farm.FreeMouse) and "Remote" or "Click"
        markDirty()
        Combat.score, Combat.calibrated = {}, false
        Combat.id = Combat.setups()[1]
        return
    end
    Combat.id, Combat.calibrated = nextId, final
    if final and CONFIG.Combat.Best ~= nextId then
        CONFIG.Combat.Best = nextId
        markDirty()
    end
end

-- Estado de uma skill pela barra do jogo: "ready", "wait" ("9s"), "locked" ("Mastery 50") ou nil se a barra nao esta na tela.
function Combat.skillState(key)
    for _, t in ipairs(Screen.scan().texts) do
        if Logic.trim(t.Text) == key and Screen.seen(t) then
            local box, words = t.Parent, nil
            for _ = 1, 3 do
                if not box or box:IsA("LayerCollector") then break end
                local inside, crowded = {}, false
                for _, d in ipairs(box:GetDescendants()) do
                    if d:IsA("TextLabel") and d ~= t and Screen.isVisible(d) and (d.TextTransparency or 0) < 0.9 then
                        if SKILLS[Logic.trim(d.Text)] then crowded = true; break end
                        table.insert(inside, Logic.fold(d.Text))
                    end
                end
                if crowded then break end -- ja pegou a skill vizinha
                words, box = inside, box.Parent
            end
            if words then
                local rank = tonumber(LocalPlayer:GetAttribute(NAMES.MasteryXp[1])) or 0
                for _, w in ipairs(words) do
                    local need = string.match(w, "^mastery (%d+)$") or string.match(w, "^maestria (%d+)$")
                    if need and tonumber(need) > rank then return "locked" end
                end
                for _, w in ipairs(words) do if string.find(w, "^%d+%.?%d*%s*s$") and tonumber(string.match(w, "^[%d%.]+")) > 0 then return "wait" end end
                return "ready"
            end
        end
    end
    return nil
end

-- Arma do slot na mao? (nil: sem personagem)
function Combat.armed(slot)
    local char = World.character()
    if not char then return nil end
    local out = char:GetAttribute(NAMES.GrimoireOut)
    local grimoire = out ~= nil and out ~= "" and out ~= false
    if Mine.held(char) then return false end -- com a picareta na mao nada bate, diga o que disser GrimoireOut
    if slot == "2" then return grimoire end
    return not grimoire and char:FindFirstChildOfClass("Tool") ~= nil
end

-- Saca a arma do slot. A mesma tecla tambem guarda, entao com a arma na mao ela nunca e apertada. Se a tecla nao muda a
-- leitura duas vezes (cena, dialogo ou atualizacao do jogo), espera mais; e golpe acertando prova que a arma esta na mao.
function Combat.draw(char)
    local slot = Combat.parts(Combat.setup())
    if not SLOT_KEYS[slot] then return end
    local held = Combat.held
    local mine = held.char == char and held.slot == slot
    local pick = Mine.held(char)
    if pick and pick:IsA("Tool") then -- guarda a picareta antes: a tecla do slot pode achar que o grimorio ja esta fora
        char:FindFirstChildOfClass("Humanoid"):UnequipTools()
        task.wait(0.1)
    end
    if Combat.armed(slot) then
        Combat.blind = 0
        return
    end
    if mine and os.clock() - held.at < (Combat.blind >= 2 and 20 or 3) then return end
    if os.clock() - Combat.hitAt < 20 and mine or Quest.talking or Quest.sceneAt and os.clock() - Quest.sceneAt < 1.5 then return end
    Combat.presses += 1
    Input.key(SLOT_KEYS[slot])
    Mine.inHand = nil
    local limit = os.clock() + 1.5
    repeat task.wait(0.1) until Combat.armed(slot) or os.clock() > limit
    if not Combat.armed(slot) then Combat.blind += 1 end
    Combat.held = { char = char, slot = slot, at = os.clock() }
end

-- Quanto a maestria subiu desde a ultima leitura (so sobe com golpe seu); nil se ela nao existe.
function Combat.gain()
    local n = NAMES.MasteryXp
    if string.find(Logic.fold(Screen.value(NAMES.Mastery, "Bar") or ""), "max", 1, true) then return nil end -- MEDIDO: "MAX" ou "MÁX", e a barra nao anda mais
    local cur, rank = LocalPlayer:GetAttribute(n[2]), LocalPlayer:GetAttribute(n[1])
    if type(cur) == "number" then
        cur += tonumber(LocalPlayer:GetAttribute(n[4])) or 0
        rank = (tonumber(rank) or 0) + (tonumber(LocalPlayer:GetAttribute(n[3])) or 0)
    else
        cur, rank = Logic.vital(Screen.value(NAMES.Mastery, "Bar") or ""), 0
    end
    local last, lastRank = Combat.mastery, Combat.rank
    Combat.mastery, Combat.rank = cur, rank
    if not cur then return nil end
    if not last or cur == last and rank == lastRank then return 0 end
    return cur > last and cur - last or 1 -- subiu de nivel: a barra recomeca
end

-- Pedido de ataque do jogo; nil se a atualizacao mudou o lugar dele.
function Combat.remote()
    local r = Combat.attackRemote
    if r and r.Parent then return r end
    r = game:GetService("ReplicatedStorage")
    for _, name in ipairs(NAMES.Attack) do r = r and r:FindFirstChild(name) end
    Combat.attackRemote = r and r:IsA("RemoteEvent") and r or nil
    return Combat.attackRemote
end

function Combat.way() return (CONFIG.Combat.Way ~= "Click" or CONFIG.Farm.FreeMouse) and Combat.remote() and "Remote" or "Click" end

-- Mira das skills sem encostar no mouse. O servidor pergunta a posicao do mouse por RemoteFunction; enquanto o hub solta uma
-- skill, a resposta do proprio jogo segue igual, so com a posicao trocada pela do mob. O formato da resposta nao foi medido:
-- so troca se ela for Vector3 ou CFrame, e o relatorio mostra o que veio.
Combat.aim = { hooks = {}, at = -99, swaps = 0 }
function Combat.hookAim()
    local aim = Combat.aim
    if aim.done or type(getcallbackvalue) ~= "function" then return end
    aim.done = true
    for _, path in ipairs(NAMES.Aim) do
        local rf = game:GetService("ReplicatedStorage")
        for _, name in ipairs(path) do rf = rf and rf:FindFirstChild(name) end
        local ok, original = pcall(getcallbackvalue, rf, "OnClientInvoke")
        if rf and rf:IsA("RemoteFunction") and ok and type(original) == "function" then
            table.insert(aim.hooks, { rf = rf, original = original })
            rf.OnClientInvoke = function(...)
                local r = table.pack(original(...))
                aim.kind = typeof(r[1])
                if CONFIG.Farm.FreeMouse and aim.root and aim.root.Parent and os.clock() - aim.at < 2 then
                    if aim.kind == "Vector3" then
                        r[1], aim.swaps = aim.root.Position, aim.swaps + 1
                    elseif aim.kind == "CFrame" then
                        r[1], aim.swaps = CFrame.new(aim.root.Position), aim.swaps + 1
                    end
                end
                return table.unpack(r, 1, r.n)
            end
        end
    end
end

function Combat.unhookAim()
    for _, h in ipairs(Combat.aim.hooks) do pcall(function() h.rf.OnClientInvoke = h.original end) end
    table.clear(Combat.aim.hooks)
end

function Combat.hit(target)
    Combat.clicks += 1
    if Combat.way() == "Remote" then
        Combat.remote():FireServer()
        return
    end
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        local b = Screen.findButton({ "attack", "atacar", "ataque", "m1" })
        if b then Input.press(b) end
        return
    end
    if CONFIG.Farm.FreeMouse then
        State.hint = "O jogo mudou o pedido de ataque. Para bater clicando, desligue Mouse livre em Início."
        return
    end
    if not Input.click(target.root.Position) then Combat.noSpot = (Combat.noSpot or 0) + 1 end
end

function Combat.skills(dist, target)
    if not CONFIG.Combat.Skills or dist > CONFIG.Combat.SkillRange then return end
    for _, k in ipairs({ "Z", "X", "C", "V", "E", "B", "G" }) do
        local state = CONFIG.Combat.SkillKeys[k] and os.clock() >= (Combat.nextSkill[k] or 0) and (Combat.skillState(k) or "unknown")
        if state == "wait" and os.clock() - (Combat.castAt[k] or os.clock()) > 30 then state = "unknown" end -- nenhuma medida demora tanto
        if state == "ready" or state == "unknown" then
            Combat.nextSkill[k] = os.clock() + (state == "ready" and CONFIG.Combat.SkillInterval or math.max(CONFIG.Combat.SkillInterval, 5))
            Combat.hookAim()
            Combat.aim.root, Combat.aim.at = target.root, os.clock()
            Input.aim(target.root.Position)
            Input.key(k)
            Combat.casts, Combat.castAt[k], Combat.lastCast = Combat.casts + 1, os.clock(), os.clock()
            local _, _, root = World.character()
            Move.cast(k, root and root.Position)
            return
        elseif state then
            Combat.nextSkill[k] = os.clock() + (state == "locked" and 20 or 0.4)
        end
    end
end

function Combat.lowHealth(hum) return World.health(hum) * 100 < CONFIG.Safety.RestBelow end

-- Mantem distancia e direcao do alvo: o motor de voo segue o mob sozinho. Devolve o alcance que vale nessa posicao.
function Combat.hold(target, root)
    Move.combat = true
    local _, st = Combat.parts(Combat.setup())
    Broom.leave()
    if Move.follow ~= target.root then
        local d = Vector3.new(root.Position.X - target.root.Position.X, 0, root.Position.Z - target.root.Position.Z)
        Move.side = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, 1)
        Move.goal, Move.follow, Move.followAt = nil, target.root, os.clock()
    end
    Move.offset, Move.upright = Combat.STANCES[st].offset(), Combat.STANCES[st].upright == true
    return math.max(Move.offset.Magnitude + 3, CONFIG.Combat.Range)
end

------------------------------------------------------------------------------------------------
-- Boss protegido: o Demon Bone Boss. MEDIDO no print do Pedro ("Câmara dos Ossos"): o boss dentro de uma bolha roxa com a vida parada, uma mao no chao fora dela e
-- quatro cristais com a placa "CRISTAL" e barra propria; o aviso no alto da tela e "Quebre os cristais da alma • 0/4". O hub quebra os cristais e depois bate no
-- corpo. As maos sairam na v55 a pedido dele (26/12/2026): nenhuma peca, osso ou mob com nome de mao ou braco vira alvo. NAO medido: se os cristais quebram antes do
-- aviso e se ele perde vida sem ninguem bater nas maos.
------------------------------------------------------------------------------------------------
local Shell = { RANGE = 300, HOLD = 25, bad = setmetatable({}, { __mode = "k" }), info = setmetatable({}, { __mode = "k" }), list = {}, log = {}, texts = {}, calm = {}, calmAt = -99, known = {}, broken = 0,
    at = -99, sayAt = -99, guis = {}, guiAt = -99, wide = {}, wideAt = -99, WORDS = { crystal = 1, cristal = 1, cristai = 1, hand = 2, mao = 2 }, VERBS = {},
    SPOTS = { function() return Move.side * 3 end, function() return Vector3.new(0, 3, 0) end, function() return Move.side * 1.5 end, function() return Move.side * 5 + Vector3.new(0, 1, 0) end } }

for w in string.gmatch("break destroy shatter smash hit strike attack quebre quebrem quebrar destrua destruam destruir bata batam bater ataque ataquem atacar acerte acertem acertar", "%S+") do Shell.VERBS[w] = true end

-- "CRISTAL", "Soul Crystals": e cristal. "Crystalized Blood", frases longas e o que fala de mao: nao.
function Shell.kind(text)
    local rank, n = nil, 0
    for w in string.gmatch(Logic.key(text), "%S+") do rank, n = rank or Shell.WORDS[w], n + 1 end
    return rank == 1 and n <= 4 and 1 or nil
end
-- O mesmo para nome de objeto: "SoulCrystal_2".
function Shell.named(inst) return Shell.kind((string.gsub(string.gsub(inst.Name, "(%l)(%u)", "%1 %2"), "[%d_]+", " "))) end
-- 1 se o texto pede para quebrar os cristais. Pedido de bater na mao nao vale nada. Com verbo vale o que vem depois dele ("The hands are up! Break the crystals"). loose: aviso da tela, que pode vir sem
-- verbo ("Crystals 1/4"); a placa "CRISTAL" em cima do cristal esta sempre la e nao e pedido.
function Shell.ask(text, loose)
    if #text > 140 then return nil end
    local got, all = string.match(text, "(%d+)%s*/%s*(%d+)")
    if got and tonumber(all) > 0 and tonumber(got) >= tonumber(all) then return nil end -- "4/4": ja foi
    local verb, first, after, n = false, nil, nil, 0
    for w in string.gmatch(Logic.key(text), "%S+") do
        local rank = Shell.WORDS[w]
        n, first, after, verb = n + 1, first or rank, after or verb and rank or nil, verb or Shell.VERBS[w] == true
    end
    if after and n <= 16 then return after == 1 and 1 or nil end
    if not loose or first ~= 1 or n > 12 then return nil end
    local low = Logic.fold(text)
    if not (string.find(low, "crystals", 1, true) or string.find(low, "cristais", 1, true) or string.find(low, "%d%s*/%s*%d")) then return nil end
    return first
end
-- Onde o alvo esta: a peca, ou o Bone/Attachment que a placa ou o esqueleto apontam.
function Shell.pos(c)
    if not c.spot then return c.part.Position end
    local ok, cf = pcall(function() return c.spot.TransformedWorldCFrame end) -- so Bone tem: a posicao com a animacao
    return ok and typeof(cf) == "CFrame" and cf.Position or c.spot.WorldPosition
end

-- Vida guardada num atributo do proprio objeto, ou no Humanoid dele.
function Shell.vital(inst)
    for k, v in pairs(inst:GetAttributes()) do
        local n = type(v) == "number" and string.lower(k)
        if n == "health" or n == "hp" or n == "currenthealth" or n == "hitsleft" or n == "durability" then return v end
    end
    local hum = inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid")
    if hum then return hum.Health end
    return nil
end

-- Vida do alvo (nil se o jogo nao mostra) e o tamanho somado das barras da placa, que diminui a cada golpe.
function Shell.left(c)
    local hp, bar = Shell.vital(c.part) or c.model and Shell.vital(c.model), nil
    for _, d in ipairs(c.gui and c.gui:GetDescendants() or {}) do
        if d:IsA("TextLabel") then hp = hp or (Logic.vital(d.Text)) end
        if d:IsA("Frame") or d:IsA("ImageLabel") then bar = (bar or 0) + d.Size.X.Scale end
    end
    return hp, bar
end
function Shell.alive(c)
    if not c.part:IsDescendantOf(workspace) or c.spot and not c.spot.Parent or c.gui and (not c.gui.Parent or not c.gui.Enabled) or c.solid and c.part.Transparency >= 1 then return false end
    local hp = Shell.left(c)
    return not hp or hp > 0
end

-- Tudo o que se destroi perto do boss, menos as maos dele. wide: procura tambem objetos com vida que nao dizem o que sao (no Demon Bone Boss, so com nome de cristal).
function Shell.find(target, wide, sheet)
    local now, at, body, out, used, shared = os.clock(), target.root.Position, target.model, {}, {}, {}
    local function add(part, rank, name, gui, spot)
        local key = spot or part
        if not part or not part:IsA("BasePart") or used[key] or key == target.root or World.limb(part.Name) or spot and World.limb(spot.Name) then return end
        local c = { part = part, key = key, rank = rank, name = name, gui = gui, spot = spot, solid = not spot and part.Transparency < 1 }
        local pos = Shell.pos(c)
        if (pos - at).Magnitude > Shell.RANGE then return end
        local model = part:FindFirstAncestorOfClass("Model")
        if model and World.isPlayer(model) then return end
        if model and (body == model or body:IsDescendantOf(model)) then model = nil end
        if model and World.limb(model.Name) then return end
        if model then shared[model] = (shared[model] or 0) + 1 end
        used[key], c.model = true, model
        table.insert(out, c)
    end
    if now - Shell.guiAt > 3 then -- a placa pode estar na tela do jogador, apontando para o objeto
        Shell.guiAt, Shell.guis = now, {}
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        for _, d in ipairs(pg and pg:GetDescendants() or {}) do if d:IsA("BillboardGui") then Shell.guis[d] = true end end
    end
    for _, set in ipairs({ World.boards, Shell.guis }) do
        for gui in pairs(set) do
            local on, spot = gui.Adornee or gui.Parent, nil
            if on and on:IsA("Attachment") then on, spot = on.Parent, on end
            if on and (on:IsA("BasePart") or on:IsA("Model")) and gui.Parent then
                local i = Shell.info[gui]
                if not i or now > i.till then
                    i = { till = now + 4 + math.random() * 2 }
                    for _, l in ipairs(gui:GetDescendants()) do
                        if l:IsA("TextLabel") and not i.rank and #l.Text < 60 then i.rank, i.text, i.ask = Shell.kind(l.Text), l.Text, Shell.ask(l.Text) end
                    end
                    if i.rank and string.find(gui:GetFullName(), "BossIndicators", 1, true) then i.rank, i.ask = nil, nil end -- os drops do painel
                    if i.ask == 1 and on:IsDescendantOf(body) then i.rank = nil end -- pedido escrito em cima do boss: ele nao e o cristal
                    Shell.info[gui] = i
                end
                if i.ask and gui.Enabled and ((World.partPos(on) or at) - at).Magnitude < Shell.RANGE then Shell.hear(sheet, i.text, gui:GetFullName()) end
                if i.rank and gui.Enabled then add(on:IsA("Model") and World.rootOf(on) or on, i.rank, i.text, gui, spot) end
            end
        end
    end
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        local rank = model and model ~= body and model:IsA("Model") and hum.Health > 0 and Shell.named(model)
        if rank and not shared[model] then add(World.rootOf(model), rank, model.Name) end -- o que ja veio pela placa nao entra de novo
    end
    if wide then
        if now - Shell.wideAt > 3 then
            Shell.wideAt, Shell.wide = now, {}
            local ok, parts = pcall(workspace.GetPartBoundsInRadius, workspace, at, 200)
            for _, p in ipairs(ok and parts or {}) do
                local owner = p
                for _ = 1, 3 do
                    if owner == nil or owner == workspace or owner == body or body:IsDescendantOf(owner) then break end
                    local hp = Shell.vital(owner)
                    if sheet.bone then hp = Shell.named(owner) and (hp or 1) end
                    if hp then
                        local mob = owner:IsA("Model") and owner:FindFirstChildOfClass("Humanoid") ~= nil
                        if hp > 0 and not mob and owner:GetAttribute("MiningOre") == nil and not p:IsDescendantOf(body) then table.insert(Shell.wide, { p, owner.Name }) end
                        break
                    end
                    owner = owner.Parent
                end
            end
        end
        local owners = {}
        for _, w in ipairs(Shell.wide) do
            local model = w[1].Parent and w[1]:FindFirstAncestorOfClass("Model") or w[1]
            if w[1].Parent and not owners[model] then owners[model] = true; add(w[1], 3, w[2]) end
        end
    end
    for _, c in ipairs(out) do if c.model and shared[c.model] > 1 then c.model = nil end end -- quatro cristais no mesmo Model: a vida de cada um fica na peca
    return out
end

-- Ele deitou? A cabeca (ou a peca mais alta, menos no Demon Bone Boss, em que ela pode ser uma mao erguida) desceu mais de um terco da altura dele. So para bosses grandes; deitado e sem perder vida por 10 s, nao era isso.
function Shell.lying(target, sheet)
    if not sheet.top or not sheet.top.Parent then
        local head, high, low
        for _, d in ipairs(target.model:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 1 then
                if not head and Logic.key(d.Name) == "head" then head = d end
                if not sheet.bone and not World.limb(d.Name) and (not high or d.Position.Y > high.Position.Y) then high = d end
                if not low or d.Position.Y < low then low = d.Position.Y end
            end
        end
        sheet.top, sheet.topMax, sheet.low = head or high, -math.huge, low
        if not sheet.top then return false end
    end
    local y, now = sheet.top.Position.Y, os.clock()
    sheet.topMax = math.max(sheet.topMax, y)
    local tall = sheet.topMax - sheet.low
    if tall < 12 or sheet.topMax - y < tall * 0.35 then sheet.lieAt = nil; return false end
    if not sheet.lieAt then sheet.lieAt, sheet.lies = now, sheet.lies + 1 end
    return now - math.max(sheet.lieAt, sheet.fellAt or -99) < 10
end

-- Um pedido visto agora. at: quando apareceu; till: ate quando vale depois de sumir da tela.
function Shell.hear(sheet, text, where)
    local now, key = os.clock(), string.gsub(text, "%d+", "N")
    local a = sheet.asks[key]
    if not a or now - a.seen > 2 then
        a = { text = text, at = now }
        sheet.asks[key], sheet.shy = a, true
        sheet.gemsOff = nil
        table.clear(Shell.bad) -- o que nao quebrava antes do pedido pode quebrar agora
        Shell.note("aviso " .. key, ("aviso na tela: '%s' em %s"):format(text, where))
    end
    a.seen, a.till = now, now + Shell.HOLD
end
-- O pedido que vale: o que apareceu por ultimo. Depois de sair da tela ele vale por HOLD segundos, ou ate o boss perder vida.
function Shell.wanted(sheet)
    local now, best = os.clock(), nil
    for _, a in pairs(sheet.asks) do
        if (now - a.seen < 1.5 or now < a.till and (sheet.fellAt or -99) < a.seen + 1) and (not best or a.at > best.at) then best = a end
    end
    return best
end
function Shell.clean(raw)
    local text = Logic.trim((string.gsub(string.gsub(raw, "<[^<>]*>", ""), "%s+", " ")))
    return text, (string.gsub(text, "%d[%d%.,:]*", "N"))
end
-- O que a tela costuma mostrar longe desses bosses: nao e novidade na luta.
function Shell.rest()
    if os.clock() - Shell.calmAt < 60 then return end
    Shell.calmAt = os.clock()
    for _, t in ipairs(Screen.scan().texts) do
        local _, key = Shell.clean(t.Text)
        Shell.calm[key] = true
    end
end
-- Le os textos da tela: os pedidos e, num boss desses, o que apareceu durante a luta, para o relatorio dizer as palavras certas.
function Shell.listen(target, sheet)
    if os.clock() - Shell.sayAt < (sheet.shy and 0.5 or 1) then return end
    Shell.sayAt = os.clock()
    local first = sheet.base == nil and next(Shell.calm) == nil
    sheet.base = sheet.base or {}
    for _, t in ipairs(Screen.scan().texts) do
        local raw, i = t.Text, sheet.labels[t]
        if (not i or i.raw ~= raw or i.rank) and Screen.onScreen(t) then
            local text, key = Shell.clean(raw)
            local flat, chat = t:FindFirstAncestorOfClass("BillboardGui") == nil, t:FindFirstAncestorOfClass("ScrollingFrame") ~= nil -- conversa dos jogadores
            i = { raw = raw, rank = not chat and Shell.ask(text, flat) or nil, line = i and i.line }
            sheet.labels[t] = i
            if i.rank then Shell.hear(sheet, text, Screen.path(t)) end
            if first then sheet.base[key] = true
            elseif sheet.shy and flat and not chat and #text <= 140 and not sheet.base[key] and not Shell.calm[key] and string.find(key, "%a%a%a") then
                sheet.base[key] = true
                if i.line and string.sub(text, 1, #i.line.text) == i.line.text then i.line.text = text -- escrito letra por letra
                elseif not Shell.texts[key] then
                    i.line = { text = text, path = string.sub(Screen.path(t), -45), at = os.clock() - sheet.at, key = key }
                    Shell.texts[key] = true
                    table.insert(Shell.texts, i.line)
                    if #Shell.texts > 24 then Shell.texts[table.remove(Shell.texts, 1).key] = nil end
                end
            end
        end
    end
end

-- O cristal de pe mais perto, e se ha algum. Nao vale por um tempo depois de um que nao perdeu a barra.
function Shell.standing(sheet, from)
    local now, best, bestD, any = os.clock(), nil, nil, false
    if not sheet.shy or now < (sheet.gemsOff or -99) then return nil, false end
    for _, c in ipairs(Shell.list) do
        if c.rank == 1 and Shell.alive(c) then
            local d = (Shell.pos(c) - from).Magnitude
            any = true
            if (Shell.bad[c.key] or 0) <= now and (not best or d < bestD) then best, bestD = c, d end
        end
    end
    return best, any
end

-- O que quebrar agora em vez de bater no corpo; nil se o boss esta perdendo vida ou deitado, ou se nao ha cristal de pe. Cristal de pe ou pedido na tela: cada
-- cristal, e depois o corpo. As maos nunca entram.
function Shell.due(target, sheet)
    local now = os.clock()
    local quiet = now - (sheet.fellAt or sheet.at)
    local open = sheet.fellAt and quiet < 3 or not sheet.fellAt and not sheet.shy and quiet < 4
    if sheet.shy or not open then Shell.listen(target, sheet) end
    local want = Shell.wanted(sheet)
    if open and not want or Shell.lying(target, sheet) and not (want and want.at > sheet.lieAt) then return nil end
    if now < sheet.probeAt and not want then return nil end
    if now - Shell.at > 0.5 or Shell.owner ~= target.model then
        Shell.at, Shell.owner, Shell.list = now, target.model, Shell.find(target, quiet > 12 or want and sheet.bare, sheet)
        if #Shell.list == 0 and (quiet > 12 or want) and not sheet.told then sheet.told = true; Shell.survey(target) end
    end
    local _, _, root = World.character()
    if not root then return nil end
    local best, bestD = nil, nil
    if want then
        local any = false
        for _, c in ipairs(Shell.list) do
            if (c.rank == 1 or sheet.bare) and Shell.alive(c) then
                local d = (Shell.pos(c) - root.Position).Magnitude
                any = true
                if (Shell.bad[c.key] or 0) <= now and (not best or d < bestD) then best, bestD = c, d end
            end
        end
        want.had = want.had or any
        sheet.bare = not want.had -- pediu e nenhum tem placa: na proxima leitura vale qualquer objeto com vida
        if best then want.over = nil; return best end
        if want.had and not any and not want.over then want.over, sheet.probeAt = true, now + 5; return nil end -- acabaram: o corpo primeiro
        if open or now < sheet.probeAt then return nil end
    else
        local c, any = Shell.standing(sheet, root.Position)
        if c then sheet.gemming = true; return c end
        if sheet.gemming and not any then sheet.gemming, sheet.probeAt = nil, now + 5; return nil end -- quebrou todos: agora o corpo
    end
    if quiet < 12 then return nil end
    for _, c in ipairs(Shell.list) do
        local d = (Shell.pos(c) - root.Position).Magnitude
        if c.rank == 3 and (Shell.bad[c.key] or 0) <= now and (not best or d < bestD) and Shell.alive(c) then best, bestD = c, d end
    end
    return best
end

-- key: linhas da mesma coisa ficam so com a ultima e a contagem.
function Shell.note(key, line)
    local n = 1
    for i = #Shell.log, 1, -1 do if Shell.log[i].key == key then n += table.remove(Shell.log, i).n end end
    table.insert(Shell.log, { key = key, n = n, line = line })
    if #Shell.log > 8 then table.remove(Shell.log, 1) end
end
function Shell.describe(inst)
    local list = {}
    for k, v in pairs(inst:GetAttributes()) do if string.sub(k, 1, 4) ~= "RBX_" then table.insert(list, k .. "=" .. string.sub(tostring(v), 1, 20)) end end
    table.sort(list)
    return ("%s %s%s"):format(inst.ClassName, inst:GetFullName(), #list > 0 and " {" .. string.sub(table.concat(list, " "), 1, 140) .. "}" or "")
end
-- O boss nao perde vida e o hub nao achou nada para quebrar: guarda o que ha em volta, para o relatorio.
function Shell.survey(target)
    local texts, parts = {}, {}
    for _, set in ipairs({ World.boards, Shell.guis }) do
        for gui in pairs(set) do
            local on = gui.Adornee or gui.Parent
            local part = on and (on:IsA("BasePart") and on or on:IsA("Model") and World.rootOf(on) or on:IsA("Attachment") and on.Parent)
            local label = gui:FindFirstChildWhichIsA("TextLabel", true)
            if part and part:IsA("BasePart") and label and #texts < 8 and (part.Position - target.root.Position).Magnitude < 250 then table.insert(texts, ("'%s' em %s"):format(string.sub(label.Text, 1, 30), on:GetFullName())) end
        end
    end
    for _, d in ipairs(target.model:GetDescendants()) do if d:IsA("BasePart") and #parts < 12 then table.insert(parts, d.Name) end end
    Shell.note("em volta", ("%s nao perde vida e nao achei o que quebrar | placas perto: %s | partes dele: %s"):format(target.model.Name, #texts > 0 and table.concat(texts, " ; ") or "nenhuma", table.concat(parts, ", ")))
end

-- Voa ate o cristal, ou outra protecao, e bate ate quebrar. Devolve true se mudou alguma coisa.
function Shell.smash(on, c, target, sheet)
    local status, boss = State.status, target.model.Name
    State.status = ("Quebrando %s que protege %s"):format(c.rank == 1 and "o cristal" or c.name, boss)
    local first, bar0 = Shell.left(c)
    local hp, bar, spot, swings, nextHit = first, bar0, 1, 0, 0
    local began, lastFall, arrived, why = os.clock(), os.clock(), nil, nil
    local where, wait, moved = Shell.describe(c.spot or c.model or c.part), (first or bar0) and 3 or 6, false
    local proxy = c.spot and Shell.proxy()
    local part = proxy or c.part
    local asked = Shell.wanted(sheet)
    if Broom.hits > 0 then Broom.leave() else Broom.dismount() end -- aqui nada mede se o golpe montado conta
    while on() do
        Shell.listen(target, sheet)
        if not Shell.alive(c) then why = "quebrou"; break end
        local char, _, root = World.character()
        if not char or Act.busy then break end
        Combat.draw(char)
        local pos = Shell.pos(c)
        if proxy then proxy.CFrame = CFrame.new(pos) end
        if Move.follow ~= part then
            local d = Vector3.new(root.Position.X - pos.X, 0, root.Position.Z - pos.Z)
            Move.side = d.Magnitude > 0.1 and d.Unit or Vector3.new(0, 0, 1)
            Move.goal, Move.follow, Move.followAt = nil, part, os.clock()
        end
        Move.combat, Move.offset, Move.upright = true, Shell.SPOTS[spot](), false
        local dist = (pos - root.Position).Magnitude
        if dist <= Move.offset.Magnitude + 3 then
            if not arrived then arrived, lastFall = os.clock(), os.clock() end
            if os.clock() >= nextHit then
                nextHit, swings = os.clock() + CONFIG.Combat.Interval, swings + 1
                Combat.hit({ root = part })
            end
            Combat.skills(dist, { root = part })
        end
        task.wait(0.05)
        local now, size = Shell.left(c)
        if now and hp and now < hp or size and bar and size < bar - 1e-4 then lastFall, moved = os.clock(), true end
        hp, bar = now, size
        if State.bossFight and State.bossFight.model == target.model then State.bossFight.at = os.clock() end
        if os.clock() - lastFall > (arrived and wait or 20) then
            if not arrived or spot == #Shell.SPOTS then break end
            spot, lastFall = spot + 1, os.clock()
        end
    end
    local here = on() and World.character() ~= nil
    if why and here then
        Shell.broken += 1
        if c.rank == 1 then Shell.known[boss] = true end
        if asked then asked.till = os.clock() + Shell.HOLD end
    elseif here then
        Shell.bad[c.key] = os.clock() + 30
        if c.rank == 1 and not moved and not asked then -- este nao quebra agora: bate no corpo, e tenta de novo mais tarde
            sheet.gemTries = (sheet.gemTries or 0) + 1
            sheet.gemsOff, sheet.gemming = os.clock() + 25 * sheet.gemTries, nil
        end
    end
    Shell.note(c.name .. (why or ""), ("%s: '%s' %s em %.0f s, %d golpes, posicao %d | vida %s para %s, barra %s para %s | pedido: %s | %s"):format(boss, c.name, why or "nada mudou", os.clock() - began, swings, spot,
        tostring(first), tostring(hp), tostring(bar0), tostring(bar), asked and "cristal" or "nenhum", where))
    if proxy then proxy:Destroy() end
    Shell.at, State.status, Move.combat = -99, status, false
    Move.stop()
    return here and (why ~= nil or moved)
end
-- Peca invisivel, so deste cliente, para o voo seguir um ponto do esqueleto.
function Shell.proxy()
    local p = Instance.new("Part")
    p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Parent = "GrimoiresHubPonto", true, false, false, false, 1, Vector3.new(1, 1, 1), workspace
    return p
end

-- Deitado e sem perder vida com golpe no centro: alterna o centro e a cabeca, que estao longe um do outro num boss grande.
function Shell.turn(target, sheet)
    local now = os.clock()
    if not sheet.lieAt then target.root = sheet.body
    elseif now - math.max(sheet.lieAt, sheet.fellAt or -99, sheet.partAt) > 4 then
        target.root, sheet.partAt = target.root == sheet.body and sheet.top.Parent and sheet.top or sheet.body, now
    end
end

-- Ficha da luta com boss: vida, alcance, golpes e o que mudou nele. Diz no relatorio se os golpes nao entram ou se ele so tem muita vida. Devolve true
-- se a vida, ou um escudo guardado em atributo, baixou desde a ultima olhada.
function Combat.sheet(target, f, step, dist, reach)
    local hp, fell = target.hum.Health, false
    if dist <= reach then f.near += step else f.far += step end
    f.close = math.min(f.close, dist)
    if hp < f.hp then f.lost, f.falls, fell = f.lost + f.hp - hp, f.falls + 1, true end
    if fell then f.fellAt, f.works = os.clock(), target.root.Name end
    f.hp, f.ids[Combat.id or "?"] = hp, true
    if os.clock() - f.readAt < 1 then return fell end
    f.readAt = os.clock()
    for k, v in pairs(target.model:GetAttributes()) do
        local was, low = f.attrs[k], string.lower(k)
        if was ~= nil and was ~= v then
            f.turns[k] = (f.turns[k] or 0) + 1
            if type(v) == "number" and type(was) == "number" and v < was and (string.find(low, "health", 1, true) or string.find(low, "shield", 1, true) or string.find(low, "barrier", 1, true)) then fell = true end
        end
        f.attrs[k] = v
    end
    local n = 0
    for _, m in ipairs(World.hostiles(target.root.Position, 60)) do
        if m.model ~= target.model then n += 1; f.around[m.model.Name] = true end
    end
    f.crowd = math.max(f.crowd, n)
    return fell
end
function Combat.newSheet(target)
    local ok, size = pcall(function() return target.model:GetExtentsSize() end)
    local bone = Logic.hasWords(target.model.Name, "demon bone")
    return { hp = target.hum.Health, first = target.hum.Health, max = target.hum.MaxHealth, lost = 0, falls = 0, near = 0, far = 0, close = math.huge, readAt = -99, attrs = {}, turns = {},
        around = {}, crowd = 0, ids = {}, at = os.clock(), body = target.root, partAt = -99, probeAt = -99, asks = {}, labels = {}, smashed = 0, lies = 0, bone = bone, shy = Shell.known[target.model.Name] or bone, hits = Combat.hits, swings = Combat.clicks, size = ok and typeof(size) == "Vector3" and size or nil }
end
function Combat.sheetText(f)
    local turns, ids, around = {}, {}, {}
    for k, n in pairs(f.turns) do table.insert(turns, ("%s x%d=%s"):format(k, n, string.sub(tostring(f.attrs[k]), 1, 24))) end
    for id in pairs(f.ids) do table.insert(ids, id) end
    for name in pairs(f.around) do if #around < 5 then table.insert(around, name) end end
    table.sort(turns)
    table.sort(ids)
    return ("corpo %s | bateu %d vez(es) em cristal ou protecao, deitou %d vez(es)%s | vida %d para %d de %d, baixou %d vez(es), %d no total | %d acertos em %d golpes | no alcance %d s, fora %d s, mais perto %.1f studs | tamanho %s | posicoes %s | mudou nele: %s | em volta: %s"):format(
        f.body.Name, f.smashed, f.lies, f.works and ", apanhou em " .. f.works or "", f.first, f.hp, f.max, f.falls, f.lost, Combat.hits - f.hits, Combat.clicks - f.swings, f.near, f.far, f.close < 1e5 and f.close or -1,
        f.size and ("%dx%dx%d"):format(f.size.X, f.size.Y, f.size.Z) or "?", table.concat(ids, " "), #turns > 0 and string.sub(table.concat(turns, " "), 1, 260) or "nada",
        f.crowd > 0 and f.crowd .. " (" .. table.concat(around, ", ") .. ")" or "ninguem")
end

-- maxTime: segundos sem acertar para desistir do mob; acertando, luta ate um dos dois morrer. Num boss vale o tempo sem ele perder vida nenhuma, seja de quem for o golpe.
-- probe: mob que talvez nem possa apanhar. Se o ataque ja funcionou antes, desiste dele em vez de trocar o ataque.
function Combat.fight(target, maxTime, alive, probe)
    local started, lastHp, last = os.clock(), target.hum.Health, os.clock()
    local lastHit, nextHit, farSince, attacked, lastLife = os.clock(), 0, os.clock(), false, nil
    local result, boss = "parado", target.world or World.isBoss(target.model) or State.mode() == "Boss" and not probe -- mob que so ocupa a espera nao deixa bau
    local sheet = boss and Combat.newSheet(target) or nil
    local seats, bench = 0, nil
    Combat.mastery, Broom.benched = nil, false
    State.hint = nil
    if not (sheet and sheet.shy) then Shell.rest() end
    while alive() do
        local char, hum, root = World.character()
        if not char then result = "morto"; break end
        if target.hum.Health <= 0 or not target.model.Parent then
            result = attacked and "abate" or "sumiu"
            if attacked and target.hum.Health <= 0 and lastHp > 0 then -- o golpe que mata tambem acertou
                Combat.hits += 1
                Broom.landed(Broom.state() == true, bench, Combat.id)
                local sc = Combat.score[Combat.id]
                if sc then sc.hits, sc.dry = sc.hits + 1, nil end
            end
            break
        end
        if Combat.lowHealth(hum) then result = "vida"; break end
        if Act.busy then break end -- abriu um minijogo no meio da luta
        local rival = Foe.due(true)
        if rival then -- termina o mob atual antes de revidar em outro; player que bate vem na hora
            local before = os.clock()
            Foe.fight(alive, rival)
            started, lastHit, last, lastLife, farSince = started + os.clock() - before, os.clock(), os.clock(), nil, nil
            continue
        end
        if sheet and sheet.bone then State.bony = os.clock() end
        local shell = sheet and Shell.due(target, sheet)
        if shell then -- os cristais vem primeiro
            if Shell.smash(function() return alive() and target.hum.Health > 0 and target.model.Parent ~= nil end, shell, target, sheet) then started = os.clock() end
            sheet.smashed, attacked = sheet.smashed + 1, true
            lastHit, last, lastLife, farSince = os.clock(), os.clock(), nil, nil
            if os.clock() - started > maxTime then result = "tempo"; break end
            continue
        end
        if sheet then Shell.turn(target, sheet) end
        if os.clock() - started > maxTime then result = "tempo"; break end
        if Quest.sceneAt and os.clock() - Quest.sceneAt < 1.5 then lastHit = os.clock() end -- cena da historia: ninguem apanha
        Combat.draw(char)
        local reach = Combat.hold(target, root)
        if seats < 2 and Broom.saddle(function() return alive() and target.hum.Health > 0 end) then -- se a luta derruba, nao fica insistindo
            seats += 1
            last, lastHit, lastLife, farSince = os.clock(), os.clock(), nil, nil
            continue
        end
        local mounted = Broom.state() == true
        local dist = (target.root.Position - root.Position).Magnitude
        local id = Combat.setup()
        local sc = Combat.score[id] or { t = 0, hits = 0 }
        Combat.score[id] = sc
        local step = math.min(os.clock() - last, 0.5)
        last = os.clock()
        local life = World.health(hum)
        if dist <= reach then
            sc.near, sc.hurt = (sc.near or 0) + step, (sc.hurt or 0) + math.max(0, (lastLife or life) - life)
            if farSince then lastHit, farSince = os.clock(), nil end
            if os.clock() - Combat.lastCast >= Combat.CAST then sc.t += step end
            if os.clock() >= nextHit then
                nextHit, attacked = os.clock() + CONFIG.Combat.Interval, true
                Combat.hit(target)
                if boss then State.bossFight = { hum = target.hum, model = target.model, pos = target.root.Position, at = os.clock() } end
            end
            Combat.skills(dist, target)
        else
            farSince = farSince or os.clock()
            Combat.skills(dist, target)
            if os.clock() - farSince > 5 then -- parede ou desnivel no caminho
                Move.stop()
                local there = Move.to(target.root.Position, CONFIG.Combat.Range * 0.7, function() return alive() and not (sheet and Shell.due(target, sheet)) end)
                if not there and not sheet then result = "tempo"; break end -- boss que corre: vai atras de novo
                farSince = os.clock()
            end
        end
        lastLife = life
        if sheet and Combat.sheet(target, sheet, step, dist, reach) then started = os.clock() end
        local gain, dropped = Combat.gain(), target.hum.Health < lastHp
        local casting = os.clock() - Combat.lastCast < Combat.CAST
        if casting then lastHit += step end
        lastHp = target.hum.Health
        if gain and gain > 0 then
            Combat.foreign = 0
        elseif dropped and attacked then
            Combat.foreign += 1 -- o mob perdeu vida e a barra nao subiu: foi outro jogador, ou a maestria esta no maximo
        end
        if gain and gain > 0 or dropped and (gain == nil or Combat.foreign > 30 or target.other) then
            if not casting then sc.hits, sc.dry, lastHit = sc.hits + 1, nil, os.clock() end
            Combat.hits += 1
            Broom.landed(mounted, bench, id)
            started = os.clock()
            if not Combat.armed(Combat.parts(id)) then Combat.hitAt = os.clock() end
        elseif mounted and not bench and attacked and Broom.rides() and (Broom.hits == 0 or not sheet) and dist <= reach and os.clock() - lastHit > 2.5 then
            bench = { id = id }
            Broom.benched = true
            Broom.dismount()
            bench.at, last, lastHit, lastLife = os.clock(), os.clock(), os.clock(), nil
        elseif dist <= reach and os.clock() - lastHit > (probe and Combat.hits > 0 and 4 or Combat.DRY) then
            if probe and Combat.hits > 0 then result = "imune"; break end
            if Combat.calibrated then Combat.score, Combat.guard = { [id] = sc }, nil end -- a posicao salva parou de servir: mede tudo de novo
            sc.dry = true
            Combat.advance()
            lastHit = os.clock()
        end
        if Combat.watchHurt(id, sc) or not Combat.calibrated and Combat.id == id and sc.t >= Combat.TRY and not sc.dry then
            Combat.advance()
            lastHit = os.clock()
        end
        task.wait(0.05)
    end
    Move.combat, Broom.benched = false, false
    Move.stop()
    if sheet then target.root = sheet.body end
    return result, sheet
end

------------------------------------------------------------------------------------------------
-- Ciclo do farm
------------------------------------------------------------------------------------------------
local Farm = {}
-- Camara AFK; as funcoes ficam antes das do relatorio.
local Afk = { EVERY = 45, at = -99, signs = 0, seen = {}, path = Store.dir .. "/afk.json",
    queue = queue_on_teleport or queueonteleport or syn and syn.queue_on_teleport or fluxus and fluxus.queue_on_teleport }

function Farm.alive() return State.running and State.farming and not Gift.cut() end

function Farm.wait(seconds)
    local t = os.clock() + seconds
    while Farm.alive() and os.clock() < t do
        if Foe.due() then Foe.fight(Farm.alive) end
        task.wait(0.1)
    end
end

function Farm.set(on)
    if on and Afk.here then
        if Afk.going then Afk.going, State.status, State.hint = false, "Parado", Afk.ASK else task.spawn(Afk.goBack) end
        return
    end
    if on and not Farm.gameOk() then
        State.hint = "Este não é o Grimoires Era novo (place " .. GAME.PlaceId .. ")."
        return
    end
    if on == State.farming then return end
    State.farming = on
    Park.clear()
    if on then
        State.farmStart, State.hint, State.deaths = os.clock(), nil, {}
        State.status = "Começando"
    else
        State.farmTime += os.clock() - State.farmStart
        State.status = "Parado"
        Move.stop()
        task.spawn(function() -- desce so depois de ter piso embaixo
            Move.settle()
            if not State.farming and Broom.mine then Broom.dismount() end
        end)
        Afk.saved.beat, Afk.saved.at = nil, nil -- desligado de proposito: nao religa sozinho
        Afk.write()
    end
end

function Farm.elapsed()
    return State.farmTime + (State.farming and os.clock() - State.farmStart or 0)
end

function Farm.gameOk() return game.GameId == GAME.GameId or game.PlaceId == GAME.PlaceId end

function Farm.onDeath()
    State.died = (State.died or 0) + 1
    Foe.list, Foe.hp = {}, nil
    if not State.farming then return end
    Combat.died()
    Park.died()
    local now = os.clock()
    table.insert(State.deaths, now)
    while now - State.deaths[1] > 300 do table.remove(State.deaths, 1) end
    local e = State.quest and State.quest.entry
    if e and e.boss and CONFIG.Safety.MaxDeaths > 0 then -- boss forte demais: volta para a missao comum por 15 min
        State.entryDeaths[e.id] = (State.entryDeaths[e.id] or 0) + 1
        if State.entryDeaths[e.id] >= 2 then
            State.blocked[e.id], State.entryDeaths[e.id], State.quest = now + 900, 0, nil
        end
    end
    if CONFIG.Safety.MaxDeaths > 0 and #State.deaths >= CONFIG.Safety.MaxDeaths then
        Farm.set(false)
        State.hint = ("Parei: %d mortes em 5 minutos."):format(#State.deaths)
        notify(State.hint)
    end
end

-- Foge dos mobs e espera a vida voltar. Se apanhar no descanso, foge de novo.
function Farm.rest(hum, root)
    State.status = "Fugindo para recuperar vida"
    local limit, last = os.clock() + 90, World.health(hum)
    while Farm.alive() and hum.Health > 0 and root.Parent and os.clock() < limit and World.health(hum) * 100 < CONFIG.Safety.ResumeAt do
        local near, health = {}, World.health(hum)
        for _, m in ipairs(World.hostiles(root.Position, 100)) do table.insert(near, m.root.Position) end
        local hurt = health < last - 0.02
        last = health
        if #near > 0 or hurt then
            if #near == 0 then near[1] = root.Position + root.CFrame.LookVector end -- golpe de longe: sai dali
            local started, hp = os.clock(), health
            Move.to(Logic.escape(root.Position, near, 130), 8, function()
                local now = World.health(hum)
                if os.clock() - started < 1 then hp = now end
                return Farm.alive() and hum.Health > 0 and now > hp - 0.05 -- apanhou na fuga: escolhe outro lado
            end)
            last = World.health(hum)
        else
            State.status = ("Recuperando vida (%d%%)"):format(health * 100)
        end
        task.wait(0.3)
    end
end

-- Bau do boss que acabou de cair: espera uns segundos por ele, abre e volta para a missao. Se ele demorar, abre quando aparecer.
function Farm.bossChest(root)
    -- a etapa costuma mudar no mesmo instante em que o boss morre, entao a morte e conferida aqui e nao dentro da luta
    local f = State.bossFight
    if f and os.clock() - f.at < 90 and (f.hum.Health <= 0 or not f.model.Parent) then
        State.bossFight = nil
        State.bossKill = { pos = f.pos, at = os.clock(), since = f.at, name = f.model.Name, skip = {}, tries = 0 }
    elseif f and os.clock() - f.at > 15 then
        State.bossFight = nil
    end
    local k = State.bossKill
    if not k then return false end
    if not CONFIG.Farm.BossChests or os.clock() - k.at > 90 or k.tries >= 3 then State.bossKill = nil; return false end
    local inst, list = World.bossChest(k.pos, k.since, k.skip)
    if not inst then
        local forms = Quest.targets()
        if #forms > 1 and (Boss.turning(forms[1]) or World.mobs(forms, k.pos, 500)[1]) then return false end -- ainda vem a outra forma dele
        if os.clock() - k.at > 5 then return false end
        State.status = "Esperando o baú de " .. k.name
        task.wait(0.2)
        return true
    end
    local pos = list == World.chests and World.partPos(inst) or World.promptPos(inst)
    if (pos - root.Position).Magnitude > 500 then State.bossKill = nil; return false end
    State.status, State.hint, k.tries = "Abrindo o baú de " .. k.name, nil, k.tries + 1
    local alive = Farm.alive
    if not Move.to(pos, list == World.chests and 2 or 5, alive) then return true end
    Move.stay()
    local function left(seconds) -- abriu: o bau sumiu ou parou de aceitar
        local limit = os.clock() + seconds
        while alive() and os.clock() < limit do
            if not inst.Parent or not inst:IsDescendantOf(workspace) or list == World.prompts and not inst.Enabled then return true end
            task.wait(0.1)
        end
        return false
    end
    local opened
    if list == World.prompts then
        Input.prompt(inst)
        opened = left(2)
        if not opened and (inst.HoldDuration or 0) > 0 then Input.hold(inst); opened = left(2) end
    elseif list == World.clicks then
        Broom.dismount()
        if type(fireclickdetector) == "function" then fireclickdetector(inst) end
        opened = left(2)
    else
        opened = left(2)
    end
    k.note = ("%s em %s: %s"):format(k.name, inst:GetFullName(), opened and "abriu" or "não sei se abriu")
    Move.stop()
    table.insert(State.chestLog, k.note)
    if #State.chestLog > 6 then table.remove(State.chestLog, 1) end
    if opened then State.chests += 1; State.bossKill = nil else k.skip[inst] = k.tries >= 2 or nil end
    return true
end

function Farm.loot(pos)
    if not CONFIG.Farm.LootChests then return end
    for prompt in pairs(World.prompts) do
        local p = World.promptPos(prompt)
        if p and prompt.Enabled and (p - pos).Magnitude <= CONFIG.Farm.LootRadius and World.isLoot(prompt) then
            State.status = "Pegando baú"
            if Move.to(p, 6, Farm.alive) then Input.prompt(prompt) end
            return
        end
    end
end

function Farm.fight(targets, root)
    local list = World.mobs(targets, root.Position, math.huge)
    local mob = list[1]
    if not mob then return end
    local hunt, mode, name = State.mode() == "Boss", State.mode(), CONFIG.Farm.Boss
    local quest = mode ~= "Boss" and mode ~= "Mobs" and State.quest or nil
    local big = hunt or quest ~= nil and Boss.isQuest(quest) -- boss: mais paciencia, e volta logo se ele nao estiver tomando dano
    if hunt then -- havendo copia ou ajudante com o mesmo nome, o que tem a marca de boss
        for _, m in ipairs(list) do if m.model:GetAttribute("Boss") == true then mob = m; break end end
    end
    local label = targets[1]
    if #Boss.forms(label, hunt) > 0 then
        local final
        for _, m in ipairs(list) do if not final and World.isNamed(m.model, { label }) then final = m end end
        mob = final or mob
        if not final then label = mob.model.Name .. " (forma de " .. label .. ")" end
    end
    if not big then mob = World.calm(list) end
    local function alive() return Farm.alive() and State.mode() == mode and (not hunt or CONFIG.Farm.Boss == name) end -- trocou no meio: larga
    local entry = Quest.entryOf(targets[1])
    State.status = (mob.dist > 60 and "Indo até " or "Lutando com ") .. label
    if mob.dist > 25 and not Move.to(mob.root.Position, 12, alive) then
        if alive() then State.skipMob[mob.model] = os.clock() + (big and 5 or 60) end -- inalcancavel agora: tenta outro
        return
    end
    State.status = "Lutando com " .. label
    local pos = mob.root.Position
    local result = Combat.fight(mob, (big or entry and entry.boss) and 300 or 60, alive)
    if hunt and result == "abate" then
        local k = Logic.key(name)
        Boss.kills[k] = (Boss.kills[k] or 0) + 1
    end
    if result == "abate" then
        State.kills += 1
        local q = not hunt and State.quest
        if q and q.source == "contado" and not q.done and (label == targets[1] or World.isNamed(mob.model, { targets[1] })) then
            q.cur += 1
            if q.max and q.cur >= q.max then Quest.finish() end
        end
        Farm.loot(pos)
    elseif result == "tempo" then
        State.skipMob[mob.model] = os.clock() + (big and 10 or 60)
    end
end

-- O que cada painel de Workspace.BossIndicators mostra. MEDIDO no relatorio da v29: "Giant Spider is alive!" com o Timer escondido, ou "Vaelith, the
-- Elf Leader spawns in..." com o Timer a vista ('14:45', que bateu com os 885 s contados pelo hub). O Timer escondido e velho e nao vale.
function Boss.panels(targets)
    local out, folder, list = {}, workspace:FindFirstChild(NAMES.Panels), {}
    for _, c in ipairs(folder and folder:GetChildren() or {}) do
        local mine = targets == nil
        for _, t in ipairs(targets or {}) do mine = mine or Logic.hasWords(t, c.Name) end
        if mine then table.insert(list, c) end
    end
    for _, c in ipairs(list) do
        local up, says, secs, title = nil, {}, nil, nil
        for k, v in pairs(c:GetAttributes()) do
            local f = string.lower(k)
            table.insert(says, k .. "=" .. string.sub(tostring(v), 1, 40))
            if (f == "alive" or f == "isalive") and type(v) == "boolean" then up = v
            elseif (f == "health" or f == "hp") and type(v) == "number" then up = v > 0 end
        end
        table.sort(says)
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text ~= "" and not d:FindFirstAncestor("Drops") then
                local shown, text = Screen.isVisible(d), Logic.fold(d.Text)
                title = title or string.match(d.Text, "^(.-)%s+is alive") or string.match(d.Text, "^(.-)%s+spawns in")
                if shown and string.find(text, "is alive", 1, true) then up = true
                elseif shown and string.find(text, "spawns in", 1, true) then up = false
                elseif shown and d.Name == "Timer" then secs = Logic.clock(d.Text) end
                if #says < 10 then table.insert(says, ("%s%s='%s'"):format(d.Name, shown and "" or " (escondido)", string.sub(d.Text, 1, 40))) end
            end
        end
        table.insert(out, { name = c.Name, inst = c, title = title, up = up, secs = up == false and secs or nil, says = table.concat(says, " ; "), pos = c:IsA("BasePart") and c.Position or nil })
    end
    return out
end

-- Boss com um desses nomes visto vivo, perto ou longe: { by = "mapa" ou "painel", name, dist }. Vale por meio segundo: a viagem pergunta 20 vezes
-- por segundo.
function Boss.sight(targets)
    local c = Boss.seen
    if c and c.key == targets[1] and os.clock() - c.at < 0.5 then return c.found end
    local _, _, root = World.character()
    local from, found, clock = root and root.Position or Vector3.zero, nil, nil
    local m = World.mobs(targets, from, math.huge)[1]
    if m then
        found = { by = "mapa", name = m.model.Name, dist = m.dist }
    else
        for _, p in ipairs(Boss.panels(targets)) do
            if p.secs then clock = p.secs end
            if p.up and os.clock() > Boss.panelBad then found = { by = "painel", name = p.name, dist = p.pos and (p.pos - from).Magnitude or 0 }; break end
        end
    end
    Boss.seen = { key = targets[1], at = os.clock(), found = found, clock = clock }
    return found
end

-- Segundos que o painel do jogo diz que faltam para ele nascer; nil sem painel ou com ele vivo.
function Boss.clock(targets)
    Boss.sight(targets)
    return Boss.seen.clock
end

-- Troca de missao na espera do boss: pega a ultima missao comum com o NPC e repete ate o boss aparecer vivo; ai volta e, se a do boss saiu, pega de
-- novo. Fica salva em Store.place().swap, para o hub reaberto no meio nao esquecer a do boss. phase: "take" (pegar), "do" (matar), "again"
-- (repetir) ou "back" (voltar).
function Boss.npcOf(mob)
    local e, a = Quest.entryOf(mob), Quest.inActive(mob)
    return e and e.model or a and a.npc or mob .. NAMES.GiverSuffix
end

function Boss.activeIds()
    local out = {}
    for _, a in ipairs(Quest.active() or {}) do if type(a) == "table" and type(a.Id) == "string" then table.insert(out, a.Id) end end
    return out
end

function Boss.swapping()
    local p, mode = Store.place(), State.mode()
    local w = p.swap
    if type(w) ~= "table" then return nil end
    local ok = type(w.boss) == "string" and type(w.last) == "string" and type(w.npc) == "string" and type(w.at) == "number" and os.time() - w.at < 2700
        and CONFIG.Quest.BossFill and (mode == "Auto" or mode == "Current")
    local list = ok and Quest.active() or {}
    if #list > 0 and not Quest.inActive(w.boss, w.npc) and not Quest.inActive(w.last, w.lastNpc) then ok = false end -- voce pegou outra no meio
    if ok then ok = Boss.yours(w, list) end
    if ok then return p.swap end
    p.swap = nil
    markDirty()
    return nil
end

-- Voce mudou de missao no meio da espera: false larga a troca, e o hub segue a rastreada. A que voce so pegou no NPC, sem rastrear, passa a ser a
-- "ultima missao" (MEDIDO na v29: pegar uma nao muda a rastreada). O hub so pega a do boss e a ultima, entao qualquer outra e sua.
function Boss.yours(w, list)
    local function ours(id)
        return Logic.sameQuest(w.boss, id) or Logic.sameQuest(w.last, id)
    end
    local track, mark = LocalPlayer:GetAttribute("CurrentQuest"), Quest.marker()
    local new = w.picked and os.clock() - Boss.pickedAt < 6 and Logic.sameQuest(w.picked, track) -- a que ele acabou de pegar ja veio rastreada
    if not new and mark and mark.active then track, new = mark.name, true end
    if type(track) == "string" and track ~= "" and (new or track ~= w.track and not ours(track)) then
        notify("Você mudou de missão: seguindo " .. track .. ".")
        return false
    end
    local hasBoss, hasLast = Quest.inActive(w.boss, w.npc) ~= nil, Quest.inActive(w.last, w.lastNpc) ~= nil
    if w.both and hasLast and not hasBoss then -- as duas cabiam e a do boss saiu sem o hub mexer
        notify("A missão de " .. w.boss .. " foi largada: fico só na atual.")
        return false
    end
    w.both = hasBoss and hasLast or nil
    w.known = type(w.known) == "table" and w.known or {}
    for _, a in ipairs(list) do
        if type(a) == "table" and type(a.Id) == "string" and a.Id ~= "" and not ours(a.Id) and not table.find(w.known, a.Id) then
            table.insert(w.known, a.Id)
            local goal, p = tonumber(a.Goal) or 1, Store.place()
            if goal > 1 and (a.Step == nil or a.Step == "") and not Boss.known(a.Id) then
                notify("Você pegou " .. a.Id .. ": faço essa enquanto o boss não nasce.")
                for _, id in ipairs(Boss.activeIds()) do if not table.find(w.known, id) then table.insert(w.known, id) end end -- a anterior nao volta a contar como nova
                w.last, w.lastNpc, w.need, w.kills = a.Id, type(a.Npc) == "string" and a.Npc ~= "" and a.Npc or Boss.npcOf(a.Id), goal, 0
                p.lastMob, p.lastMax = w.last, goal
                w.both, w.picked, Boss.pickedAt = nil, a.Id, os.clock()
                p.swap = table.clone(w) -- outra tabela: o que o hub fazia para a anterior para na hora
                Boss.swapTo(p.swap, "do")
                return true
            else
                notify("Para eu ir em " .. a.Id .. ", ligue o Rastrear dela no jogo.")
            end
        end
    end
    return true
end

function Boss.swapTo(w, phase)
    w.phase, w.tries, w.looks, w.till, w.seen, w.at = phase, 0, 0, nil, nil, os.time()
    markDirty()
end

function Boss.swapStop(w, why)
    Store.place().swap, Boss.swapEnd = nil, os.clock()
    markDirty()
    if why then
        Boss.noTake, Boss.takeNote = os.clock() + 600, why
        State.hint = why
    end
end

function Boss.activeText()
    local out = {}
    for _, a in ipairs(Quest.active() or {}) do
        if type(a) == "table" then table.insert(out, ("%s %s/%s"):format(tostring(a.Id), tostring(a.Progress), tostring(a.Goal))) end
    end
    return Quest.active() and (#out > 0 and table.concat(out, ", ") or "nenhuma") or "nao deu para ler"
end

function Boss.swapStep(root, w)
    Boss.waitAt = os.clock()
    local mode = State.mode()
    local function on()
        Boss.waitAt = os.clock()
        return Farm.alive() and State.mode() == mode and CONFIG.Quest.BossFill and Store.place().swap == w
    end
    local targets = { w.boss }
    for _, form in ipairs(Boss.forms(w.boss)) do table.insert(targets, form) end -- o Elf Leader vivo tambem vale: ele vira o King
    local place = Boss.place(w.boss) or Boss.place(Boss.first(w.boss))
    local seen, goBack = Boss.sight(targets), nil
    local function due() -- o relogio do jogo diz que ele nasce quando eu chegar la; com folga para montar e para o ultimo trecho
        local secs, _, _, r = Boss.clock(targets), World.character()
        return secs ~= nil and place ~= nil and r ~= nil and secs <= Move.eta(flatDist(r.Position, place)) + 8 and secs or nil
    end
    local function travel() return on() and Boss.sight(targets) == nil and due() == nil end
    local soon = due()
    if (seen or soon) and w.phase ~= "back" then
        Boss.backs = (Boss.backs or 0) + 1
        Boss.backLog = seen and ("%s, pelo %s, a %d studs"):format(seen.name, seen.by, seen.dist) or ("pelo relogio, faltando %d s"):format(soon)
        Boss.due = soon and os.clock() + soon or -99
        Boss.swapTo(w, "back")
        return
    end
    local timer = Boss.clock(targets)
    local function near(names) -- o mais perto e isolado que nao seja boss
        local list = {}
        for _, m in ipairs(World.mobs(names, root.Position, math.huge)) do if not World.isBoss(m.model) then table.insert(list, m) end end
        return World.calm(list)
    end
    -- Vai ate o NPC e pega a missao. Devolve true, ou nil e o motivo quando desistiu.
    local function take(mob, npc, spot, count)
        local go = goBack or travel
        local have = Quest.inActive(mob, npc)
        if have and have.cur < have.max then return true end
        local g = World.giver(npc, true)
        if not g then
            if spot and flatDist(root.Position, spot) > 60 then
                State.status = "Procurando " .. npc
                Move.to(spot + Vector3.new(0, 20, 0), 15, go)
                return nil
            end
            w.looks = (w.looks or 0) + 1
            if w.looks <= 8 then -- acabou de chegar: o NPC e a placa dele ainda podem estar carregando
                State.status = "Procurando " .. npc
                World.readRoute()
                Move.stay()
                Farm.wait(1)
                return nil
            end
            return nil, ("Não achei o NPC %s. Passe perto dele uma vez que eu gravo o lugar."):format(npc)
        end
        State.status = "Indo até " .. npc
        if flatDist(root.Position, g.pos) > 30 and not Move.to(g.pos, 7, go) and not go() then return nil end
        w.tries = (w.tries or 0) + 1
        local ok, err, soft = Quest.accept({ model = npc, giver = npc, mobs = { mob }, id = mob, boss = count == 1 }, on)
        if not on() then return nil end
        if soft and Quest.again(npc, soft, 600) < 600 then w.tries -= 1 end -- morreu ou havia menu por cima: nao foi o NPC que recusou
        if not ok then task.wait(1) end -- ActiveQuests pode demorar a mudar
        local got = Quest.inActive(mob, npc)
        if got or ok and Quest.active() == nil then
            local fresh = World.giver(npc, true)
            if fresh and fresh.prompt then Store.remember("givers", npc, fresh.pos) end
            return true
        end
        if w.tries >= 3 then return nil, (err or npc .. " não deu a missão") .. (State.lastChoice and (" (última opção: %s)"):format(State.lastChoice) or "") .. "." end
        Farm.wait(2)
        return nil
    end
    local text = (" (enquanto %s não nasce)"):format(w.boss)
    if w.phase == "take" then
        State.hint = ("%s não está vivo. Vou pegar a sua última missão, %s, e volto quando ele aparecer vivo."):format(w.boss, w.last)
        local mob, entry = near({ w.last }), Quest.entryOf(w.last)
        w.lastNpc = entry and entry.model or w.lastNpc -- a placa dele, quando carrega, diz o nome certo
        local ok, why = take(w.last, w.lastNpc, mob and mob.root.Position or Store.position("mobs", w.last), w.need)
        if ok then
            task.wait(1)
            Boss.takes = (Boss.takes or 0) + 1
            Boss.takeLog = ("depois de pegar %s, ActiveQuests: %s"):format(w.last, Boss.activeText())
            w.kills = 0
            Boss.swapTo(w, "do")
        elseif why then
            Boss.takeLog = ("nao pegou %s: %s ActiveQuests: %s"):format(w.last, why, Boss.activeText())
            Boss.swapStop(w, why)
        end
        return
    end
    if w.phase == "do" then
        local a, q = Quest.inActive(w.last, w.lastNpc), State.quest
        if a then w.seen = true end
        w.till = w.till or os.clock() + 300
        if (Park.bad[w.last] or 0) > os.clock() then
            Boss.swapStop(w, ("%s te matou ou não tomou dano há pouco: por enquanto espero na arena."):format(w.last))
            return
        end
        if a and a.cur >= a.max or not a and (w.seen and Quest.active() ~= nil or Quest.active() == nil and (q and q.done or w.kills >= w.need)) then
            Boss.swaps = (Boss.swaps or 0) + 1
            Boss.swapTo(w, CONFIG.Quest.AutoRepeat and "again" or "take")
            return
        elseif os.clock() > w.till then -- cinco minutos sem nenhum abate: comeca de novo pelo NPC
            Boss.swapTo(w, "take")
            return
        end
        local hint = ("Missão de %s: %s. Fico nela até %s nascer%s."):format(w.last, a and ("%d de %d"):format(a.cur, a.max) or ("%d mortos"):format(w.kills), w.boss,
            timer and (" (%s)"):format(Logic.formatTime(timer)) or "")
        local mob = near({ w.last })
        if mob then
            local pos = mob.root.Position
            if mob.dist > 60 then
                State.status, State.hint = "Indo até " .. w.last .. text, hint
                Move.to(pos, 20, travel)
                return
            end
            if Park.kill(mob, on, false, text, hint) then -- comecou a luta: termina, mesmo que o boss nasca
                w.kills, w.till, w.at = w.kills + 1, os.clock() + 300, os.time()
                Boss.filled += 1
                Store.remember("mobs", w.last, pos)
            end
            return
        end
        local camp = Store.position("mobs", w.last)
        State.status, State.hint = "Esperando nascer: " .. w.last .. text, hint
        if camp and flatDist(root.Position, camp) > 60 then Move.to(camp + Vector3.new(0, 20, 0), 10, travel)
        elseif not Farm.fightBack(root) then Move.stay(); Farm.wait(0.5) end
        return
    end
    if w.phase == "again" then -- o aviso do jogo tem o botao de repetir; se ele nao aparecer ou nao pegar, vai no NPC
        w.till = w.till or os.clock() + 8
        local a = Quest.inActive(w.last, w.lastNpc)
        State.status, State.hint = "Repetindo a missão de " .. w.last, ("%s ainda não apareceu vivo."):format(w.boss)
        if a and a.cur < a.max then
            Boss.repeats, w.kills = (Boss.repeats or 0) + 1, 0
            Boss.swapTo(w, "do")
        elseif os.clock() > w.till then
            Boss.swapTo(w, "take")
        else
            Screen.scan(true)
            local btn = os.clock() - (Boss.repeatAt or -99) > 1.5 and w.till - os.clock() < 6 and Quest.pickWord(Screen.choices(), Quest.REPEAT)
            if btn then
                Boss.repeatAt = os.clock()
                Input.choose(btn)
                if Quest.active() == nil then Farm.wait(1); w.kills = 0; Boss.swapTo(w, "do") end
            end
            Farm.wait(0.3)
        end
        return
    end
    State.hint = seen and ("%s está vivo. Voltando para ele."):format(seen.name) or ("Voltando para chegar junto com %s."):format(w.boss)
    local function coming() return Boss.sight(targets) ~= nil or os.clock() < Boss.due + 15 end
    if coming() then
        w.lostAt = nil
    elseif place and flatDist(root.Position, place) > 600 then -- mataram ele antes de eu chegar
        w.lostAt = w.lostAt or os.clock()
        if os.clock() - w.lostAt > 5 then w.lostAt = nil; Boss.swapTo(w, "take"); return end
    end
    local function back() -- na volta, para no meio se ele sumir
        if not on() then return false end
        if coming() then w.lostAt = nil else w.lostAt = w.lostAt or os.clock() end
        local _, _, r = World.character()
        return w.lostAt == nil or os.clock() - w.lostAt < 6 or r ~= nil and place ~= nil and flatDist(r.Position, place) <= 600
    end
    if not Quest.inActive(w.boss, w.npc) and Quest.active() ~= nil then
        goBack = back
        local ok, why = take(w.boss, w.npc, place, 1)
        if ok then
            Boss.retakes = (Boss.retakes or 0) + 1
            Boss.takeLog = (Boss.takeLog or "") .. (" | na volta pegou %s de novo: %s"):format(w.boss, Boss.activeText())
        elseif why then
            Boss.takeLog = (Boss.takeLog or "") .. (" | na volta nao pegou %s: %s"):format(w.boss, why)
            notify("Não consegui pegar de novo a missão de " .. w.boss .. ".")
            Boss.swapStop(w, why)
        end
        if not ok then return end
    end
    if place and flatDist(root.Position, place) > 300 then
        State.status = "Voltando para " .. w.boss
        Move.to(place + Vector3.new(0, 30, 0), 40, back)
        return
    end
    State.quest = nil -- a tela diz a do boss de novo
    Boss.swapStop(w)
end

-- Boss que nao aparece vivo, na missao dele ou no modo Boss: faz a ultima missao comum ate ele aparecer. on: o motivo de esperar por ele continua
-- valendo. Na missao dele, pega a anterior com o NPC (Boss.swapStep); se o NPC nao der, ou no modo Boss, so mata os mobs dela.
function Boss.wait(root, name, targets, on)
    local state, b, seen = Boss.state(name), Boss.any(targets), Boss.sight(targets)
    local respawning = string.find(state, "renasce", 1, true) ~= nil
    local first = Boss.first(name)
    local place, info = Boss.place(name) or Boss.place(first), Boss.info(first)
    local turning = not b and Boss.turning(name) and (not place or flatDist(root.Position, place) < 600)
    local why = nil
    local function alive() return Farm.alive() and on() and Boss.sight(targets) == nil end
    if seen and seen.by == "painel" and place and flatDist(root.Position, place) < 300 then -- o painel diz vivo e aqui nao tem ninguem
        Boss.panelAt = Boss.panelAt or os.clock()
        if os.clock() - Boss.panelAt > 6 then Boss.panelBad, Boss.panelAt = os.clock() + 120, nil end
    else
        Boss.panelAt = nil
    end
    if CONFIG.Quest.BossFill and place and not b and not turning and not seen then
        Boss.waitAt = os.clock()
        local last, need = Boss.previous(name)
        local clock = Boss.clock(targets)
        local spot = clock and last and Store.position("mobs", last)
        if clock and flatDist(root.Position, place) < 600 and clock <= (spot and Move.eta(flatDist(spot, place)) * 2 or 10) then
            State.status = ("%s nasce em %d s"):format(first, clock)
            State.hint = "Não dá tempo de ir na última missão e voltar."
            local goal = place + Vector3.new(0, 30, 0)
            if (root.Position - goal).Magnitude > 12 then Move.to(goal, 5, alive) else Move.stay(); Farm.wait(0.3) end
            return
        end
        if last and State.mode() ~= "Boss" and os.clock() >= Boss.noTake and (Park.bad[last] or 0) <= os.clock() then
            if os.clock() - State.repeatAt < 4 then -- acabou de apertar Repetir: a do boss precisa voltar antes de sair
                State.status = "Esperando " .. name .. " nascer"
                Move.stay()
                Farm.wait(0.3)
                return
            end
            local a = Quest.inActive(name)
            local npc = a and a.npc or Boss.npcOf(name)
            local g = World.giver(npc)
            if g and g.prompt then Store.remember("givers", npc, g.pos) end
            Store.place().swap = { boss = name, npc = npc, last = last, lastNpc = Boss.npcOf(last), need = need, phase = "take", at = os.time(), kills = 0,
                known = Boss.activeIds(), track = LocalPlayer:GetAttribute("CurrentQuest") }
            markDirty()
            return
        end
        local mob
        for _, m in ipairs(last and World.mobs({ last }, root.Position, math.huge) or {}) do
            if not World.isBoss(m.model) then mob = m; break end
        end
        local camp = mob and mob.root.Position or last and Store.position("mobs", last)
        local function going() Boss.waitAt = os.clock(); return alive() end
        local function fighting() Boss.waitAt = os.clock(); return Farm.alive() and on() end -- termina a luta mesmo que ele nasca
        if not last then
            why = "Ainda não sei qual foi a sua última missão antes desta. Faça uma missão comum com o hub ligado, que na próxima espera eu vou nela."
        elseif (Park.bad[last] or 0) > os.clock() then
            why = ("%s te matou ou não tomou dano há pouco: por enquanto espero aqui."):format(last)
        elseif not camp then
            why = ("A sua última missão foi a de %s, mas não vi nenhum no mapa."):format(last)
        else
            local dist = (camp - root.Position).Magnitude
            State.status = (dist > 60 and "Indo até " or "Esperando nascer: ") .. last .. " (esperando " .. name .. ")"
            State.hint = ("%s não está vivo. Fico em %s, da sua última missão, e volto quando ele aparecer vivo."):format(name, last)
            if dist > 60 then
                Move.to(camp + Vector3.new(0, mob and 0 or 20, 0), mob and 20 or 10, going)
            elseif mob then
                if Park.kill(mob, fighting, false, " (esperando " .. name .. ")", State.hint) then
                    Boss.filled += 1
                    Store.remember("mobs", last, camp)
                end
            elseif not Farm.fightBack(root) then
                Move.stay()
                Farm.wait(0.5)
            end
            return
        end
    end
    State.status = b and b.name .. " não perde vida agora" or turning and "Esperando " .. first .. " virar " .. name
        or respawning and name .. " " .. state or "Esperando " .. name .. " nascer"
    State.hint = b and "Ele pode estar numa fase protegida. Tento de novo em alguns segundos."
        or turning and "Fico na arena até ele aparecer."
        or not place and ("Ainda não sei onde %s nasce. Vou até ele assim que aparecer no mapa."):format(name)
        or why or info and info.every and ("Segundo a wiki, ele nasce a cada %d minutos em cada servidor."):format(info.every / 60) or nil
    local goal = place and place + Vector3.new(0, 30, 0)
    if goal and (root.Position - goal).Magnitude > 12 then
        Move.to(goal, 5, function() return Farm.alive() and on() and (Boss.sight(targets) or {}).by ~= "mapa" end)
        return
    end
    if not place and Farm.fightBack(root) then return end
    Move.stay()
    Farm.wait(0.3)
end

------------------------------------------------------------------------------------------------
-- World boss: vai no que estiver vivo, mata, abre o bau e segue para o proximo. Os drops vem do painel de cada boss, no proprio jogo.
------------------------------------------------------------------------------------------------
-- WORLD: quem conta como world boss antes de o hub medir. MEDIDO nos relatorios do Pedro, pelo tempo no painel: Galebound Archon 20:43, Shadow
-- Lord 18:11, Elf Leader 14:45, Demon Bone Boss 06:36 e Valil 04:28; os bosses comuns voltam em menos de 1 minuto. Os outros Archons entram por serem
-- do mesmo grupo na wiki grimoires-era.wiki/bosses (24/12/2026) ou pelo nome. Boss com contagem acima de SLOW segundos entra sozinho.
-- WIKI: drops que a mesma pagina da, so para quando o painel ainda nao foi lido. A forma que dropa e a corrompida, o Hollow King.
local Hunt = { SLOW = 90, rows = {}, rest = {}, bad = {}, kills = {}, log = {}, long = {}, stats = {}, tries = {}, readAt = -99, scanAt = -math.huge,
    WORLD = { "Elf Leader", "Galebound Archon", "Stormbound Archon", "Tidebound Archon", "Emberbound Archon", "Stonebound Archon", "Shadow Lord", "Valil", "Demon Bone Boss" },
    WIKI = { ["Elf Leader"] = { "Dungeon Key", "Relic" } } }

-- Sem a mochila lida, quanto um item tem que dar para o boss ja vir marcado. Escolha do hub, a partir dos drops do relatorio da v41.
Hunt.POWER = { Damage = 4, MagicDamage = 4, SkillDamage = 2, Magic = 50, CritDamage = 4, CritChance = 4 }
Hunt.LABEL = { Damage = "dano", Magic = "magia", Strength = "força", SkillDamage = "dano de skill", MagicDamage = "dano mágico", DamageMultiplier = "multiplicador de dano",
    FlatDamage = "dano fixo", CritDamage = "dano crítico", CritChance = "chance crítica" }
-- Atributos que so desempatam quando o dano e o do ataque ficam iguais.
Hunt.MINOR = { "SkillDamage", "MagicDamage", "DamageMultiplier", "FlatDamage", "CritDamage", "CritChance" }
-- Atributos soltos, da tabela de roupas. MEDIDO na v41.
Hunt.LOOSE = { "Damage", "Magic", "SkillDamage", "Strength", "Health", "Mana", "LifeSteal", "HealthRegen", "ManaRegen", "Defense", "Agility" }

-- O atributo do ataque do hub: o grimorio (slot 2) usa Magic; a arma (slot 1), o que o jogo diz em WeaponStat.
function Hunt.main()
    local weapon = LocalPlayer:GetAttribute("WeaponStat")
    return CONFIG.Combat.Slot == "1" and (type(weapon) == "string" and weapon ~= "" and weapon or "Strength") or "Magic"
end

-- Junta o que as tabelas dizem do item: cada atributo (nums), o espaco em que se veste (slot) e um resumo para o relatorio (text).
function Hunt.weigh(st, item)
    local stats, loose, info = {}, {}, {}
    for f in pairs(st.has) do
        local path, value = string.match(f, "^(.-)=(.*)$")
        local name, n = string.match(path or "", "^Stats%.([^%.]+)$"), tonumber(value)
        if name and n and n ~= 0 then stats[name] = n
        elseif n and n ~= 0 and table.find(Hunt.LOOSE, path) then loose[path] = n
        elseif path == "Rarity" or path == "Type" or path == "AccessoryType" then info[path] = value end
    end
    local function line(nums)
        local out = {}
        for name, n in pairs(nums) do if name ~= "PvpDamage" then table.insert(out, name .. "=" .. tostring(n)) end end
        table.sort(out)
        return table.concat(out, " ")
    end
    local real = next(stats) ~= nil
    st.nums = real and stats or loose
    st.other = real and next(loose) and line(loose) or nil
    st.rarity = info.Rarity
    st.material = info.Type == "Material" or st.has["NonEquippable=true"] == true
    st.slot = info.AccessoryType or info.Type == "Weapon" and "Weapon" or nil
    if not st.slot and next(st.nums) and not st.material then -- so na tabela de roupas, que nao diz o espaco: vale a ultima palavra do nome (Logic.key tira o plural)
        local last = string.match(Logic.key(item), "(%S+)$")
        st.slot = last == "pant" and "Pants" or (last == "shirt" or last == "vest" or last == "coat") and "Shirt" or "sem espaço nas tabelas"
    end
    st.text = Logic.trim(string.sub((st.slot or info.Type or "") .. " " .. (next(st.nums) and line(st.nums) or info.Rarity or ""), 1, 170))
end

-- A mochila. MEDIDO na v43: { Item = "Health Potion", Amount = 999, HotbarSlot = 4 }; o equipado tem uma marca com "equip" no nome. nil: nao deu para ler.
function Hunt.bag()
    local raw = LocalPlayer:GetAttribute("Inventory")
    if raw == Hunt.bagRaw then return Hunt.items, Hunt.sample end
    Hunt.bagRaw, Hunt.items, Hunt.sample, Hunt.worn = raw, nil, nil, nil
    local list = Logic.unpack(raw or "")
    if type(list) ~= "table" then return nil end
    local items = {}
    for k, v in pairs(list) do
        local it = { n = 1, more = {} }
        if type(v) == "table" then
            for _, f in ipairs({ "Item", "Name", "ItemName", "Id", "DisplayName" }) do it.name = it.name or type(v[f]) == "string" and v[f] ~= "" and v[f] or nil end
            for f, x in pairs(v) do
                local field = tostring(f)
                if f == "HotbarSlot" then it.slot = tonumber(x) end
                if f == "Amount" then it.n = x
                elseif string.find(string.lower(field), "equip", 1, true) and not string.find(string.lower(field), "vanity", 1, true) and x ~= false and x ~= "" and x ~= 0 then it.on, it.flag = true, field .. "=" .. tostring(x)
                elseif x ~= it.name and x ~= false and x ~= "" then table.insert(it.more, field .. "=" .. (type(x) == "table" and Logic.dump(x, 2, 60) or string.sub(tostring(x), 1, 40))) end
            end
            table.sort(it.more)
            if it.on or not Hunt.sample then Hunt.sample = v end
        elseif type(k) == "string" then
            it.n = v
        end
        it.name = it.name or type(k) == "string" and k or "(sem nome)"
        it.on = it.on or it.name == LocalPlayer:GetAttribute("EquippedWeapon")
        table.insert(items, it)
    end
    Hunt.items = items
    return items, Hunt.sample
end

-- O que o jogador usa e o que tem, por espaco: { Hat = { on = { maior de cada atributo }, names, own = { itens } } }. nil: mochila ou itens ainda nao lidos.
function Hunt.gear()
    local items = Hunt.bag()
    if not items then return nil end
    if Hunt.worn then return Hunt.worn end
    local out = {}
    for _, it in ipairs(items) do
        local st = Hunt.stats[Logic.key(it.name)]
        if not st and it.on and (Hunt.scanning or not Hunt.scanned) then return nil end
        if st and st.slot and not st.material then
            local s = out[st.slot] or { on = {}, names = {}, own = {} }
            out[st.slot] = s
            table.insert(s.own, st)
            if it.on then
                table.insert(s.names, it.name)
                for name, n in pairs(st.nums) do s.on[name] = math.max(s.on[name] or n, n) end -- duas pecas marcadas no mesmo espaco: vale o maior das duas
            end
        end
    end
    Hunt.worn = out
    return out
end

-- Este item seria uma melhora? "melhor", "troca" (ganha de um lado e perde do outro) ou nil, e a explicacao. Nao ha nota unica: quanto Magic vale perto de Damage nao
-- foi medido, entao melhor e ganhar em um dos dois sem perder no outro; com os dois iguais, os de desempate decidem do mesmo jeito.
function Hunt.judge(item)
    local st = Hunt.stats[Logic.key(item)]
    if not st or not st.nums or not st.slot or st.material then return nil end
    local gear, up, down = Hunt.gear(), {}, {}
    if not gear then
        local gives = {}
        for name, min in pairs(Hunt.POWER) do if (st.nums[name] or 0) >= min then table.insert(gives, ("%s %s"):format(Hunt.LABEL[name], tostring(st.nums[name]))) end end
        table.sort(gives)
        if Hunt.bag() or #gives == 0 then return nil end -- a mochila deu para ler: falta so achar os itens nas tabelas
        return "melhor", table.concat(gives, " e ")
    end
    local s, main = gear[st.slot] or { on = {}, own = {} }, Hunt.main()
    local function weigh(names)
        for _, name in ipairs(names) do
            local new, old = st.nums[name] or 0, s.on[name] or 0
            if new ~= old then table.insert(new > old and up or down, ("%s de %s para %s"):format(Hunt.LABEL[name] or name, tostring(old), tostring(new))) end
        end
    end
    weigh({ main, "Damage" })
    if #up == 0 and #down == 0 then weigh(Hunt.MINOR) end
    if #up == 0 then return nil end
    for _, own in ipairs(s.own) do -- ja tem um igual ou melhor guardado
        local covers = (own.nums[main] or 0) >= (st.nums[main] or 0) and (own.nums.Damage or 0) >= (st.nums.Damage or 0)
        for _, name in ipairs(Hunt.MINOR) do covers = covers and (own.nums[name] or 0) >= (st.nums[name] or 0) end
        if covers then return nil end
    end
    if #down == 0 then return "melhor", table.concat(up, " e ", 1, math.min(#up, 2)) end
    return "troca", "troca: " .. table.concat(up, " e ", 1, math.min(#up, 2)) .. ", mas " .. table.concat(down, " e ", 1, math.min(#down, 2))
end

-- Por que um drop e util: a chave da Mana Dungeon, ou algo melhor do que o jogador usa. O segundo valor explica a troca, que aparece na lista mas nao marca o boss.
function Hunt.useful(item)
    if Logic.hasWords(item, "Dungeon Key") then return "abre a Mana Dungeon" end
    local verdict, text = Hunt.judge(item)
    return verdict == "melhor" and text or nil, verdict == "troca" and text or nil
end

-- Campos dos itens nas tabelas que o jogo ja carregou. O formato delas nao foi medido: acha pelo nome do item e guarda todos os campos simples.
function Hunt.scanItems(names)
    local want, seen, count = {}, {}, 0
    for _, n in ipairs(names) do want[Logic.key(n)] = n end
    local function fields(t, out, prefix, level)
        for k, v in pairs(t) do
            local kind = type(v)
            if kind == "number" or kind == "boolean" or kind == "string" and v ~= "" then table.insert(out, prefix .. tostring(k) .. "=" .. string.sub(tostring(v), 1, 60))
            elseif kind == "table" and level < 3 and #out < 60 then fields(v, out, prefix .. tostring(k) .. ".", level + 1) end
        end
        return out
    end
    local function walk(t, level)
        if seen[t] or level > 6 then return end
        seen[t] = true
        for k, v in pairs(t) do
            count += 1
            if count % 3000 == 0 then task.wait() end
            if type(v) == "table" then
                local name = rawget(v, "Name")
                local key = type(k) == "string" and want[Logic.key(k)] and Logic.key(k) or type(name) == "string" and want[Logic.key(name)] and Logic.key(name)
                if key then
                    local st = Hunt.stats[key] or { has = {} } -- o mesmo item pode estar em mais de uma tabela
                    Hunt.stats[key] = st
                    for _, f in ipairs(fields(v, {}, "", 1)) do st.has[f] = true end
                    Hunt.weigh(st, want[key])
                end
                walk(v, level + 1)
            end
        end
    end
    local ok, list = pcall(function() return getloadedmodules() end)
    for _, m in ipairs(ok and type(list) == "table" and list or {}) do
        local n = string.lower(m.Name)
        for _, w in ipairs({ "item", "weapon", "accessor", "armor", "equip", "gear", "drop", "loot", "relic", "boss" }) do
            if string.find(n, w, 1, true) then
                local loaded, value = pcall(require, m)
                if loaded and type(value) == "table" then walk(value, 1) end
                break
            end
        end
    end
end

function Hunt.isWorld(name)
    if Store.place().slow[name] then return true end
    for _, w in ipairs(Hunt.WORLD) do if Logic.hasWords(name, w) then return true end end
    return false
end

-- Drops que o painel mostra. MEDIDO: Workspace.BossIndicators.Elf Leader.Boss.Frame.Drops tem um Frame por item, com o nome dele ("Dungeon Key").
function Hunt.drops(panel)
    local folder, items, says = panel:FindFirstChild("Drops", true), {}, {}
    for _, f in ipairs(folder and folder:GetChildren() or {}) do
        if f:IsA("GuiObject") and f.Visible then
            local name, texts = f.Name, {}
            for _, t in ipairs(f:GetDescendants()) do if t:IsA("TextLabel") and t.Text ~= "" then table.insert(texts, t.Text) end end
            if f:IsA("TextLabel") and f.Text ~= "" then table.insert(texts, f.Text) end
            local generic = string.find(string.lower(name), "^frame%d*$") or string.find(string.lower(name), "^item%d*$") or string.find(string.lower(name), "^drop%d*$") or tonumber(name)
            if generic then
                name = nil
                for _, t in ipairs(texts) do if not name and string.find(t, "%a%a%a") then name = Logic.trim(t) end end
            end
            if name and not table.find(items, name) then
                table.insert(items, name)
                if #texts > 0 then says[name] = string.sub(table.concat(texts, " "), 1, 40) end
            end
        end
    end
    return items, says
end

-- Atualiza a lista a partir dos paineis: quem esta vivo, quanto falta e o que dropa.
function Hunt.read()
    if os.clock() - Hunt.readAt < 1 then return Hunt.rows end
    Hunt.readAt = os.clock()
    local place, unknown, list = Store.place(), {}, {}
    local found = {}
    local function want(item) -- tres buscas por nome bastam: o modulo dele pode carregar depois
        if Hunt.stats[Logic.key(item)] == nil and (Hunt.tries[item] or 0) < 3 and not table.find(unknown, item) then table.insert(unknown, item) end
    end
    for _, it in ipairs(Hunt.bag() or {}) do want(it.name) end
    for _, p in ipairs(Boss.panels()) do
        found[p.name] = p
        if p.secs and p.secs > Hunt.SLOW and not place.slow[p.name] then place.slow[p.name] = true; markDirty() end
    end
    local names = {}
    local function add(name) if not table.find(names, name) then table.insert(names, name) end end
    for name in pairs(found) do if Hunt.isWorld(name) then add(name) end end
    for name in pairs(place.slow) do if type(name) == "string" then add(name) end end
    for _, w in ipairs(Hunt.WORLD) do
        local known = false
        for _, n in ipairs(names) do known = known or Logic.hasWords(n, w) end
        if not known then add(w) end
    end
    for _, name in ipairs(names) do
        local r, p = Hunt.rows[name] or { name = name, dropAt = -99 }, found[name]
        Hunt.rows[name] = r
        r.seen, r.up, r.secs, r.at = p ~= nil, p and p.up, p and p.secs, os.clock()
        r.pos, r.title = p and p.pos or r.pos, p and p.title or r.title
        if p and os.clock() - r.dropAt > 20 then
            r.dropAt = os.clock()
            local items, says = Hunt.drops(p.inst)
            if #items > 0 then
                r.says = says
                if table.concat(items, "|") ~= table.concat(place.drops[name] or {}, "|") then place.drops[name] = items; markDirty() end
            end
        end
        r.from = place.drops[name] and "jogo" or "wiki"
        r.items = place.drops[name] or Hunt.WIKI[name] or {}
        r.why, r.show = {}, {}
        for _, item in ipairs(r.items) do
            local why, swap = Hunt.useful(item)
            local label = r.says and string.match(r.says[item] or "", "^[%d%.]+%%.+") or item -- MEDIDO: "1% Rose", "3% Torn Grimoire (Blade)"
            if why then
                table.insert(r.why, item .. ": " .. why)
                table.insert(r.show, #r.why, label .. " (" .. why .. ")") -- os uteis primeiro
            else
                table.insert(r.show, label .. (swap and " (" .. swap .. ")" or ""))
            end
            want(item)
        end
        r.on = CONFIG.Farm.World[name]
        if r.on == nil then r.on = #r.why > 0 end
        table.insert(list, r)
    end
    table.sort(list, function(a, b)
        if (#a.why > 0) ~= (#b.why > 0) then return #a.why > 0 end
        return a.name < b.name
    end)
    Hunt.list = list
    if #unknown > 0 and not Hunt.scanning and os.clock() - Hunt.scanAt > 60 then
        Hunt.scanning, Hunt.scanAt = true, os.clock()
        for _, item in ipairs(unknown) do Hunt.tries[item] = (Hunt.tries[item] or 0) + 1 end
        task.spawn(function()
            local ok, err = pcall(Hunt.scanItems, unknown)
            Hunt.scanning, Hunt.scanned, Hunt.worn = nil, true, nil
            if not ok then State.fault("itens do jogo", err) end
        end)
    end
    return Hunt.rows
end

function Hunt.toggle(name)
    local r = Hunt.rows[name]
    CONFIG.Farm.World[name] = not (r and r.on)
    if r then r.on = CONFIG.Farm.World[name] end
    Hunt.rest[name], Hunt.bad[name] = nil, nil
    markDirty()
end

-- Nomes com que ele aparece no mapa: o do painel, o do titulo ("Valil, The Beast is alive!"), os que o hub ja viu e a outra forma dele.
function Hunt.targets(r)
    local list = { r.name }
    local function add(n) if n and not table.find(list, n) then table.insert(list, n) end end
    add(r.title)
    for seen in pairs(Store.place().bosses) do if type(seen) == "string" and Logic.hasWords(seen, r.name) then add(seen) end end
    for _, form in ipairs(Boss.forms(r.name, true)) do add(form) end
    return list
end

-- Uma forma dele acabou de cair e a outra ainda nao apareceu.
function Hunt.turning(r)
    local turning, later = false, false
    for _, form in ipairs(Boss.forms(r.name, true)) do
        turning = turning or Boss.turning(form)
        later = later or (Boss.goneAt[Logic.key(form)] or -99) > (Boss.goneAt[Logic.key(Boss.first(form))] or -99)
    end
    return turning and not later
end

-- Larga o boss por um tempo. O motivo fica na tela enquanto ele estiver vivo. hum: se a vida dele cair antes disso, volta na hora.
Hunt.DRY, Hunt.AWAY = 150, 120 -- segundos sem ele perder vida nenhuma ate largar; segundos longe
function Hunt.pause(r, seconds, why, hum)
    Hunt.rest[r.name], r.skip, r.watch = os.clock() + seconds, why, hum and { hum = hum, hp = hum.Health } or nil
end
function Hunt.paused(r)
    local left = math.max(Hunt.rest[r.name] or -99, Hunt.bad[r.name] or -99) - os.clock()
    return r.on and r.up and r.skip and left > 0 and left or nil
end

-- Por que um marcado esta vivo e o hub esta em outra coisa; nil se nao ha nenhum assim.
function Hunt.waiting()
    for _, r in ipairs(not Hunt.cur and Hunt.list or {}) do
        local left = Hunt.paused(r)
        if left then return ("%s está vivo, mas %s. Volto nele em %s"):format(r.name, r.skip, Logic.formatTime(left)) end
    end
    return nil
end

function Hunt.left(r) return r.secs and math.max(0, r.secs - (os.clock() - r.at)) end
function Hunt.spot(r)
    for _, n in ipairs(Hunt.targets(r)) do
        local pos = Store.position("mobs", n)
        if pos then return pos end
    end
    return r.pos -- NAO medido: se o painel fica em cima de onde ele nasce
end

-- O proximo passo: um boss vivo (o que ja estava em andamento, ou o mais perto), ou o lugar do que nasce logo.
function Hunt.pick(root)
    Hunt.read()
    local now, best, wait = os.clock(), nil, nil
    Hunt.marked = 0
    for _, r in ipairs(Hunt.list) do
        if r.on then
            Hunt.marked += 1
            local seen = r.watch -- os mobs chegam ao cliente mesmo de longe (MEDIDO na v3)
            if seen and seen.hum.Parent and seen.hum.Health > 0 and seen.hum.Health < seen.hp then Hunt.rest[r.name], r.watch = nil, nil elseif seen then seen.hp = seen.hum.Health end
            if (Hunt.rest[r.name] or -99) <= now then
                local targets, mob = Hunt.targets(r), nil
                local mobs = World.mobs(targets, root.Position, math.huge)
                for _, m in ipairs(mobs) do
                    if not mob or m.model:GetAttribute("Boss") == true and mob.model:GetAttribute("Boss") ~= true then mob = m end -- ajudante com o mesmo nome nao conta
                end
                local spot = Hunt.spot(r)
                local dist = mob and mob.dist or spot and (spot - root.Position).Magnitude or 1e6
                local c = { row = r, targets = targets, mob = mob, spot = spot, dist = dist, more = #mobs > 1 }
                c.turning = not mob and dist < 600 and Hunt.turning(r)
                c.up = not mob and not c.turning and r.up == true and spot ~= nil and (Hunt.bad[r.name] or -99) <= now
                if mob and (Park.bad[mob.model.Name] or 0) > now then
                    Hunt.pause(r, Park.bad[mob.model.Name] - now, "te matou duas vezes")
                elseif mob or c.turning or c.up then
                    c.rank = c.turning and -2 or Hunt.cur == r.name and -1 or dist
                    if not best or c.rank < best.rank then best = c end
                elseif spot and Hunt.left(r) and (not wait or Hunt.left(r) < Hunt.left(wait.row)) then
                    wait = c
                end
            end
        end
    end
    if best then return best end
    if wait and (not CONFIG.Farm.WorldFill or Hunt.left(wait.row) <= Move.eta(flatDist(wait.spot, root.Position)) + 25) then return wait end
    return nil
end

function Hunt.fight(w, on)
    local r, m = w.row, w.mob
    local label = m.model.Name
    local function alive() return on() and m.hum.Health > 0 and m.model.Parent ~= nil end
    State.status, State.hint = (m.dist > 60 and "World boss: indo até " or "World boss: lutando com ") .. label, nil
    local ok, size = pcall(function() return m.model:GetExtentsSize() end)
    local within = math.clamp(ok and typeof(size) == "Vector3" and size.Magnitude / 2 or 0, 12, 60) -- boss gigante: encostou no corpo, a luta comeca
    local function near(d)
        local _, _, me = World.character()
        return me ~= nil and (me.Position - m.root.Position).Magnitude <= d
    end
    if m.dist > math.max(25, within) then
        Move.to(m.root.Position, within, function() return alive() and not near(within) end)
        if not alive() then return end
        if not near(120) then Hunt.pause(r, 10, "não consegui chegar nele"); return end
        Broom.leave()
    end
    State.status = "World boss: lutando com " .. label
    Park.fight = { name = label, at = os.clock() }
    local started, pos = os.clock(), m.root.Position
    m.world = true
    local result, sheet = Combat.fight(m, w.more and 40 or Hunt.DRY, on)
    local took = os.clock() - started
    Park.fight.at = os.clock()
    if result == "abate" then
        State.kills += 1
        Hunt.kills[r.name] = (Hunt.kills[r.name] or 0) + 1
        Farm.loot(pos)
    elseif result == "tempo" or result == "imune" then
        if w.more then State.skipMob[m.model] = os.clock() + 60 -- outro com o mesmo nome por perto: pode ser aquele
        else Hunt.pause(r, Hunt.AWAY, sheet and sheet.smashed > 0 and "bati nos cristais e ele não perdeu vida" or "não perdeu vida em " .. Logic.formatTime(Hunt.DRY), m.hum) end
    end
    if result == "abate" and took < 60 or took < 3 then
        table.insert(Hunt.log, ("%s: %s em %d s"):format(label, result, took))
        if #Hunt.log > 10 then table.remove(Hunt.log, 1) end
    else -- estas duram: so a ultima de cada boss, com a ficha
        for i = #Hunt.long, 1, -1 do if Hunt.long[i].name == label then table.remove(Hunt.long, i) end end
        table.insert(Hunt.long, { name = label, text = ("%s: %s em %d s%s"):format(label, result, took, sheet and " | " .. Combat.sheetText(sheet) or "") })
        if #Hunt.long > 4 then table.remove(Hunt.long, 1) end
    end
end

-- Uma volta da caca. Devolve false quando nao ha o que fazer nela e o farm deve seguir com a missao.
function Hunt.step(root)
    if CONFIG.Farm.Mode ~= "World" then State.world, Hunt.cur = nil, nil; return false end
    local w = Hunt.pick(root)
    if not w then
        State.world, Hunt.cur = nil, nil
        if CONFIG.Farm.WorldFill then return false end
        State.status = "Esperando um world boss nascer"
        State.hint = Hunt.marked == 0 and "Nenhum world boss marcado. Marque na aba Boss." or nil
        if not Farm.fightBack(root) then Move.stay(); Farm.wait(0.5) end
        return true
    end
    local r = w.row
    State.world, Hunt.cur = w.targets, r.name
    local function on() return Farm.alive() and CONFIG.Farm.Mode == "World" and r.on end
    if w.mob then Hunt.fight(w, on); return true end
    State.hint = nil
    local goal = w.spot and w.spot + Vector3.new(0, 30, 0)
    if w.turning then
        State.status = "World boss: esperando a outra forma de " .. r.name
    else
        State.status = "World boss: " .. (w.up and "indo até " .. r.name or ("%s nasce em %s"):format(r.name, Logic.formatTime(Hunt.left(r) or 0)))
        if (root.Position - goal).Magnitude > 12 then
            Move.to(goal, 8, function() return on() and (Boss.sight(w.targets) or {}).by ~= "mapa" end)
            return true
        end
        if w.up then -- o painel diz vivo e aqui nao tem ninguem
            State.status = "World boss: procurando " .. r.name .. " aqui"
            r.hereAt = r.hereAt and os.clock() - r.hereAt < 20 and r.hereAt or os.clock()
            if os.clock() - r.hereAt > 8 then
                local list = {}
                for hum in pairs(World.humanoids) do
                    local model = hum.Parent
                    local part = model and model:IsA("Model") and not World.isPlayer(model) and World.rootOf(model)
                    if part and #list < 6 and (part.Position - root.Position).Magnitude < 150 then
                        table.insert(list, ("%s vida %d/%d hostil %s Boss %s"):format(model.Name, hum.Health, hum.MaxHealth, tostring(World.hostile(model)), tostring(model:GetAttribute("Boss"))))
                    end
                end
                table.insert(Hunt.log, ("%s: o painel diz vivo e não achei ele; perto: %s"):format(r.name, #list > 0 and table.concat(list, ", ") or "ninguém"))
                if #Hunt.log > 10 then table.remove(Hunt.log, 1) end
                Hunt.bad[r.name], r.hereAt, r.skip = os.clock() + 120, nil, "não achei ele no lugar que conheço"
            end
        elseif Hunt.left(r) and Hunt.left(r) <= 0 then -- o tempo acabou e ele nao veio
            r.zeroAt = r.zeroAt and os.clock() - r.zeroAt < 60 and r.zeroAt or os.clock()
            if os.clock() - r.zeroAt > 30 then Hunt.rest[r.name], r.zeroAt = os.clock() + 120, nil end
        end
    end
    if not Farm.fightBack(root) then Move.stay(); Farm.wait(0.3) end
    return true
end

-- Uma linha para a tela: quem esta vivo dos marcados, ou o proximo a nascer.
function Hunt.line()
    local up, soon, n = {}, nil, 0
    for _, r in ipairs(Hunt.list or {}) do
        if r.on then
            n += 1
            if r.up then table.insert(up, r.name) elseif Hunt.left(r) and (not soon or Hunt.left(r) < Hunt.left(soon)) then soon = r end
        end
    end
    if n == 0 then return "Nenhum marcado ainda." end
    local why = Hunt.waiting()
    if why then return why end
    if #up > 0 then return "Vivo agora: " .. table.concat(up, ", ") end
    return soon and ("Próximo: %s em %s"):format(soon.name, Logic.formatTime(Hunt.left(soon))) or n .. " marcados, nenhum vivo agora"
end

------------------------------------------------------------------------------------------------
-- Ir ate o marcador da bussola. O jogo so mostra a distancia ("Mission 1452m"), entao o hub anda um pouco em duas
-- direcoes, ve para que lado o numero cai e segue por ali, corrigindo a cada trecho.
------------------------------------------------------------------------------------------------
local Nav = {}
Quest.compass = function() return Nav.distance() end

function Nav.distance()
    local l = Nav.label
    if l and l.Parent and Screen.isVisible(l) then
        local d = Logic.markerDistance(l.Text)
        if d then return d end
    end
    Nav.label = nil
    for _, t in ipairs(Screen.scan().texts) do
        local d = Logic.markerDistance(t.Text)
        if d then Nav.label = t; return d end
    end
    for _, t in ipairs(Screen.texts) do -- "Mission" e "1452m" em textos separados
        local around = string.find(t.Text, "%d%s*k?m%s*$") and t.Parent and not t.Parent:IsA("LayerCollector") and labelsUnder(t.Parent)
        local d = around and Logic.markerDistance(around)
        if d then return d end
    end
    return nil
end

-- Segura o personagem no lugar enquanto o numero da tela atualiza.
local function settle(root)
    Broom.leave()
    Move.goal, Move.follow = Move.here(root), nil
    task.wait(0.5)
end

-- Vai ate ficar a `stopAt` studs do marcador. Devolve true, ou false e o motivo.
function Nav.approach(stopAt, alive)
    local dir, ratio, stuck, bestD, left = nil, nil, 0, math.huge, math.huge
    for _ = 1, 60 do
        local _, _, root = World.character()
        if not root or not alive() then return false end
        settle(root) -- parado, para o numero da tela alcancar a posicao
        local d = Nav.distance()
        if not d and left <= 40 then return true end -- o jogo pode esconder o marcador de quem ja chegou
        if not d then return false, "O marcador da missão não está na bússola. Ligue o Rastrear no jogo" end
        if d <= 5 or ratio and d / ratio <= stopAt + 6 then return true end
        if d < bestD * 0.95 then bestD, stuck = d, 0 else stuck += 1 end
        if stuck >= 5 then
            return false, "Não consegui chegar no marcador"
        end
        left = d
        local samples = { { x = root.Position.X, z = root.Position.Z, d = d } }
        local fwd = dir or Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        fwd = fwd.Magnitude > 0.1 and fwd.Unit or Vector3.new(0, 0, -1)
        local right, step = Vector3.new(-fwd.Z, 0, fwd.X), math.clamp(d * 0.15, 12, 30)
        for _, way in ipairs({ fwd, right, -right }) do
            if #samples < 3 then
                local from = root.Position
                Move.to(from + way * step, 4, alive)
                if not alive() or not root.Parent then return false end
                if flatDist(root.Position, from) > step * 0.4 then
                    settle(root)
                    d = Nav.distance()
                    if not d and left <= 40 then return true end
                    if not d then return false, "O marcador da missão sumiu da bússola" end
                    left = d
                    table.insert(samples, { x = root.Position.X, z = root.Position.Z, d = d })
                end
            end
        end
        local gx, gz, k = Logic.gradient(samples)
        if not gx then
            dir = right -- encostado em algo ou leitura ruim: tenta por outro lado
        else
            dir, ratio, State.hint = Vector3.new(-gx, 0, -gz).Unit, k, nil
            local range = d / k
            Nav.info = ("%d m na tela = %d studs"):format(d, range)
            if range <= stopAt then return true end
            local leg = math.min(range * (range < 120 and 0.85 or 0.65), 400)
            local goal = root.Position + dir * leg
            Move.to(Vector3.new(goal.X, groundAt(goal.X, goal.Z, root.Position.Y) or root.Position.Y, goal.Z), 6, alive, true)
            left = range - leg
        end
    end
    return false, "Não consegui chegar no marcador"
end

function Nav.go(stopAt, alive)
    local pos = Quest.target(State.tracked)
    if pos and Move.to(pos, stopAt, alive) then
        Move.stop()
        return true
    end
    if not alive() then return false end
    local ok, why = Nav.approach(stopAt, alive)
    Move.stop()
    return ok, why
end

-- O jogo carrega os prompts do mapa inteiro e 1 m da bussola e 1 stud (medido), entao o alvo e o prompt que esta na
-- distancia do marcador. Devolve o prompt e o erro. story: so objetos da historia.
function Nav.match(from, skip, story)
    local d, at = Nav.distance(), Quest.target(State.tracked)
    if not d and not at then return nil end
    local best, bestErr = nil, at and 15 or math.max(3, d * 0.01)
    local stories = story and workspace:FindFirstChild("StoryObjects") or nil
    for prompt in pairs(World.prompts) do
        local p = prompt.Enabled and not skip[prompt] and World.promptPos(prompt)
        if p and not World.isTrade(prompt) and not (stories and not prompt:IsDescendantOf(stories)) then
            local err = at and (p - at).Magnitude or math.min(math.abs((p - from).Magnitude - d), math.abs(flatDist(p, from) - d))
            if err < bestErr then best, bestErr = prompt, err end
        end
    end
    return best
end

-- Vai ate o prompt que casa com a bussola, conferindo no caminho se a distancia continua batendo. nil se nenhum servir.
function Nav.toMatch(alive, tried, story)
    local skip = table.clone(tried)
    for _ = 1, 4 do
        local _, _, root = World.character()
        if not root or not alive() then return nil end
        settle(root)
        local prompt = Nav.match(root.Position, skip, story)
        local pos = prompt and World.promptPos(prompt)
        if not pos then return nil end
        local checkAt, wrong = os.clock() + 1.5, false
        local arrived = Move.to(pos, 7, function()
            if os.clock() > checkAt then
                checkAt = os.clock() + 0.5
                local d = Nav.distance()
                -- o numero da tela atrasa um pouco em relacao ao movimento
                wrong = d ~= nil and math.min(math.abs((pos - root.Position).Magnitude - d), math.abs(flatDist(pos, root.Position) - d)) > (os.clock() - Broom.flownAt < 1.5 and 150 or 45)
            end
            return alive() and not wrong
        end)
        if arrived then
            settle(root)
            local d = Nav.distance()
            Move.stop()
            if not d or d <= 15 then return prompt end
        elseif not wrong then
            return nil
        end
        skip[prompt] = true
    end
    return nil
end


function Track.same(obj)
    local t = State.tracked
    return t == nil or t.key == obj.key -- nil: o painel some durante os dialogos
end

function Track.changed(obj)
    State.tracked = Quest.readTracked()
    return not Track.same(obj)
end

function Track.alive(obj)
    return function() return Farm.alive() and Track.same(obj) and not Park.on(obj.key) end
end

function Track.fail(obj, why)
    Track.fails[obj.key] = (Track.fails[obj.key] or 0) + 1
    State.hint = why
    Farm.wait(Track.fails[obj.key] >= 3 and 10 or 2)
end

function Track.talk(obj)
    local died = State.died
    Track.speak(obj)
    if State.died == died or not Farm.alive() then return end
    State.hint = Quest.WHY.dead:format(obj.subject) .. ". Já vou tentar de novo."
    if Quest.again(obj.key, "dead", 600) >= 600 then Park.park(obj, "Morri três vezes tentando", 2) end
end

function Track.speak(obj)
    local alive = Track.alive(obj)
    local g = World.giver(obj.subject, true, Nav.distance())
    if g and Track.useMarker[obj.key] then g = nil end
    State.status = "Indo até a missão"
    local tried = Track.prompts[obj.key] or {}
    Track.prompts[obj.key] = tried
    local found = not g and Nav.toMatch(alive, tried)
    if found then
        g = { pos = World.promptPos(found), prompt = found }
    elseif g then
        if not Move.to(g.pos, 7, alive) then
            if alive() then Track.fail(obj, "Não consegui chegar em " .. obj.subject) end
            return
        end
    else
        local ok, why = Nav.go(12, function()
            local seen = World.giver(obj.subject)
            return alive() and not (seen and seen.prompt)
        end)
        g = World.giver(obj.subject, true, Nav.distance())
        if not ok and not (g and g.prompt) then
            if alive() and why then Track.fail(obj, why) end
            return
        end
        if g and not Move.to(g.pos, 7, alive) then return end
    end
    local _, _, root = World.character()
    if not root then return end
    task.wait(0.5)
    if not found then g = World.giver(obj.subject, true, Nav.distance()) end
    local prompt = g and g.prompt or Track.promptAt(obj, tried)
    local pos = prompt and World.promptPos(prompt)
    if not pos then
        Track.prompts[obj.key], Track.useMarker[obj.key] = nil, true
        Track.fail(obj, "Cheguei no marcador, mas não apareceu ninguém para conversar")
        return
    end
    if (pos - root.Position).Magnitude > 8 then Move.to(pos, 6, alive) end
    State.status = "Conversando"
    local result = Quest.dialog(prompt, Farm.alive, function() return Track.changed(obj) end)
    if result == "done" then
        Track.fails[obj.key], Track.prompts[obj.key], Quest.misses[obj.key], State.hint = nil, nil, nil, nil
        Store.remember("givers", obj.subject, pos)
    elseif result == "menu" and Farm.alive() then
        Track.fail(obj, Quest.WHY.menu:format(prompt.ObjectText))
    elseif result ~= "dead" and Farm.alive() then
        local again = result == "accepted" or result == "closed" and not found and g ~= nil -- e o NPC citado: fala com ele de novo
        tried[prompt], Track.useMarker[obj.key] = not again or nil, not (result == "closed" and again) -- na proxima vez tenta outro NPC perto do marcador
        Track.fail(obj, "Conversei, mas a missão não avançou. Mande o relatório com o diálogo aberto")
    end
end

-- Nome do mob que o texto da missao cita, se o hub conhecer.
function Track.mobName(obj)
    local guide, value = Quest.guide(obj)
    if guide == "Mob" then return value end
    local named = Store.place().alias[obj.key] or Logic.fullName(obj.text, Logic.findName(obj.text, Quest.knownNames()), LocalPlayer:GetAttribute(NAMES.QuestText))
    if not named and obj.kind == "kill" then -- a plaquinha em cima do mob usa o mesmo idioma da missao
        for hum in pairs(World.humanoids) do
            local model = hum.Parent
            if model and model:IsA("Model") and not World.isPlayer(model) and World.hostile(model) and World.isNamed(model, { obj.subject }) then return obj.subject end
        end
    end
    return named
end
Quest.mobOf = Track.mobName

-- Alguem para bater. Se o texto cita um mob conhecido, so ele serve, a qualquer distancia; senao, qualquer mob de perto
-- que ainda nao tenha sido descartado por nao contar para a missao.
function Track.nearestMob(obj, maxDist)
    local _, _, root = World.character()
    if not root then return nil end
    local named = Track.mobName(obj)
    if named then
        local mob = World.mobs({ named }, root.Position, maxDist or math.huge)[1]
        if mob then mob.named = true end
        return mob
    end
    local guided = obj.kind ~= "kill" and (Quest.guide(obj) ~= nil or Logic.breaks(obj.text)) -- a etapa nao e de matar: so quem atacar
    local maxMisses = guided and 0 or obj.cur and 1 or 4 -- sem contador na tela, um abate so nao prova que o mob e o errado
    for _, m in ipairs(World.hostiles(root.Position, maxDist or 150)) do
        local attacker = m.dist <= 30 and LocalPlayer:GetAttribute(NAMES.InCombat) == true -- quem esta batendo sempre e alvo
        if (attacker or (Track.misses[obj.key .. "/" .. Logic.key(m.model.Name)] or 0) < maxMisses) and (State.skipMob[m.model] or 0) <= os.clock()
            and not (obj.kind ~= "kill" and World.isNamed(m.model, { obj.subject })) then -- quem precisa ser libertado nao e alvo
            return m
        end
    end
    return nil
end

-- Missao de matar com nome que o hub nao conhece (ex.: traduzido): testa os mobs do local e, quando o contador sobe,
-- grava qual mob corresponde ao texto.
function Track.kill(obj)
    local alive = Track.alive(obj)
    local named = Track.mobName(obj)
    if named then
        local mob = Track.nearestMob(obj)
        if mob then
            Track.hit(obj, mob)
            return
        end
        local camp = Store.position("mobs", named)
        if camp then -- morto agora: espera nascer no lugar dele
            local _, _, root = World.character()
            State.status = "Esperando " .. named .. " nascer"
            if root and flatDist(root.Position, camp) > 60 then
                Move.to(camp, 30, function() return alive() and Track.nearestMob(obj) == nil end, true)
            end
            Farm.wait(1)
            return
        end
    end
    local far = Nav.distance()
    if far and far > 60 then
        State.status = "Indo até a missão"
        local ok, why = Nav.go(45, alive)
        if not ok then
            if alive() and why then Track.fail(obj, why) end
            return
        end
    end
    local near = Track.nearestMob(obj)
    if not near and far and far > 20 then
        Nav.go(20, function() return alive() and Track.nearestMob(obj) == nil end)
        near = Track.nearestMob(obj)
    end
    local guide = Quest.guide(obj)
    if not near and guide and guide ~= "Mob" and Track.promptAt(obj, {}) then return Track.other(obj) end -- o jogo marcou um objeto
    if not near then
        Track.forget(obj)
        Track.fail(obj, "Não achei os mobs dessa missão por perto")
        return
    end
    Track.hit(obj, near)
end

-- Esquece o que ja foi testado nessa etapa, para tentar tudo de novo.
function Track.forget(obj)
    Track.prompts[obj.key], Track.used[obj.key] = nil, nil
    for id in pairs(Track.misses) do if string.sub(id, 1, #obj.key + 1) == obj.key .. "/" then Track.misses[id] = nil end end
end

function Track.hit(obj, near)
    local alive = Track.alive(obj)
    State.hint = nil
    State.status = (near.dist > 60 and "Indo até " or "Lutando com ") .. near.model.Name
    if near.dist > 25 and not Move.to(near.root.Position, 12, alive) then
        State.skipMob[near.model] = os.clock() + 60
        return
    end
    local name = near.model.Name
    local id = obj.key .. "/" .. Logic.key(name)
    State.status = "Lutando com " .. name
    if near.named then Store.remember("mobs", name, near.root.Position) end
    local result = Combat.fight(near, near.named and 300 or 30, alive, not near.named)
    if result == "imune" then Track.misses[id] = 4 end
    if result ~= "abate" then
        if result ~= "vida" and result ~= "parado" and result ~= "morto" then State.skipMob[near.model] = os.clock() + 60 end
        return
    end
    State.kills += 1
    if obj.kind ~= "kill" and Logic.isCollect(obj.text) then Track.drop(obj, near.root.Parent and near.root.Position or nil) end
    for _ = 1, 8 do
        task.wait(0.25)
        Screen.scan(true)
        local changed, now = Track.changed(obj), State.tracked
        if changed or now and (now.cur or 0) > (obj.cur or 0) or not now and obj.cur and obj.cur >= obj.max - 1 then
            if obj.kind == "kill" then
                Store.place().alias[obj.key] = name
                markDirty()
            end
            State.hint = nil
            return
        end
    end
    Track.misses[id] = (Track.misses[id] or 0) + 1
end

-- Prompt da missao perto daqui: o que o texto cita ou o que esta no ponto marcado. Lenha, fogueira, vendedor e o que mais
-- estiver em volta ficam de fora.
function Track.promptAt(obj, skip)
    local _, _, root = World.character()
    if not root then return nil end
    local at, escort = Quest.target(obj), Quest.escort()
    if not at and (Nav.distance() or 0) <= 20 then at = root.Position end -- chegou no marcador da bussola
    local best, bestD
    for prompt in pairs(World.prompts) do
        local p = prompt.Enabled and not (skip and skip[prompt]) and World.promptPos(prompt)
        if p and (p - root.Position).Magnitude <= 45 then
            local cited = Logic.hasWords(obj.text, prompt.ObjectText) or escort and escort.name and Logic.matchesAny(prompt.ObjectText, { escort.name })
            local d = (p - (at or root.Position)).Magnitude
            local reach = 20
            if obj.kind == "talk" then -- conversar: outro NPC um pouco mais longe do marcador tambem pode ser o certo
                local model = prompt:FindFirstAncestorOfClass("Model")
                if model and model:FindFirstChildOfClass("Humanoid") then reach = 45 end
            end
            local other = World.isTrade(prompt) or World.isLoot(prompt) and not (Logic.hasWords(obj.text, "chest") or Logic.hasWords(obj.text, "bau"))
            if (cited or at and d <= reach and not other) and (not best or d < bestD) then best, bestD = prompt, d end
        end
    end
    return best
end

-- O que o jogo marcou para a etapa com uma tag ("Tags:SO_C5_Beacons" em QuestGuide): objetos e os prompts deles. Que o valor seja uma
-- tag do CollectionService foi deduzido da forma dele, nao medido; sem objeto nenhum com a tag, a etapa segue pelo texto e pelo ponto.
function Track.tagged(obj)
    local c = Track.tags
    if c and c.key == obj.key and os.clock() - c.at < 1 then return c.list, c.prompts end
    c = { key = obj.key, at = os.clock(), list = {}, prompts = {} }
    Track.tags = c
    local kind, value = Quest.guide(obj)
    for tag in string.gmatch(kind == "Tags" and value or "", "[^,;%s]+") do
        local ok, found = pcall(function() return CollectionService:GetTagged(tag) end)
        for _, inst in ipairs(ok and found or {}) do
            if inst:IsDescendantOf(workspace) then
                table.insert(c.list, inst)
                if inst:IsA("ProximityPrompt") then c.prompts[inst] = true end
                for _, d in ipairs(inst:GetDescendants()) do if d:IsA("ProximityPrompt") then c.prompts[d] = true end end
            end
        end
    end
    return c.list, c.prompts
end

-- Ponto da etapa: o que o jogo da ou, sem ele, o objeto marcado mais perto.
function Track.mark(obj)
    local at = Quest.target(obj)
    if at then return at end
    local _, _, root = World.character()
    local best, bestD
    for _, inst in ipairs(root and Track.tagged(obj) or {}) do
        local p = inst:IsA("ProximityPrompt") and World.promptPos(inst) or World.partPos(inst)
        local d = p and (p - root.Position).Magnitude
        if d and (not best or d < bestD) then best, bestD = p, d end
    end
    return best
end

-- O quanto um prompt combina com a etapa: 4 marcado pelo jogo, 3 o texto cita o objeto inteiro, 2,5 cita o NPC (entregar algo a
-- alguem), entre 1 e 2 coleta com parte do nome ("Collect mushrooms" e 'Enoki Mushroom' / 'Gather'), 0 nao tem a ver.
function Track.cites(obj, prompt, tagged)
    if not Logic.isSafeButton(prompt.ObjectText .. " " .. prompt.ActionText) then return 0 end
    if tagged[prompt] then return 4 end
    if Logic.hasWords(obj.text, prompt.ObjectText) then return 3 end
    if Logic.isCollect(obj.text) then
        if not Logic.isGather(prompt.ActionText) then return 0 end
        local hit, all = Logic.share(obj.text, prompt.ObjectText)
        return hit > 0 and hit * 2 >= all and 1 + hit / all or 0
    end
    local model = prompt:FindFirstAncestorOfClass("Model")
    return model and model:FindFirstChildOfClass("Humanoid") and Logic.hasWords(obj.text, model.Name) and 2.5 or 0
end

-- Prompt que a etapa pede ("Torn Grimoire Page" em "Collect the torn grimoire pages"): entre os que mais combinam, o que estiver
-- no ponto que o jogo deu, na distancia da bussola ou, sem os dois, o mais perto.
function Track.object(obj, skip)
    local _, _, root = World.character()
    local at, compass, best, bestRank, bestScore = Quest.target(obj), Nav.distance(), nil, 0, nil
    local _, tagged = Track.tagged(obj)
    for prompt in pairs(root and World.prompts or {}) do
        local rank = prompt.Enabled and not skip[prompt] and Track.cites(obj, prompt, tagged) or 0
        local p = rank >= math.max(bestRank, 0.1) and World.promptPos(prompt)
        if p then
            local dist = (p - root.Position).Magnitude
            local score = at and (p - at).Magnitude or compass and math.abs(dist - compass) or dist
            if rank > bestRank or score < bestScore then best, bestRank, bestScore = prompt, rank, score end
        end
    end
    return best
end

-- O que caiu do mob que acabou de morrer, quando a etapa e de juntar alguma coisa. Como o jogo mostra esse item nao foi medido.
function Track.drop(obj, pos)
    local alive, since, limit = Track.alive(obj), os.clock() - 1, os.clock() + 1.2
    repeat
        for prompt in pairs(World.prompts) do
            local p = pos and prompt.Enabled and (World.born[prompt] or -99) >= since and World.promptPos(prompt)
            if p and (p - pos).Magnitude <= 40 and Logic.isSafeButton(prompt.ObjectText .. " " .. prompt.ActionText)
                and (Logic.isGather(prompt.ActionText) or (Logic.share(obj.text, prompt.ObjectText)) > 0) then
                State.status = "Pegando o que caiu"
                if Move.to(p, 5, alive) then Input.prompt(prompt) end
                return
            end
        end
        task.wait(0.15)
    until os.clock() > limit or not alive()
end

------------------------------------------------------------------------------------------------
-- Etapas com um jeito proprio de agir. Cada funcao devolve true se cuidou da etapa nesta volta; false: tratar como as outras.
------------------------------------------------------------------------------------------------
-- "Follow the guard": fica perto do alvo enquanto ele anda. Alvo parado por 8 s com o hub ao lado: fala com ele.
function Track.follow(obj)
    local alive = Track.alive(obj)
    local _, _, root = World.character()
    if not root then return true end
    local name = string.gsub(Logic.fold(obj.text), "^[^%a]*%a+%s+", "")
    name = string.gsub(name, "^the%s+", "")
    name = string.gsub(name, "^[oa]s?%s+", "")
    local g = not Quest.target(obj) and World.giver(name)
    local at = Quest.target(obj) or g and g.pos
    if not at then return false end
    local w = Track.trail -- { key, pos, at = quando ele andou por ultimo }
    if not w or w.key ~= obj.key or (at - w.pos).Magnitude > 3 then
        w = { key = obj.key, pos = at, at = os.clock() }
        Track.trail = w
    end
    if Farm.fightBack(root) then return true end
    State.status = "Seguindo " .. name
    if (at - root.Position).Magnitude > 10 then
        Move.to(at, 7, alive)
    elseif os.clock() - w.at > 8 then
        w.at = os.clock()
        return false
    else
        Move.stay()
        Farm.wait(0.2)
    end
    return true
end

function Track.pickaxe(char)
    for _, box in ipairs({ char, LocalPlayer:FindFirstChildOfClass("Backpack") }) do
        for _, t in ipairs(box:GetChildren()) do
            if t:IsA("Tool") and Mine.isPick(t.Name) then return t end
        end
    end
    return nil
end

-- Jazida que a etapa pede: objeto com nome de minerio, ou placa com o nome dele ("Iron Deposit"). Entre as que mais combinam, a mais perto.
function Track.deposit(obj, skip)
    local _, _, root = World.character()
    local best, bestHit, bestD, spot = nil, 0, nil, nil
    local function offer(inst, name, pos)
        local hit = pos and not skip[inst] and (Logic.share(obj.text, name)) or 0
        local d = hit > 0 and (pos - root.Position).Magnitude
        if d and (hit > bestHit or hit == bestHit and d < bestD) then best, bestHit, bestD, spot = inst, hit, d, pos end
    end
    if not root then return nil end
    for _, inst in ipairs((Track.tagged(obj))) do
        if not skip[inst] then return inst, World.partPos(inst) end
    end
    for inst in pairs(World.ores) do offer(inst, inst.Name, World.partPos(inst)) end
    for board in pairs(World.boards) do
        local on = board.Adornee or board.Parent
        local pos = on and (on:IsA("Attachment") and on.WorldPosition or World.partPos(on))
        for _, l in ipairs(pos and board:GetDescendants() or {}) do
            if l:IsA("TextLabel") and (Logic.share("deposit ore vein", l.Text)) > 0 then offer(board, l.Text, pos) end
        end
    end
    return best, spot
end

-- Minerar: segundo grimoires-era.wiki/mining-guide, com a picareta na mao e batendo ate a jazida acabar. Nada disso foi medido: o hub
-- usa a picareta como ferramenta (Tool:Activate) e, com o jogador longe do computador, tambem o clique.
function Track.mine(obj, progress)
    local alive = Track.alive(obj)
    local char = World.character()
    if not char then return true end
    local tool = Track.pickaxe(char)
    if not tool then
        Park.skip(obj, "Essa etapa é de minerar e não achei picareta com você. Compre no Item Seller e equipe em Bolsa > Pickaxe")
        return true
    end
    local skip = Track.prompts[obj.key]
    local inst, pos = Track.deposit(obj, skip)
    pos = pos or Quest.target(obj)
    if not pos then return false end
    State.status = "Indo até o minério"
    if not Move.to(pos, 5, alive) then
        if inst and alive() then skip[inst] = true end
        return true
    end
    State.status = "Minerando"
    local limit = os.clock() + 20
    repeat
        local now, hum, root = World.character()
        if not now then return true end
        if tool.Parent ~= now then hum:EquipTool(tool) end
        if (pos - root.Position).Magnitude > 1 then root.CFrame = CFrame.lookAt(root.Position, pos) end
        Broom.dismount()
        Move.stay()
        tool:Activate()
        Input.click(pos, true)
        task.wait(0.35)
        if progress() then Move.stop(); return true end
    until not alive() or os.clock() > limit or inst and not inst:IsDescendantOf(workspace)
    Move.stop()
    if inst then skip[inst] = true end
    return true
end

-- Etapa que so pede uma tecla, uma skill ou a arma na mao.
function Track.press(obj, settled)
    local key, how = Logic.stepKey(obj.text)
    State.status = "Fazendo o que a etapa pede"
    if key == "arma" or key == "skill" then
        local char = World.character()
        if char then Combat.draw(char) end
        if settled(1.5) then return true end
        for _, k in ipairs(key == "skill" and { "Z", "X", "C", "V" } or {}) do
            Input.key(k)
            if settled(1.5) then return true end
        end
        return false
    end
    for _ = 1, how == "mash" and 20 or 2 do
        if how == "hold" then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game)
            local ok = settled(3)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, game)
            if ok then return true end
        else
            Input.key(key)
        end
        if settled(how == "mash" and 0.1 or 1.5) then return true end
    end
    return false
end

-- Encontrar, libertar, coletar etc.: vai ate o marcador, luta com quem estiver em cima e usa o botao de interagir.
-- Objeto clicavel no ponto da missao ou citado no texto dela.
function Track.clickAt(obj, skip)
    local at, best, bestD = Quest.target(obj), nil, nil
    for click in pairs(World.clicks) do
        local p = not skip[click] and World.promptPos(click)
        local model = p and click:FindFirstAncestorOfClass("Model")
        local cited = model and model ~= workspace and Logic.hasWords(obj.text, model.Name)
        local d = p and at and (p - at).Magnitude
        if p and (cited or d and d <= 20) and (not best or (d or 0) < bestD) then best, bestD = click, d or 0 end
    end
    return best
end

function Track.other(obj)
    local alive = Track.alive(obj)
    local function progress() return Track.changed(obj) or State.tracked ~= nil and (State.tracked.cur or 0) > (obj.cur or 0) end
    local function settled(seconds) -- espera a etapa andar; um minijogo aberto conta como tempo parado
        local limit = os.clock() + seconds
        while Farm.alive() and os.clock() < limit do
            if progress() then return true end
            if Act.busy then limit = math.max(limit, os.clock() + 2) end
            task.wait(0.15)
        end
        return false
    end
    -- a cena de antes terminou e o objeto aceita interacao: apertar no meio da cena nao abre nada
    local function ready(prompt)
        local limit = os.clock() + 12
        while alive() and os.clock() < limit and Quest.readTracked() == nil do task.wait(0.2) end
        limit = math.min(limit, os.clock() + 2.5)
        while alive() and os.clock() < limit and prompt.Parent and not prompt.Enabled do task.wait(0.2) end
        return alive() and prompt.Parent ~= nil and prompt.Enabled
    end
    local tried, way = Track.prompts[obj.key] or {}, Logic.stepWay(obj.text)
    Track.prompts[obj.key] = tried
    if way == "buy" then
        return Park.skip(obj, "Essa etapa pede uma compra, e o hub não gasta o seu dinheiro. Compre você")
    elseif way == "follow" and Track.follow(obj) then
        return
    end
    State.status = "Indo até a missão"
    -- o que ja fez a etapa andar fica por ultimo, a nao ser que o jogo continue apontando para ele
    local used, mark = Track.used[obj.key] or {}, Quest.target(obj)
    for prompt in pairs(used) do
        local p = prompt.Parent and World.promptPos(prompt)
        if not tried[prompt] and not (p and mark and (p - mark).Magnitude <= 4) then tried[prompt] = "usado" end
    end
    local target = Track.object(obj, tried)
    if way == "mine" and not target and Track.mine(obj, progress) then return end
    -- juntar algo que vem de um mob ("Collect 5 Boar Meat"): sem objeto nenhum no mapa, caca quem o texto cita
    local from = not target and Logic.isCollect(obj.text) and Track.mobName(obj)
    local prey = from and (Track.misses[obj.key .. "/" .. Logic.key(from)] or 0) < 8 and Track.nearestMob(obj)
    if prey then return Track.hit(obj, prey) end
    if target and not Move.to(World.promptPos(target), 6, alive) then target = nil end
    if not alive() then return end
    target = target or Nav.toMatch(alive, tried, true)
    local _, _, me = World.character()
    if not me then return end
    local mark = Quest.target(obj)
    local far = (mark and (mark - me.Position).Magnitude or Nav.distance() or 0) > 80 -- os mobs daqui nao tem a ver com a etapa: passa reto
    if not target and (far or Nav.distance() and not Track.nearestMob(obj, 40)) then
        local ok, why = Nav.go(10, function() return alive() and (far or Track.nearestMob(obj, 40) == nil) end)
        if not ok and not Track.nearestMob(obj, 40) then
            if alive() and why then Track.fail(obj, why) end
            return
        end
    end
    local _, _, root = World.character()
    if not root or not alive() then return end
    local near = Track.nearestMob(obj, target and 25 or 60)
    if near then
        Track.hit(obj, near)
        return
    end
    Act.touch()
    local ok = false
    local prompt, click, at = target, nil, nil
    local limit = os.clock() + 2.5
    repeat -- o objeto pode demorar um instante para aparecer ou para voltar a aceitar
        prompt = prompt or Track.promptAt(obj, tried)
        click = not prompt and type(fireclickdetector) == "function" and Track.clickAt(obj, tried)
        at = Track.mark(obj)
        if prompt or click or not at or tried.point then break end
        task.wait(0.25)
    until os.clock() > limit or not alive()
    if not prompt and not click and Track.used[obj.key] then -- so sobrou o que ja foi usado: pode ser o mesmo objeto de novo
        Track.used[obj.key] = nil
        for p, why in pairs(tried) do if why == "usado" then tried[p] = nil end end
        return
    end
    if prompt then
        State.status = "Interagindo"
        if not Move.to(World.promptPos(prompt), 6, alive) or not ready(prompt) then return end
        ok = Quest.dialog(prompt, Farm.alive, progress, 10) == "done"
        if not ok and Act.busy then ok = settled(2) end
        if ok then
            Track.prompts[obj.key], Track.tries[prompt] = nil, nil
            Track.used[obj.key] = Track.used[obj.key] or {}
            Track.used[obj.key][prompt] = true
        else -- nada abriu: passa para outro objeto; abriu e nao contou: tenta mais duas vezes
            Track.tries[prompt] = (Track.tries[prompt] or 0) + 1
            if not Quest.opened or Track.tries[prompt] >= 3 then tried[prompt], Track.tries[prompt] = true, nil end
        end
    elseif click then
        tried[click] = true
        State.status = "Clicando no objeto"
        if not Move.to(World.promptPos(click), 6, alive) then return end
        Broom.dismount()
        fireclickdetector(click)
        Act.touch()
        ok = settled(2.5)
    elseif at and (not tried.point or (at - tried.point).Magnitude > 3) then -- nada para apertar: talvez baste encostar no ponto exato
        tried.point = at
        State.status = "Indo até o ponto exato"
        if not Move.to(at, 1.5, alive) then return end
        local limit = os.clock() + 2.5
        repeat
            if os.clock() > limit - 1.3 then Broom.dismount() end -- montado nao contou: tenta a pe
            ok = settled(0.15)
            local now = Track.mark(obj)
            if not ok and now and (now - at).Magnitude > 3 then return end -- o jogo ja apontou o proximo ponto (argolas, por exemplo)
        until ok or os.clock() > limit or not alive()
    elseif at and Logic.breaks(obj.text) and not tried.swing then -- sem nada para interagir: talvez quebre no golpe
        tried.swing = true
        State.status = "Batendo no objeto"
        if not Move.to(at, 5, alive) then return end
        Broom.dismount()
        local limit = os.clock() + 4
        repeat
            local char, _, me = World.character()
            if not char then return end
            Combat.draw(char)
            if (at - me.Position).Magnitude > 1 then me.CFrame = CFrame.lookAt(me.Position, at) end
            Combat.hit({ root = { Position = at } })
            task.wait(CONFIG.Combat.Interval)
            ok = progress()
        until ok or Act.busy or not alive() or os.clock() > limit
        ok = ok or settled(1.5)
    elseif not tried.keys and Logic.stepKey(obj.text) then
        tried.keys = true
        Broom.dismount()
        ok = Track.press(obj, settled)
    elseif os.clock() - Act.done < 8 then -- acabou de passar num minijogo: espera a proxima parte
        settled(3)
        return
    elseif way == "wait" or way == "follow" then -- nao havia nada para apertar: continua no lugar, ou seguindo
        Track.forget(obj)
        State.status = "Esperando no lugar da etapa"
        Farm.wait(1)
        return
    else
        Act.note("etapa sem interacao conhecida", Track.around(at))
        Track.forget(obj)
        Track.fail(obj, "Não reconheci o que essa etapa pede. Guardei os detalhes no relatório: " .. obj.text)
        return
    end
    if ok then Track.fails[obj.key], State.hint = nil, nil end
end

-- O que existe para interagir perto do ponto da missao, para o relatorio.
function Track.around(at)
    local out, _, _, root = {}, World.character()
    at = at or root and root.Position
    if not at then return out end
    for _, list in ipairs({ World.prompts, World.clicks }) do
        for inst in pairs(list) do
            local p = World.promptPos(inst)
            if p and (p - at).Magnitude < 60 and #out < 20 then
                table.insert(out, ("  %s | %d st%s"):format(inst:GetFullName(), (p - at).Magnitude, list == World.prompts
                    and (" | '%s' '%s' segurar %.1fs ligado %s"):format(inst.ObjectText, inst.ActionText, inst.HoldDuration, tostring(inst.Enabled)) or " | clicavel"))
            end
        end
    end
    for _, k in ipairs({ "QuestStepText", "QuestGuide", "QuestGuidePos", "QuestAlvo", "ActiveQuests" }) do
        table.insert(out, "  " .. k .. " = " .. string.sub(tostring(LocalPlayer:GetAttribute(k)), 1, 300))
    end
    return out
end

-- Quem ameaca o protegido: mobs em volta dele e quem estiver em cima do jogador, o mais perto primeiro.
function Track.threat(obj, center, radius)
    local _, _, root = World.character()
    if not root then return nil end
    local escort = Quest.escort()
    for _, m in ipairs(World.hostiles(root.Position, 200)) do
        if (m.dist <= 35 or center and (m.root.Position - center).Magnitude <= radius) and (State.skipMob[m.model] or 0) <= os.clock()
            and not Logic.hasWords(obj.text, m.model.Name) and not (escort and escort.name and World.isNamed(m.model, { escort.name })) then
            return m
        end
    end
    return nil
end

-- Proteger, defender, escoltar: vai ate o protegido, fala com quem comeca a escolta e mata todo mob que chegar perto.
-- Aqui abate nenhum "nao conta": quem ataca e sempre alvo, ate a etapa mudar.
function Track.defend(obj)
    local alive = Track.alive(obj)
    local g = Track.guard
    if not g or g.key ~= obj.key then
        g = { key = obj.key, start = -999, threat = -999, since = os.clock() }
        Track.guard = g
    end
    State.ward = { text = obj.text, at = os.clock() }
    local escort = Quest.escort()
    local center = Quest.target(obj) or escort and escort.pos
    local radius = (escort and escort.radius or 36) + 15
    local mob = Track.threat(obj, center, radius)
    if mob then
        local name = mob.model.Name
        g.threat, State.hint, State.status = os.clock(), nil, "Defendendo de " .. name
        if mob.dist > 25 and not Move.to(mob.root.Position, 12, alive) then
            State.skipMob[mob.model] = os.clock() + 15
            return
        end
        local result = Combat.fight(mob, 90, alive)
        g.threat = os.clock()
        if result == "abate" then State.kills += 1 elseif result == "tempo" then State.skipMob[mob.model] = os.clock() + 15 end
        return
    end
    local function calm() return alive() and Track.threat(obj, center, radius) == nil end
    local _, _, root = World.character()
    if not root then return end
    if center and (root.Position - center).Magnitude > 20 or not center and (Nav.distance() or 0) > 20 then
        State.status = "Indo até quem precisa de defesa"
        local ok, why
        if center then ok = Move.to(center, 12, calm) else ok, why = Nav.go(12, calm) end
        if not ok and calm() then Track.fail(obj, why or "Não consegui chegar em quem precisa de defesa") end
        return
    end
    local prompt = os.clock() - g.start > 45 and os.clock() - g.threat > 20 and Track.promptAt(obj)
    if prompt then
        g.start = os.clock()
        State.status = "Começando a defesa"
        if Move.to(World.promptPos(prompt), 6, calm) then
            Quest.dialog(prompt, Farm.alive, function() return Track.changed(obj) end, 4)
        end
        return
    end
    State.status = "Protegendo: esperando os mobs"
    if os.clock() - math.max(g.since, g.start, g.threat) > 40 then State.hint = "Nenhum mob apareceu na defesa. Se ela não começou, fale com o NPC uma vez." end
    Farm.wait(0.3)
end

function Track.run(obj)
    if Track.key ~= obj.key then Track.key, State.hint = obj.key, nil end
    Track[obj.kind == "level" and "other" or obj.kind == "other" and Quest.guide(obj) == "Mob" and "kill" or obj.kind](obj)
end

------------------------------------------------------------------------------------------------
-- Etapa que nao anda: depois de um tempo sem progresso o hub deixa ela de lado, farma outra coisa e volta nela mais tarde. Assim o farm
-- nunca fica parado. Nesse meio tempo ele nao aceita missao nenhuma: nao foi medido se aceitar outra tira a que esta na tela.
------------------------------------------------------------------------------------------------
-- SOFT: segundos sem progresso nenhum. HARD: com golpe, minijogo ou caminhada, mas sem a contagem subir. REST: quanto tempo ela espera.
Park.SOFT = { talk = 120, other = 150, wait = 420, kill = 300, defend = 300 }
Park.HARD = { talk = 400, other = 900, wait = 1200, kill = 1200, defend = 1200 }
Park.REST = { 300, 600, 1200 }

function Park.enabled()
    local mode = State.mode()
    return CONFIG.Farm.Stuck ~= "Stay" and mode ~= "Mobs" and mode ~= "Boss"
end
function Park.on(key)
    local p = key and Park.enabled() and Park.list[key]
    return p and p.till > os.clock() and p or nil
end

-- No que o farm esta trabalhando agora: a etapa rastreada ou a missao de matar que o hub le da tela.
function Park.subject()
    local t, q = State.tracked, State.quest
    if State.mode() == "Current" and t and t.kind ~= "kill" then return t end
    if q and not q.done then return { key = "mob " .. Logic.key(q.mob), kind = "kill", text = q.mob, cur = q.cur, max = q.max, mob = q.mob } end
    if t and t.kind == "kill" and t.cur and t.cur >= t.max then return nil end
    return t
end

function Park.seen(t)
    local name = t.mob or Track.mobName(t)
    return name ~= nil and #World.mobs({ name }, Vector3.zero, math.huge) > 0
end

function Park.park(t, why, times)
    local p = Park.list[t.key] or { times = 0 }
    why = why or State.hint
    local tail = ": " .. t.text -- o nome da etapa ja aparece antes do motivo
    if why and string.sub(why, -#tail) == tail then why = string.sub(why, 1, -#tail - 1) end
    p.hint = why -- o motivo vai para a tela so quando diz algo ao jogador
    why = why or State.status
    p.times = math.min(math.max(p.times + 1, times or 1), #Park.REST)
    p.till, p.text, p.cur, p.again = os.clock() + Park.REST[p.times], t.text, t.cur or 0, true
    p.unseen = t.kind == "kill" and not Park.seen(t) -- o mob nao existia: volta assim que ele nascer
    Park.list[t.key] = p
    table.insert(Park.log, ("%s | %s | %d vez(es)"):format(t.text, why, p.times))
    if #Park.log > 10 then table.remove(Park.log, 1) end
    Act.note("etapa travou: " .. why, Track.around(Quest.target(t)))
end

-- Etapa que o hub sabe que nao consegue fazer agora.
function Park.skip(obj, why)
    if not Park.enabled() then Track.fail(obj, why .. "."); return end
    Park.park(obj, why, #Park.REST)
end

function Park.clear()
    Park.list, Park.watch, Park.last, Park.bad, Park.deaths, Park.misses, State.blockedAt, State.filling = {}, nil, nil, {}, {}, {}, nil, nil
end

function Park.tick()
    local now = os.clock()
    local dt = math.min(now - (Park.at or now), 5)
    Park.at = now
    local t = State.farming and not State.dungeon and not State.world and not State.mining and Park.enabled() and Park.subject() or nil
    if not t or t.kind == "level" then
        if t or not State.farming then Park.watch = nil end
        return -- painel escondido por uma conversa ou cena
    end
    local p, w = Park.list[t.key], Park.watch
    if p and (t.cur or 0) > p.cur then Park.list[t.key], p = nil, nil end -- andou enquanto o hub fazia outra coisa
    if p and p.unseen and p.till > now and Park.seen(t) then p.till = now end
    if Park.on(t.key) then Park.watch = nil; return end
    if p and p.again then -- hora de tentar de novo, do zero
        p.again = nil
        Track.forget(t)
        Track.fails[t.key], Track.useMarker[t.key], State.spiral = nil, nil, {}
    end
    if not w or w.key ~= t.key or w.cur ~= (t.cur or 0) or now - Boss.waitAt < 3 then -- esperar o boss nascer nao e travar
        Park.watch = { key = t.key, cur = t.cur or 0, idle = 0, total = 0, hits = Combat.hits, done = Act.done, best = math.huge, kills = State.kills, low = math.huge }
        return
    end
    local _, _, root = World.character()
    if not root or Act.busy then return end
    local kind = t.kind == "other" and Logic.stepWay(t.text) == "wait" and "wait" or t.kind
    local hit = Combat.hits > w.hits
    if hit and (kind == "other" or kind == "talk") then dt, hit = dt * 0.4, false end -- bater em quem passa por ali nao faz essa etapa andar
    w.idle, w.total, w.hits = w.idle + dt, w.total + dt, Combat.hits
    if t.kind == "kill" then -- sem contador na tela o abate vale como progresso, e boss com menos vida do que nunca tambem
        local boss = State.bossFight and State.bossFight.hum.Health or math.huge
        if t.cur == nil and State.kills > w.kills or boss < w.low then w.total = 0 end
        w.kills, w.low = State.kills, math.min(w.low, boss)
    end
    local at = Quest.target(t)
    local d = at and (at - root.Position).Magnitude or Nav.distance()
    local moved = at and w.at and (at - w.at).Magnitude > 25
    if moved or hit or Act.done > w.done or d and d < w.best - 15 then
        w.idle, w.done = 0, Act.done
        w.best = moved and d or math.min(w.best, d or math.huge)
    end
    w.at = moved and at or w.at or at
    w.seen = w.seen or t.kind == "kill" and Park.seen(t)
    local soft = (Park.SOFT[kind] or Park.SOFT.other) * (p and 0.6 or 1)
    if kind == "kill" and not w.seen then soft *= 0.5 end
    if w.idle > soft or w.total > (Park.HARD[kind] or Park.HARD.other) then Park.park(t) end
end

-- Mob para farmar enquanto a etapa espera: o de maior nivel que ainda esta perto do nivel do jogador (atributo MobLevel, medido),
-- sempre do mesmo tipo enquanto houver. Fica de fora quem matou o jogador duas vezes ou nao toma dano.
function Park.pick(root, level)
    local top, best, low = level * 1.05 + 5, nil, nil
    local now, ward = os.clock(), State.ward
    for _, m in ipairs(World.hostiles(root.Position, math.huge)) do
        local name = m.model.Name
        local lv = tonumber(m.model:GetAttribute("MobLevel"))
        if not lv or lv <= 0 then
            local e = Quest.entryOf(name)
            lv = e and e.level
        end
        if lv and (Park.bad[name] or 0) <= now and (State.skipMob[m.model] or 0) <= now and not World.isBoss(m.model)
            and not (ward and now - ward.at < 120 and Logic.hasWords(ward.text, name)) then
            if lv <= top then
                local mine = name == Park.prey -- continua no mesmo mob, mesmo que outro esteja uns niveis acima
                if not best or mine and not best.mine or mine == best.mine and lv > best.lv + (mine and 1e9 or 0) then best = { m = m, lv = lv, mine = mine } end
            elseif lv <= level * 1.5 + 10 and (not low or lv < low.lv) then
                low = { m = m, lv = lv }
            end
        end
    end
    best = best or low
    local old = Park.last -- todos deles morreram agora: espera renascer uns segundos em vez de atravessar o mapa atras de um mob fraco
    if old and now - old.at < 15 and (Park.bad[old.name] or 0) <= now and (not best or best.lv < old.lv * 0.8) then return nil, old.name end
    Park.prey = best and best.m.model.Name
    Park.last = best and { name = Park.prey, lv = best.lv, at = now }
    return best and best.m
end

-- Vai ate o mob que so ocupa a espera e luta com ele. Devolve true se ele morreu.
function Park.kill(mob, alive, boss, tail, hint)
    local name = mob.model.Name
    State.status = (mob.dist > 60 and "Indo até " or "Lutando com ") .. name .. tail
    State.hint = hint or State.hint
    if mob.dist > 25 and not Move.to(mob.root.Position, 12, alive) then
        if alive() then
            State.skipMob[mob.model] = os.clock() + 60
            Park.miss(name)
        end
        return false
    end
    State.status, Park.fight = "Lutando com " .. name .. tail, { name = name, at = os.clock() }
    local result = Combat.fight(mob, boss and 300 or 60, alive, not boss)
    Park.fight.at = os.clock()
    if Park.last then Park.last.at = os.clock() end
    if result == "abate" then State.kills += 1; Park.misses[name] = nil
    elseif result == "imune" then Park.bad[name] = os.clock() + 600
    elseif result == "tempo" then State.skipMob[mob.model] = os.clock() + 60; Park.miss(name) end
    return result == "abate"
end

function Farm.fill(root, level)
    local mode, mob, hunt = State.mode(), nil, CONFIG.Farm.Stuck == "Boss" and CONFIG.Farm.Boss ~= ""
    if hunt then
        for _, m in ipairs(World.mobs(Boss.targets(), root.Position, math.huge)) do
            if not mob or m.model:GetAttribute("Boss") == true and mob.model:GetAttribute("Boss") ~= true then mob = m end
        end
    end
    local boss = mob ~= nil
    local gone
    if not mob and level then mob, gone = Park.pick(root, level) end
    if not mob then
        State.status = gone and "Esperando " .. gone .. " nascer" or "Esperando aparecer mob do seu nível"
        if not Farm.fightBack(root) then Farm.wait(1) end
        return
    end
    local key = (Park.subject() or {}).key
    local parked = Park.on(key) ~= nil
    local function alive() -- a missao mudou ou voltou a valer: larga o mob
        local t = Park.subject()
        return Farm.alive() and State.mode() == mode and (t == nil or t.key == key) and (boss or not parked or Park.on(key) ~= nil)
    end
    Park.kill(mob, alive, boss, "")
end

-- Boss vivo que o jogador aguenta (ate o nivel dele), o de maior nivel primeiro. Cada um so conta de novo depois de Farm.BossEvery minutos.
function Farm.prey(root, level)
    local mode, best = State.mode(), nil
    if not CONFIG.Farm.BossHunt or not level or mode ~= "Auto" and mode ~= "Current" or Quest.escort() then return nil end
    local now, ward = os.clock(), State.ward
    for k, b in pairs(Boss.alive) do
        local lv = tonumber(b.model:GetAttribute("MobLevel"))
        if b.model:GetAttribute("Boss") == true and lv and lv > 0 and lv <= level and b.hum.Health > 0 and b.root.Parent
            and (Boss.rest[k] or 0) <= now and (Park.bad[b.model.Name] or 0) <= now
            and not (ward and now - ward.at < 120 and Logic.hasWords(ward.text, b.name)) and (not best or lv > best.lv) then
            best = { key = k, name = b.name, model = b.model, hum = b.hum, root = b.root, lv = lv, dist = (b.root.Position - root.Position).Magnitude }
        end
    end
    return best
end

function Farm.huntBoss(b)
    local mode = State.mode()
    local function alive() return Farm.alive() and CONFIG.Farm.BossHunt and State.mode() == mode end
    State.status, State.hint = "Caçando " .. b.name .. " no caminho", nil
    Boss.rest[b.key] = os.clock() + CONFIG.Farm.BossEvery * 60
    if b.dist > 25 and not Move.to(b.root.Position, 12, alive) then
        if not Farm.alive() then Boss.rest[b.key] = nil end -- largou por causa de um presente: volta nele depois
        return
    end
    Park.fight = { name = b.model.Name, at = os.clock() }
    local result = Combat.fight(b, 120, alive, true)
    Park.fight.at = os.clock()
    Boss.rest[b.key] = os.clock() + CONFIG.Farm.BossEvery * 60
    if result == "abate" then
        State.kills += 1
        Boss.kills[b.key] = (Boss.kills[b.key] or 0) + 1
    elseif result == "morto" or not Farm.alive() then -- largou por causa de um presente, ou morreu para ele: volta ja, e na segunda morte Park.died deixa esse boss de lado
        Boss.rest[b.key] = nil
    end
end

-- Tres vezes sem conseguir chegar ou acertar: esse tipo de mob fica de fora por 10 minutos.
function Park.miss(name)
    Park.misses[name] = (Park.misses[name] or 0) + 1
    if Park.misses[name] >= 3 then Park.bad[name], Park.misses[name] = os.clock() + 600, nil end
end

-- Morreu farmando: na segunda vez para o mesmo mob, escolhe outro por 15 minutos.
function Park.died()
    local f = Park.fight
    if not f or os.clock() - f.at > 30 then return end
    Park.deaths[f.name] = (Park.deaths[f.name] or 0) + 1
    if Park.deaths[f.name] >= 2 then Park.bad[f.name], Park.deaths[f.name] = os.clock() + 900, 0 end
end

-- O que dizer na tela enquanto farma outra coisa.
function Park.line(why)
    local t = Park.subject()
    local p = t and Park.on(t.key)
    if p then
        local text = #p.text > 60 and string.sub(p.text, 1, 57) .. "..." or p.text
        return ("Etapa travada: %s. Farmando enquanto isso; volto nela em %s.%s"):format(text, Logic.formatTime(p.till - os.clock()),
            p.hint and " Motivo: " .. p.hint or "")
    end
    if t and t.kind == "level" then return ("A etapa pede nível %d. Matando mobs até chegar lá."):format(t.level) end
    return why and why .. ". Farmando enquanto isso." or nil
end

-- Procura o mob em aneis em volta do acampamento gravado, do NPC ou de onde o farm comecou.
function Farm.search(targets, root)
    local id = targets[1]
    local entry = Quest.entryOf(id)
    local s, t = State.spiral, State.tracked
    local told = State.mode() ~= "Mobs" and t and t.kind == "kill" and Logic.hasWords(t.text, id) and Quest.target(t) or nil -- o ponto que o jogo marca para essa etapa
    if s.id ~= id or told and (not s.told or (told - s.told).Magnitude > 60) then
        local g = entry and World.giver(entry.model)
        s = { id = id, n = 0, told = told, center = told or Store.position("mobs", id) or World.anchor(id) or (g and g.pos) or root.Position }
        State.spiral = s
    end
    State.status = "Procurando " .. id
    local boss = entry and entry.boss
    local far = State.mode() ~= "Mobs" and s.n == 0 and not s.told and not Store.position("mobs", id) and not World.anchor(id) and Nav.distance()
    if far and far > 60 then -- acampamento desconhecido, mas a bussola sabe onde e
        Nav.go(45, function()
            local _, _, r = World.character()
            return Farm.alive() and r ~= nil and #World.mobs(targets, r.Position, 80) == 0
        end)
        s.center = root.Position
        s.n = 1
        return
    end
    local dx, dz = Logic.ringPoint(s.n, boss and 30 or 60, boss and 30 or 300)
    if not dx then
        s.n = 0
        if boss and Store.position("mobs", id) then -- a wiki fala em 30 s para o boss renascer: espera na arena
            State.status = "Esperando " .. id .. " nascer"
            Farm.wait(5)
            return
        end
        State.hint = ("Não achei %s por perto. Vá até o acampamento dele uma vez que eu gravo."):format(id)
        Farm.wait(8)
        return
    end
    s.n += 1
    local x, z = s.center.X + dx, s.center.Z + dz
    Move.to(Vector3.new(x, (groundAt(x, z, s.center.Y) or s.center.Y) + 3, z), 10, function()
        return Farm.alive() and #World.mobs(targets, root.Position, 80) == 0
    end)
end

-- Quem pode estar batendo no personagem, do mais perto para o mais longe. skip: quem fica de fora, e ate quando.
function Farm.foes(from, dist, skip)
    local out, ward = {}, State.ward -- quem ele estava protegendo ha pouco nao e inimigo
    for _, mob in ipairs(World.hostiles(from, dist)) do
        if not (ward and os.clock() - ward.at < 120 and Logic.hasWords(ward.text, mob.model.Name)) and ((skip or State.skipMob)[mob.model] or 0) <= os.clock() then table.insert(out, mob) end
    end
    return out
end
function Farm.strike(mob, alive, time)
    local result = Combat.fight(mob, time or 40, alive)
    if result == "abate" then State.kills += 1 elseif result == "tempo" then State.skipMob[mob.model] = os.clock() + 30 end
    return result
end

-- Sem missao para fazer agora, mas com mob batendo: revida em vez de ficar parado apanhando.
function Farm.fightBack(root)
    local mob = LocalPlayer:GetAttribute(NAMES.InCombat) == true and Farm.foes(root.Position, 25)[1]
    if not mob then return false end
    State.status = "Revidando " .. mob.model.Name
    Farm.strike(mob, Farm.alive)
    return true
end

------------------------------------------------------------------------------------------------
-- Revide: bate de volta em quem bateu no personagem, player ou NPC, e volta ao que estava fazendo. A viagem, as esperas e a conversa param no
-- lugar onde estao (Move.to, Farm.wait, Quest.clear) e continuam depois. No meio de uma luta, termina o mob atual primeiro; player vem na hora.
------------------------------------------------------------------------------------------------
Foe.PLAYER, Foe.NPC, Foe.KEEP = 60, 60, 10 -- ate onde um golpe pode ter vindo de cada um, em studs; por quantos segundos o golpe conta

-- O que mudou no personagem ha pouco, para achar quem bateu e para o relatorio.
function Foe.see(where, name, value)
    if string.find(string.lower(name), "quest", 1, true) then return end -- o nome do mob da missao nao e de quem bateu
    table.insert(Foe.recent, { at = os.clock(), key = where .. "." .. name, value = value })
    if #Foe.recent > 60 then table.remove(Foe.recent, 1) end
end
function Foe.watch(char, hum)
    Foe.hp = hum.Health
    for where, o in pairs({ personagem = char, humanoid = hum, jogador = LocalPlayer }) do
        if where ~= "jogador" or not Foe.own then connect(o.AttributeChanged, function(name) Foe.see(where, name, o:GetAttribute(name)) end) end
        if where ~= "jogador" then connect(o.ChildAdded, function(c) Foe.see(where, c.Name, c) end) end
    end
    Foe.own = true
    connect(hum.HealthChanged, function(health)
        local before = Foe.hp
        Foe.hp = health
        if not State.farming or not before or health >= before or health <= 0 or os.clock() - Foe.at < 0.1 then return end
        local at, list = os.clock(), nil
        Foe.at, Foe.hits = at, Foe.hits + 1
        local _, _, root = World.character()
        if root and CONFIG.Combat.HitBack then -- voando, no instante seguinte ele ja passou por quem bateu
            list = Foe.around(root.Position, Foe.PLAYER)
            for _, m in ipairs(list) do m.face, m.swing = Foe.facing(m, root.Position), Foe.swinging(m) end
        end
        task.delay(0.15, function() -- a marca do jogo pode chegar logo depois da vida
            if not State.running then return end
            local ok, err = pcall(Foe.blame, at, list)
            if not ok then State.fault("revide", err) end
        end)
    end)
end

-- Todos os vivos em volta, do mais perto para o mais longe. kind: "player", "mob" (da pasta de mobs) ou "npc" (qualquer outro).
function Foe.around(from, dist)
    local out, ward = {}, State.ward
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and model ~= LocalPlayer.Character and not World.paw(model) then
            local root = World.rootOf(model)
            local d = root and (root.Position - from).Magnitude
            if d and d <= dist and not (ward and os.clock() - ward.at < 120 and Logic.hasWords(ward.text, model.Name)) then
                local player = Players:GetPlayerFromCharacter(model)
                if player or not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
                    table.insert(out, { model = model, hum = hum, root = root, dist = d, player = player, kind = player and "player" or World.hostile(model) and "mob" or "npc" })
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    return out
end

-- Alguem que o jogo escreveu no personagem na hora do golpe: o proprio objeto, o nome ou o UserId.
function Foe.named(list, at)
    for i = #Foe.recent, 1, -1 do
        local r = Foe.recent[i]
        if r.at < at - 0.4 then break end
        local v = r.value
        if typeof(v) == "Instance" and v:IsA("ValueBase") then v = v.Value end
        for _, m in ipairs((typeof(v) == "Instance" or type(v) == "string" and #v > 2 or type(v) == "number" and v > 1000) and list or {}) do
            local p = m.player
            if v == m.model or v == m.hum or v == m.model.Name or p and (v == p or v == p.Name or v == p.UserId or v == tostring(p.UserId)) then return m, r.key end
        end
    end
    return nil
end

-- No meio de um golpe agora: animacao de acao que nao se repete, no comeco dela, ou combo/skill que acabou de mudar.
function Foe.swinging(m)
    if os.clock() - (Foe.swingAt[m.model] or -99) < 1 then return true end
    local ok, found = pcall(function()
        local animator = m.hum:FindFirstChildOfClass("Animator")
        for _, t in ipairs(animator and animator:GetPlayingAnimationTracks() or {}) do
            if not t.Looped and t.TimePosition < 1.2 and string.sub(t.Priority.Name, 1, 6) == "Action" then return true end
        end
        return false
    end)
    return ok and found
end
function Foe.facing(m, to)
    local d, look = Vector3.new(to.X - m.root.Position.X, 0, to.Z - m.root.Position.Z), m.root.CFrame.LookVector
    return d.Magnitude < 6 or (d.X * look.X + d.Z * look.Z) / d.Magnitude > 0.3
end

-- Acompanha o combo de quem esta perto.
function Foe.poll()
    if not State.farming or not CONFIG.Combat.HitBack then return end
    local _, _, root = World.character()
    for _, m in ipairs(root and Foe.around(root.Position, Foe.PLAYER) or {}) do
        local combo, skill = m.model:GetAttribute("M1Combo"), m.model:GetAttribute("LastSkillName")
        local old = Foe.snap[m.model]
        if old and (combo ~= old.combo and combo ~= nil and combo ~= 0 or skill ~= old.skill and skill ~= nil) then Foe.swingAt[m.model] = os.clock() end
        Foe.snap[m.model] = { combo = combo, skill = skill }
    end
end

-- Quem deu o golpe levado em `at`; list: quem estava em volta naquela hora.
function Foe.blame(at, list)
    local seen = {}
    for _, r in ipairs(Foe.recent) do
        if r.at >= at - 0.4 and not seen[r.key] then
            seen[r.key] = true
            local t = Foe.traces[r.key] or { n = 0 }
            t.n += 1
            t.value = string.sub(tostring(r.value), 1, 40)
            Foe.traces[r.key] = t
        end
    end
    local _, _, root = World.character()
    if not root or not list then return end
    local best, how = Foe.named(list, at)
    local mobs, faces, swing, other, close, only = 0, 0, nil, nil, nil, nil
    for _, m in ipairs(list) do
        local near = m.kind == "mob" and m.dist <= Foe.NPC
        if near and m.dist <= 25 then mobs += 1 end
        if m.kind == "player" and not Foe.other then -- para medir: o que o jogo mostra dos outros players
            local names = {}
            for k, v in pairs(m.model:GetAttributes()) do table.insert(names, k .. "=" .. string.sub(tostring(v), 1, 20)) end
            table.sort(names)
            Foe.other = string.sub(table.concat(names, " | "), 1, 500)
        end
        if (near or m.kind ~= "mob" and (m.kind == "player" or m.dist <= Foe.NPC)) and (m.face or Foe.facing(m, root.Position)) then
            local hit = m.swing or Foe.swinging(m)
            if near and hit and not swing then swing = m elseif not near and hit and not other then other = m end
            if near and m.dist <= 15 and not close then close = m end
            faces, only = faces + 1, near and m or only
        end
    end
    if best then
        how = "marca do jogo (" .. how .. ")"
    elseif swing then
        best, how = swing, "golpe visto"
        Foe.swings += 1
    elseif other and (mobs == 0 or Foe.swings >= 3) then -- com mob em volta, so vale se os golpes deles ja aparecem para o hub e nenhum estava batendo
        best, how = other, "golpe visto"
    elseif close then
        best, how = close, "mob colado"
    elseif faces == 1 and only then
        best, how = only, "so ele virado para o personagem"
    end
    local key = best and string.match(how, "^[^%(]+") or "sem saber quem"
    Foe.how[key] = (Foe.how[key] or 0) + 1
    if not best then return end
    local e = Foe.list[best.model]
    if not e or at - e.at > Foe.KEEP then e = { hits = 0 }; Foe.list[best.model] = e end
    e.hits, e.at, e.how = e.hits + 1, at, how
    e.model, e.hum, e.root, e.player, e.kind = best.model, best.hum, best.root, best.player, best.kind
    e.boss = best.kind == "mob" and World.isBoss(best.model)
end

-- O proximo da lista: vivo, perto e com prova que baste. Boss da missao ou que o hub ja enfrenta fica com a luta de boss.
function Foe.next(rival)
    if next(Foe.list) == nil then return nil end
    local _, _, root = World.character()
    local best, bestD
    for model, e in pairs(Foe.list) do
        if e.hum.Health <= 0 or not model.Parent or not e.root.Parent or os.clock() - e.at > Foe.KEEP then
            Foe.list[model] = nil
        elseif root and (e.kind == "mob" or e.hits >= 2) and (Foe.skip[model] or 0) <= os.clock() and (not rival or e.kind == "player")
            and not (e.boss and (State.bossFight and State.bossFight.model == model or World.isNamed(model, Quest.targets()))) then
            local d = (e.root.Position - root.Position).Magnitude
            if d <= 80 and (not best or d < bestD) then best, bestD = e, d end
        end
    end
    return best
end
-- O mesmo, so quando da para largar o que esta fazendo. rival: so player.
function Foe.due(rival)
    if next(Foe.list) == nil or Foe.busy or not State.farming or not CONFIG.Combat.HitBack or Act.busy or Quest.talking or Quest.inScene()
        or Gift.busy or coroutine.running() ~= Foe.thread or Gift.focus() or State.dungeon and (State.dungeon.sweep or State.dungeon.scroll) then return nil end -- na dungeon, o pergaminho vem antes
    local _, hum = World.character()
    return hum and not Combat.lowHealth(hum) and Foe.next(rival) or nil
end

function Foe.fight(alive, foe)
    foe = foe or Foe.due()
    local _, _, root = World.character()
    if not foe or not root then return end
    local status, at, from, name = State.status, os.clock(), root.Position, foe.player and foe.player.Name or foe.model.Name
    State.status, Foe.busy = "Revidando " .. name, true
    local ok, result = pcall(Combat.fight, { model = foe.model, hum = foe.hum, root = foe.root, dist = (foe.root.Position - from).Magnitude, other = foe.kind ~= "mob" }, 20, function()
        return alive() and foe.root.Parent ~= nil and os.clock() - at < 90 and (foe.root.Position - from).Magnitude < 120 -- fugiu: nao persegue pelo mapa
    end, true)
    Foe.busy = false
    if not ok then error(result, 0) end
    Foe.list[foe.model] = nil
    if result == "abate" then
        if foe.kind == "mob" then State.kills += 1 end
        local q = State.mode() ~= "Boss" and State.mode() ~= "Mobs" and State.quest
        if q and q.source == "contado" and not q.done and World.isNamed(foe.model, { q.mob }) then
            q.cur += 1
            if q.max and q.cur >= q.max then Quest.finish() end
        end
    else
        Foe.skip[foe.model] = os.clock() + (result == "imune" and 120 or 20)
    end
    table.insert(Foe.log, ("%s (%s) | %d golpe(s), %s | %s em %d s"):format(name, foe.kind, foe.hits, foe.how,
        result == "abate" and "derrotado" or result == "imune" and "nao toma dano" or result == "morto" and "ele venceu" or result == "parado" and "largou" or "nao deu", os.clock() - at))
    if #Foe.log > 8 then table.remove(Foe.log, 1) end
    State.status = status
end

-- Antes de falar com um NPC: se a vida esta caindo, mata os mobs em volta dele (menos boss) e volta. MEDIDO no relatorio da v32: 3 mobs perto do
-- Royal Sentry tiraram metade da vida em 7 s, com o personagem parado conversando. ask: so responde se ha quem matar.
function Quest.clear(prompt, alive, ask)
    local at, limit, fought, skip = World.promptPos(prompt), os.clock() + 90, false, {}
    while at and alive() and os.clock() < limit and (World.character()) and (ask or fought or Foe.next() or Combat.losing()) do
        if ask and Foe.next() then return true end
        while not ask and Foe.due() do
            fought = true
            Foe.fight(alive)
        end
        local list = {}
        for _, m in ipairs(Farm.foes(at, 40, skip)) do if not World.isBoss(m.model) then table.insert(list, m) end end
        if ask then return list[1] ~= nil end
        if not list[1] then break end
        fought = true
        State.status = "Matando " .. list[1].model.Name .. " antes de falar com " .. prompt.ObjectText
        local mob, hits = World.calm(list), Combat.hits
        local result = Farm.strike(mob, alive, 10)
        if result == "vida" or result == "parado" or Combat.hits == hits then break end -- nenhum golpe pegou: melhor terminar logo a conversa
        if result ~= "abate" then skip[mob.model] = os.clock() + 60 end
        task.wait(0.1)
    end
    if fought and at and alive() and (World.character()) then Move.to(at, 7, alive) end
    return fought
end

------------------------------------------------------------------------------------------------
-- Mana Dungeon: mata os NPCs, vai de sala em sala e pega o pergaminho de espirito, em qualquer lugar em que ele nasca. Quem invoca e entra e o
-- jogador. State.dungeon existe enquanto o hub esta la dentro; com ele, minijogos, cenas e recompensas ficam parados.
-- MEDIDO no relatorio da v36 (24/12/2026), dentro dela: Workspace.ManaDungeonMap, perto de Y 6000, com Map.<NN_nome> por sala (01_Sala3, 02_Sala1,
-- 03_Sala2, 04_Sala1, 06_Boss), DungeonSpawns, Chests e DungeonExit.LeaveDungeon (o prompt de sair); NPCs em Workspace.Npcs; o painel
-- Dungeon.Dungeon.Raiz.Painel, com Rotulo_Salas; e os atributos do jogador DungeonTimer (segundos) e DungeonEnemies.
------------------------------------------------------------------------------------------------
-- cells: pedacos de piso por onde passar, de CELL em CELL studs, so quando nao ha salas para seguir. seen: o que ja foi para o relatorio.
-- SWEEP: segundos que a procura do pergaminho antes da luta pode durar. MEDIDO na v37: de sala em sala sao 6 a 8 segundos.
local Dungeon = { MAP = "ManaDungeonMap", CELL = 40, FLOOR = 30, SWEEP = 150, runs = 0, kills = 0, scrolls = 0, chests = 0, log = {}, takes = {}, trail = {},
    notes = { tela = {}, npc = {}, objeto = {}, prompt = {}, bau = {}, pergaminho = {} }, seen = {} }

function Dungeon.on(d) return State.dungeon == d and Farm.alive() and CONFIG.Farm.Dungeon end

-- O painel da dungeon esta na tela? Devolve true, a conta de salas, se ela acabou e se a contagem do tesouro apareceu. "Rooms Cleared" e "Dungeon Complete" sao da wiki
-- (grimoires-era.wiki/mana-dungeon, 24/12/2026) e nao foram vistos num relatorio.
function Dungeon.hud()
    local found, cur, max, done, loot = false, nil, nil, false, false
    for _, t in ipairs(Screen.scan().texts) do
        local text = string.gsub(Logic.fold(t.Text), "^[^%a]+", "")
        if (string.sub(text, 1, 8) == "treasure" or string.sub(text, 1, 7) == "tesouro") and string.sub(Screen.path(t), 1, 8) == "Dungeon." and Screen.onScreen(t) then loot = true end
        local room = t.Name == "Rotulo_Salas" or string.find(text, "^rooms? cleared") ~= nil
        if (room or string.sub(text, 1, 16) == "dungeon complete") and Screen.onScreen(t) then
            found = true
            if room then
                local all = t.Text .. " " .. (t.Parent and not t.Parent:IsA("LayerCollector") and labelsUnder(t.Parent) or "")
                local a, b = string.match(all, "(%d+)%s*/%s*(%d+)")
                cur, max = tonumber(a or string.match(all, "%d+")), tonumber(b)
            else
                done = true
            end
        end
    end
    return found, cur, max, done or cur ~= nil and max ~= nil and max > 0 and cur >= max, loot
end

-- O mapa da dungeon, se ele estiver perto: o portao fica no mundo normal, a mais de 5000 studs dele.
function Dungeon.map(root)
    local map = workspace:FindFirstChild(Dungeon.MAP)
    local exit = map and (map:FindFirstChild("DungeonExit") or map)
    local at = exit and World.partPos(exit)
    return at and (at - root.Position).Magnitude < 3000 and math.abs(at.Y - root.Position.Y) < 800 and map or nil
end

function Dungeon.cell(pos) return pos.X // Dungeon.CELL, pos.Y // Dungeon.FLOOR, pos.Z // Dungeon.CELL end

-- Se a peca servir de piso, guarda os pontos dela por onde passar.
function Dungeon.floor(d, p)
    local cf, s, at = p.CFrame, p.Size, p.Position
    local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
    local ex = math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(l.X) * s.Z
    local ey = math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(l.Y) * s.Z
    local ez = math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(l.Z) * s.Z
    if ex < 8 or ez < 8 or ey > math.max(ex, ez) * 0.35 or ex * ez > 360000 then return end
    local y, C = (ey > 12 and at.Y or at.Y + ey / 2) + 4, Dungeon.CELL -- peca alta e a sala inteira numa malha so: vale o meio dela
    for gx = (at.X - ex / 2) // C, (at.X + ex / 2) // C do
        for gz = (at.Z - ez / 2) // C, (at.Z + ez / 2) // C do
            local key = ("%d|%d|%d"):format(gx, y // Dungeon.FLOOR, gz)
            if not d.cells[key] and d.n < 1500 then
                d.n += 1
                d.cells[key] = { pos = Vector3.new(math.clamp((gx + 0.5) * C, at.X - ex / 2, at.X + ex / 2), y, math.clamp((gz + 0.5) * C, at.Z - ez / 2, at.Z + ez / 2)) }
            end
        end
    end
end

-- Caixa em volta das pecas ja carregadas de um objeto: menor canto, maior canto e quantas sao.
function Dungeon.bounds(holder)
    local lo, hi, n
    for i, p in ipairs(holder:GetDescendants()) do
        if i % 3000 == 0 then task.wait() end
        if p:IsA("BasePart") then
            local a = p.Position
            lo = lo and Vector3.new(math.min(lo.X, a.X), math.min(lo.Y, a.Y), math.min(lo.Z, a.Z)) or a
            hi = hi and Vector3.new(math.max(hi.X, a.X), math.max(hi.Y, a.Y), math.max(hi.Z, a.Z)) or a
            n = (n or 0) + 1
        end
    end
    return lo, hi, n or 0
end

-- As salas da vez. O mapa e sorteado a cada dungeon: o numero na frente do nome da a ordem, e o lugar sai das pecas. O jogo pode carregar as pecas
-- aos poucos, entao a sala sem peca nenhuma fica para a proxima leitura.
function Dungeon.survey(d, map)
    local spawns = {}
    for _, p in ipairs(map:GetDescendants()) do
        local low = string.lower(p.Name)
        if (string.find(low, "scroll", 1, true) or string.find(low, "pergaminho", 1, true)) and (p:IsA("BasePart") or p:IsA("Model")) and not d.known[p] then
            local at = World.partPos(p) -- pode ser ele, ou so o lugar em que ele nasce: vale passar por la primeiro
            if at then
                d.known[p] = true
                table.insert(d.traces, { name = p.Name, pos = at + Vector3.new(0, 4, 0) })
                Dungeon.note("pergaminho", ("%s %s em %.0f, %.0f, %.0f"):format(p.ClassName, p:GetFullName(), at.X, at.Y, at.Z), 8)
            end
        end
        if p:IsA("BasePart") and p.Parent and (p.Parent.Name == "DungeonSpawns" or p.Parent.Parent and p.Parent.Parent.Name == "DungeonSpawns") then table.insert(spawns, p.Position) end
    end
    d.spots = spawns
    local chests = map:FindFirstChild("Chests")
    for _, c in ipairs(chests and chests:GetChildren() or {}) do
        local at, new = World.partPos(c), true
        for _, h in ipairs(d.hall) do if at and (h.pos - at).Magnitude < 40 then new = false end end
        if at and new then table.insert(d.hall, { name = "baús", hall = true, pos = at + Vector3.new(0, 4, 0) }) end
    end
    local folder = map:FindFirstChild("Map")
    for _, c in ipairs(folder and folder:GetChildren() or {}) do
        local order = tonumber(string.match(c.Name, "^(%d+)_"))
        local room = d.rooms[c.Name]
        if order and not (room and room.seen) then
            local lo, hi, n = Dungeon.bounds(c)
            if n > 0 and (not room or n > room.parts) then
                local mid = Vector3.new((lo.X + hi.X) / 2, math.min((lo.Y + hi.Y) / 2, lo.Y + 12), (lo.Z + hi.Z) / 2)
                local best, bestD -- onde o jogo faz nascer os NPCs dela: tem chao de verdade
                for _, at in ipairs(spawns) do
                    local dist = (at - mid).Magnitude
                    if at.X > lo.X and at.X < hi.X and at.Z > lo.Z and at.Z < hi.Z and at.Y > lo.Y - 10 and at.Y < hi.Y + 10 and (not best or dist < bestD) then best, bestD = at, dist end
                end
                room = room or { name = c.Name, order = order }
                room.pos, room.parts = best and best + Vector3.new(0, 4, 0) or mid, n
                if not d.rooms[c.Name] then d.roomCount += 1 end
                d.rooms[c.Name] = room
            end
        end
    end
    -- corredores: um ponto a cada 120 studs, para o jogo carregar o que houver neles
    local tunnels = {}
    for _, c in ipairs(folder and folder:GetChildren() or {}) do
        if not string.match(c.Name, "^%d+_") then
            for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then table.insert(tunnels, p) end end
        end
    end
    if #tunnels ~= d.tunnelParts then
        d.tunnelParts = #tunnels
        for _, p in ipairs(tunnels) do
            local new = #d.tunnels < 40
            for _, t in ipairs(new and d.tunnels or {}) do if (t.pos - p.Position).Magnitude < 120 then new = false; break end end
            if new then table.insert(d.tunnels, { name = "corredor", tunnel = true, pos = p.Position }) end
        end
    end
    local lo, hi, n = Dungeon.bounds(map)
    if n > 0 then
        d.lo = d.lo and Vector3.new(math.min(d.lo.X, lo.X), math.min(d.lo.Y, lo.Y), math.min(d.lo.Z, lo.Z)) or lo
        d.hi = d.hi and Vector3.new(math.max(d.hi.X, hi.X), math.max(d.hi.Y, hi.Y), math.max(d.hi.Z, hi.Z)) or hi
    end
    return n
end

-- Le o que ja carregou. Com o mapa da dungeon, as salas; sem ele, o piso que estiver em volta do personagem.
function Dungeon.scan(d, root)
    if os.clock() - d.scanAt < 4 then return end
    d.scanAt = os.clock()
    local map = Dungeon.map(root)
    if map and Dungeon.survey(d, map) > 0 then
        d.loose = nil
        if d.roomCount > 0 then return end
        for _, p in ipairs(map:GetDescendants()) do
            if p:IsA("BasePart") and not d.known[p] and (p.Position - root.Position).Magnitude < 600 then d.known[p] = true; Dungeon.floor(d, p) end
        end
    elseif not d.lo then
        d.loose = true
        local ok, parts = pcall(workspace.GetPartBoundsInRadius, workspace, root.Position, 150)
        for _, p in ipairs(ok and parts or {}) do
            local model = p:FindFirstAncestorOfClass("Model")
            if p.Anchored and not d.known[p] and not (model and model:FindFirstChildOfClass("Humanoid")) and math.abs(p.Position.Y - d.from.Y) < 80 and (p.Position - d.from).Magnitude < 900 then
                d.known[p] = true
                Dungeon.floor(d, p)
            end
        end
    end
end

-- Este ponto fica na dungeon? extra: folga em volta do mapa dela.
function Dungeon.near(d, pos, extra)
    if d.lo then
        extra = extra or 60
        return pos.X > d.lo.X - extra and pos.X < d.hi.X + extra and pos.Y > d.lo.Y - extra and pos.Y < d.hi.Y + extra and pos.Z > d.lo.Z - extra and pos.Z < d.hi.Z + extra
    end
    local x, y, z = Dungeon.cell(pos)
    for dx = -1, 1 do
        for dy = -1, 1 do
            for dz = -1, 1 do if d.cells[("%d|%d|%d"):format(x + dx, y + dy, z + dz)] then return true end end
        end
    end
    return false
end

-- Marca o piso que ja foi visto do ponto onde ele esta.
function Dungeon.pass(d, pos)
    for _, c in pairs(d.cells) do
        if not c.seen and flatDist(c.pos, pos) < 30 and math.abs(c.pos.Y - pos.Y) < 40 then c.seen = true; d.passed += 1 end
    end
end

function Dungeon.enter(root, forced)
    local now = os.clock()
    local d = { at = now, from = root.Position, forced = forced, hudAt = forced and -999 or now, inAt = now, scanAt = -99, lookAt = -99, sampleAt = -99, scrollAt = -99,
        cells = {}, n = 0, passed = 0, rooms = {}, roomCount = 0, known = setmetatable({}, { __mode = "k" }), skip = {}, laps = 0, lapAt = now, kills = 0, took = {},
        hall = {}, tunnels = {}, tunnelParts = 0, chests = 0, chestAt = -99, tries = {}, traces = {}, sweep = CONFIG.Farm.ScrollFirst and {} or nil }
    State.dungeon, State.hint = d, nil
    Dungeon.runs += 1
    Dungeon.trail = {}
    notify(d.sweep and "Mana Dungeon: procurando o pergaminho antes de lutar." or "Mana Dungeon: matando os NPCs e procurando o pergaminho.")
    return d
end
function Dungeon.leave(d, why)
    State.dungeon = nil
    if d.paidAt then why ..= (" %d s depois do bau do fim"):format(os.clock() - d.paidAt) end
    Move.stop()
    table.insert(Dungeon.log, ("%d min | salas %s | %d NPCs mortos | %s, %d volta(s) | %d bau(s)%s | pergaminho: %s | %s"):format((os.clock() - d.at) / 60, Dungeon.count(d), d.kills,
        Dungeon.path(d), d.laps, d.chests, d.late and (d.paid and ", o do fim aberto" or ", o do fim nao") or "", #d.took > 0 and table.concat(d.took, ", ") or "nenhum", why) .. Dungeon.hunted(d))
    if #Dungeon.log > 5 then table.remove(Dungeon.log, 1) end
end
function Dungeon.count(d) return d.cur and ("%d/%s"):format(d.cur, d.max or d.roomCount > 0 and d.roomCount or "?") or "nao li" end
function Dungeon.path(d)
    if d.roomCount == 0 then return ("passou por %d de %d pontos do piso%s"):format(d.passed, d.n, d.loose and " (sem achar o mapa dela)" or "") end
    local n = 0
    for _, r in pairs(d.rooms) do if r.seen then n += 1 end end
    local side = 0
    for _, t in ipairs(d.tunnels) do if t.seen then side += 1 end end
    return ("visitou %d de %d salas e %d de %d pontos dos corredores"):format(n, d.roomCount, side, #d.tunnels)
end

-- Continua la dentro? Com o mapa lido, vale estar dentro dele. Sem o mapa, valem o painel e o piso em volta.
function Dungeon.inside(d, root)
    local now = os.clock()
    local seen, cur, max, done, loot = Dungeon.hud()
    if seen then d.hudAt = now end
    if cur then d.cur, d.max = cur, max end
    if done then d.doneAt = d.doneAt or now end
    if LocalPlayer:GetAttribute("DungeonPhase") == "Treasure" and (d.cur and d.max and d.cur >= d.max or not d.cur and now - d.at > 20) then loot = true end -- o atributo pode ter sobrado da anterior
    if (done or loot) and not d.late then
        d.late = true -- os baus que estavam trancados podem abrir agora
        for inst, till in pairs(d.skip) do if till < math.huge then d.skip[inst] = nil end end
    end
    if d.lo then
        if Dungeon.near(d, root.Position, 300) then d.inAt = now
        elseif not Dungeon.near(d, root.Position, 1500) then return false end -- levado para fora: MEDIDO na v41, logo depois do bau do fim
        return now - d.inAt < 3
    end
    if Move.warpAt and Move.warpAt > math.max(d.at, d.hudAt) and now - Move.warpAt > 2 then return false end -- foi levado embora e o painel nao voltou
    if now - d.hudAt < 15 then return true end
    if now - d.at > 2400 or Dungeon.outside(root.Position) then return false end
    if d.hudAt > 0 and now - d.hudAt > 180 then return false end
    if now - d.at < 20 or Dungeon.near(d, root.Position) then return true end
    d.scanAt = -99 -- voou direto para um lugar que ainda nao tinha lido
    Dungeon.scan(d, root)
    return Dungeon.near(d, root.Position)
end

-- NPC de missao por perto: isso e o mapa normal.
function Dungeon.outside(pos)
    local f = workspace:FindFirstChild(NAMES.Givers, true)
    for _, npc in ipairs(f and f:GetChildren() or {}) do
        local at = World.partPos(npc)
        if at and (at - pos).Magnitude < 150 then return npc.Name end
    end
    return nil
end

-- O nome do pergaminho, se este prompt ou objeto clicavel for um. MEDIDO num deles: "Gnome Scroll" e "Take".
function Dungeon.scrollName(inst)
    local prompt = inst:IsA("ProximityPrompt")
    local label = prompt and Logic.trim(inst.ObjectText .. " " .. inst.ActionText) or ""
    if label ~= "" and not Logic.isSafeButton(label) then return nil end
    local text = Logic.fold(label)
    if string.find(text, "scroll", 1, true) or string.find(text, "pergaminho", 1, true) then return inst.ObjectText ~= "" and inst.ObjectText or label end
    local up = inst
    for _ = 1, 4 do
        if not up or up == workspace then break end
        local name = string.lower(up.Name)
        if string.find(name, "scroll", 1, true) or string.find(name, "pergaminho", 1, true) then return up.Name end
        up = up.Parent
    end
    return nil
end
function Dungeon.scroll(d)
    if os.clock() - d.scrollAt < 0.2 then return d.scroll end
    d.scrollAt, d.scroll = os.clock(), Dungeon.findScroll(d)
    if d.scroll and not d.first then
        d.first = ("%s visto %d s depois de entrar, %s, a %d studs, salas %s, em %s"):format(d.scroll.name, os.clock() - d.at, d.sweep and "antes da luta" or "ja lutando", d.scroll.dist, Dungeon.count(d),
            d.scroll.inst:GetFullName())
    end
    return d.scroll
end
function Dungeon.findScroll(d)
    local _, _, root = World.character()
    local best
    for _, list in ipairs(root and { World.prompts, World.clicks } or {}) do
        for inst in pairs(list) do
            if (d.skip[inst] or 0) <= os.clock() and (list == World.clicks or inst.Enabled) then
                local name = Dungeon.scrollName(inst)
                local pos = name and World.promptPos(inst)
                local dist = pos and (pos - root.Position).Magnitude
                if dist and (not best or dist < best.dist) and (dist < 300 or Dungeon.near(d, pos)) then
                    local model = inst:FindFirstAncestorOfClass("Model")
                    if not (model and World.isPlayer(model)) then best = { inst = inst, name = name, pos = pos, dist = dist, click = list == World.clicks } end
                end
            end
        end
        if best then return best end
    end
    return nil
end

-- O NPC vivo mais perto que esteja na dungeon. MEDIDO: Bandit, Bandit Mage e Bandit Brute, em Workspace.Npcs.
-- Baus. O da sala dos baus so conta depois de limpar tudo; o das salas, quando esta perto.
function Dungeon.chestName(inst)
    local prompt = inst:IsA("ProximityPrompt")
    local label = prompt and Logic.trim(inst.ObjectText .. " " .. inst.ActionText) or ""
    if label ~= "" and not Logic.isSafeButton(label) or Dungeon.scrollName(inst) then return nil end
    local names, up = { label }, inst
    for _ = 1, 4 do
        if not up or up == workspace then break end
        table.insert(names, up.Name)
        up = up.Parent
    end
    local text = " " .. Logic.fold(table.concat(names, " ")) .. " "
    for _, w in ipairs({ "chest", "treasure", "tesouro", " bau " }) do
        if string.find(text, w, 1, true) then return prompt and inst.ObjectText ~= "" and inst.ObjectText or "Chest" end
    end
    return nil
end

-- De quem e o bau, pelo nome ou numero do player em qualquer texto, valor ou atributo dele: "meu", "de outro", ou nil se nao diz. Devolve tambem o que leu.
function Dungeon.owner(inst)
    local box = inst.Parent
    for _ = 1, 4 do
        local up = box and box.Parent
        if not up or up == workspace or up.Name == Dungeon.MAP or not (up:IsA("Model") or up:IsA("BasePart")) then break end
        box = up
    end
    if not box then return nil, "" end
    local words = { box.Name }
    if inst:IsA("ProximityPrompt") then table.insert(words, inst.ObjectText) end
    local function values(x) for k, v in pairs(x:GetAttributes()) do table.insert(words, k .. "=" .. tostring(v)) end end
    values(box)
    values(inst)
    for _, t in ipairs(box:GetDescendants()) do
        if t:IsA("TextLabel") then table.insert(words, t.Text)
        elseif t:IsA("ValueBase") then table.insert(words, t.Name .. "=" .. tostring(t.Value)) end
    end
    local text = table.concat(words, " ; ")
    local low = string.lower(text)
    local function named(p)
        for _, n in ipairs({ p.Name, p.DisplayName, tostring(p.UserId) }) do
            if type(n) == "string" and #n >= 3 and string.find(low, string.lower(n), 1, true) then return true end
        end
        return false
    end
    if named(LocalPlayer) then return "meu", text end
    for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and named(p) then return "de outro", text end end
    return nil, text
end

function Dungeon.chest(d)
    if os.clock() - d.chestAt >= 0.4 then d.chestAt, d.box = os.clock(), Dungeon.findChest(d) end
    return d.box
end
function Dungeon.findChest(d)
    local _, _, root = World.character()
    local best
    for _, list in ipairs(root and { World.prompts, World.clicks } or {}) do
        for inst in pairs(list) do
            local pos = (list == World.clicks or inst.Enabled) and World.promptPos(inst)
            local dist = pos and (pos - root.Position).Magnitude
            local name = dist and (Dungeon.near(d, pos) or d.loose and dist < 300) and Dungeon.chestName(inst)
            if name then
                local owner, text = Dungeon.owner(inst)
                Dungeon.note("bau", ("%s | %s | %s | %s"):format(inst:GetFullName(), owner or "sem dono", d.late and "no fim" or "antes do fim", string.sub(text, 1, 120)), 10)
                local rank = owner == "meu" and dist - 1e5 or dist
                if (d.skip[inst] or 0) <= os.clock() and owner ~= "de outro" and (d.late or d.hallAt or dist < 200) and (not best or rank < best.rank) then
                    best = { inst = inst, name = name, pos = pos, dist = dist, rank = rank, chest = true, owner = owner, click = list == World.clicks }
                end
            end
        end
        if best then return best end
    end
    return nil
end

function Dungeon.mob(d, root)
    local best
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and (State.skipMob[model] or 0) <= os.clock() and not World.isPlayer(model) then
            local r = World.rootOf(model)
            local dist = r and (r.Position - root.Position).Magnitude
            if dist and (not best or dist < best.dist)
                and (Dungeon.near(d, r.Position) or dist < 300 and string.find(string.lower(model.Name), "bandit", 1, true))
                and (World.hostile(model) or model:FindFirstAncestor(Dungeon.MAP)) and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
                best = { model = model, hum = hum, root = r, dist = dist }
            end
        end
    end
    return best
end

-- Opcoes numeradas na tela: a conversa do espirito. asked: as que ja estavam la antes de pegar o pergaminho.
function Dungeon.questions(skip)
    local out = {}
    Screen.scan()
    for _, c in ipairs(Screen.choices()) do if c.digit and not (skip and skip[c.gui]) then out[c.gui] = true end end
    return out
end
-- Depois de pegar: se o espirito perguntar alguma coisa, fica parado ali e deixa a resposta para o jogador.
function Dungeon.asking(d)
    if not d.askTill or os.clock() > d.askTill then return false end
    if next(Dungeon.questions(d.asked)) == nil then return false end
    if not d.askAt then
        d.askAt, d.askTill = os.clock(), os.clock() + 300
        d.took[#d.took] ..= " (o espirito perguntou)"
        notify("O espírito está perguntando. Responda você: uma resposta errada destrói o pergaminho.")
    end
    State.status, State.hint = "Mana Dungeon: esperando você responder", "Uma resposta errada destrói o pergaminho, então o hub não responde."
    Move.stay()
    task.wait(0.3)
    return true
end

function Dungeon.take(d, s)
    local inst = s.inst
    State.status, State.hint, d.scrollAt = "Mana Dungeon: " .. (s.chest and "abrindo o baú" or "pegando " .. s.name), nil, -99
    local function alive() return Dungeon.on(d) and inst.Parent ~= nil and not (s.chest and Dungeon.scroll(d)) end -- o pergaminho vem antes do bau
    local reach = s.click and 5 or math.clamp(inst.MaxActivationDistance * 0.6, 3, 5)
    local got = Move.to(s.pos, reach, alive, false, true)
    if not got then
        d.skip[inst], d.chestAt = os.clock() + 5, -99
        return
    end
    Move.stay()
    if s.chest and d.late and s.owner == "meu" then -- MEDIDO na v41: logo depois deste bau ele ja estava fora. Ultima olhada na sala do tesouro
        local limit = os.clock() + 1.5
        while alive() and os.clock() < limit do task.wait(0.1) end
        if not alive() then return end
    end
    d.asked = Dungeon.questions()
    local fired, how, n, path = false, nil, 0, inst:GetFullName()
    local c = not s.click and inst.Triggered:Connect(function() fired = true end)
    local function gone() return not inst.Parent or not inst:IsDescendantOf(workspace) or not s.click and not inst.Enabled end
    local exp, yens = LocalPlayer:GetAttribute("Exp"), LocalPlayer:GetAttribute("Yens")
    local function paid() -- o bau pode continuar la depois de aberto: ai vale o premio que entrou
        if not s.chest then return false end
        local e, y = LocalPlayer:GetAttribute("Exp"), LocalPlayer:GetAttribute("Yens")
        return type(e) == "number" and type(exp) == "number" and e > exp or type(y) == "number" and type(yens) == "number" and y > yens
    end
    while n < (s.chest and 3 or 6) and not gone() and not paid() and Dungeon.on(d) do
        n += 1
        if not s.click then
            how = Input.start(inst, n)
        elseif type(fireclickdetector) == "function" then
            Broom.dismount()
            fireclickdetector(inst)
            how = "clique no objeto"
        end
        local limit = os.clock() + 1.2
        while not gone() and not paid() and os.clock() < limit do task.wait(0.05) end
    end
    if c then c:Disconnect() end
    local ok = n > 0 and (gone() or paid())
    if ok and s.chest then
        d.chests += 1
        Dungeon.chests += 1
        d.skip[inst] = math.huge
        if d.late then d.paid, d.paidAt = true, os.clock() end
        notify("Abri um baú da dungeon.")
    elseif s.chest then
        d.tries[inst] = (d.tries[inst] or 0) + (d.late and 1 or 0)
        d.skip[inst] = d.tries[inst] >= 4 and math.huge or os.clock() + (d.late and 6 or 120)
    elseif ok then
        table.insert(d.took, s.name)
        Dungeon.scrolls += 1
        d.askAt, d.askTill = nil, os.clock() + 8
        notify("Peguei o " .. s.name .. ".")
        while Dungeon.on(d) and os.clock() < d.askTill - 5.5 and next(Dungeon.questions(d.asked)) == nil do task.wait(0.1) end
    else
        d.skip[inst] = os.clock() + 15
    end
    d.chestAt = -99
    table.insert(Dungeon.takes, ("%s%s | %s | em %s | apertou %d vez(es), %s | %s"):format(s.name, s.chest and (" (bau %s)"):format(s.owner or "sem dono") or "", s.click and "clique" or ("'%s'"):format(inst.ActionText), path, n,
        how or "nada", ok and (not gone() and "o premio entrou" or fired and "aceito, e sumiu" or "sumiu") or n == 0 and "sumiu antes de apertar" or "continua la"))
    if #Dungeon.takes > 8 then table.remove(Dungeon.takes, 1) end
    d.scrollAt = -99
    Move.stop()
end

function Dungeon.fight(d, m)
    local function alive() return Dungeon.on(d) and Dungeon.scroll(d) == nil end -- apareceu o pergaminho: ele vem primeiro, so um player pode pegar
    State.status, State.hint = "Mana Dungeon: lutando com " .. m.model.Name, nil
    if m.dist > 25 and not Move.to(m.root.Position, 12, alive) then
        if alive() then State.skipMob[m.model] = os.clock() + 15 end
        return
    end
    local result = Combat.fight(m, World.isBoss(m.model) and 300 or 60, alive, true)
    if result == "abate" then
        State.kills += 1
        d.kills += 1
        Dungeon.kills += 1
    elseif result == "tempo" or result == "imune" then
        State.skipMob[m.model] = os.clock() + 30
    end
end

-- Antes de lutar: uma passada pelas salas, na ordem, e pelos corredores que sobrarem, so atras do pergaminho. Perto dele o jogo carrega o que houver em cada
-- lugar; Dungeon.scroll ja olha a dungeon inteira a cada volta. Terminou sem achar: volta para a primeira sala e a luta segue a ordem de sempre.
function Dungeon.unswept(d, root)
    for _, t in ipairs(d.traces) do if not t.swept then return t end end
    local best, bestD
    for _, r in pairs(d.rooms) do if not r.swept and (not best or r.order < best.order) then best = r end end
    if best then return best end
    for _, t in ipairs(d.tunnels) do
        local dist = not t.swept and (t.pos - root.Position).Magnitude
        if dist and (not best or dist < bestD) then best, bestD = t, dist end
    end
    return best
end
function Dungeon.search(d, root)
    local w = d.sweep
    if not w then return false end
    local now = os.clock()
    if not w.at then
        local ok, stream = pcall(function() return workspace.StreamingEnabled end)
        w.at, w.stream, w.whole, w.places = now, ok and tostring(stream) or "nao li", 0, 0
        for _, r in pairs(d.rooms) do if r.parts > 0 then w.whole += 1 end end
    end
    if w.back then -- nada: para a primeira sala, sem parar nos NPCs do caminho
        State.status = "Mana Dungeon: sem pergaminho por enquanto, voltando para a primeira sala"
        Move.to(w.back.pos, 8, function()
            local _, _, r = World.character()
            return r ~= nil and Dungeon.on(d) and Dungeon.scroll(d) == nil and Dungeon.inside(d, r)
        end)
        if Dungeon.on(d) and Dungeon.scroll(d) == nil then d.sweep = nil end
        return true
    end
    local spot = Dungeon.unswept(d, root)
    if not spot and d.roomCount > 0 and not w.last then -- a ultima leitura do mapa pode ter ate 4 segundos
        w.last, d.scanAt = true, -99
        Dungeon.scan(d, root)
        spot = Dungeon.unswept(d, root)
    end
    local whole = w.stream == "false" and now - w.at > 3 -- o jogo manda tudo de uma vez: ja olhou a dungeon inteira
    if #d.took > 0 or d.late or d.loose or whole or now - w.at > Dungeon.SWEEP or not spot and (d.roomCount > 0 or now - w.at > 5) then
        w.npcs = 0
        for hum in pairs(World.humanoids) do
            local r = hum.Health > 0 and hum.Parent and not World.isPlayer(hum.Parent) and World.rootOf(hum.Parent)
            if r and Dungeon.near(d, r.Position) then w.npcs += 1 end
        end
        d.swept = ("StreamingEnabled %s, %d sala(s) com pecas na entrada e %d no fim, passou por %d lugar(es) em %d s, %d NPC(s) vivos no fim"):format(w.stream, w.whole, d.roomCount, w.places, now - w.at, w.npcs)
        for _, r in pairs(d.rooms) do if not w.back or r.order < w.back.order then w.back = r end end
        if not w.back or d.late or w.places == 0 then d.sweep = nil end
        return d.sweep ~= nil
    end
    State.status, State.hint = "Mana Dungeon: procurando o pergaminho antes de lutar" .. (spot and spot.order and " (sala " .. spot.name .. ")" or ""), nil
    if not spot then Farm.wait(0.3); return true end
    local stop = false
    local function go()
        if not Dungeon.on(d) or stop then return false end
        if os.clock() - d.lookAt > 0.25 then
            d.lookAt = os.clock()
            local _, _, r = World.character()
            if not r then return false end
            for _, t in ipairs(d.tunnels) do if (t.pos - r.Position).Magnitude < 150 then t.swept = true end end
            Dungeon.scan(d, r)
            stop = Dungeon.scroll(d) ~= nil or not Dungeon.inside(d, r) or d.late == true or os.clock() - w.at > Dungeon.SWEEP
        end
        return not stop
    end
    Move.to(spot.pos, spot.order and 20 or 25, go)
    local limit = os.clock() + 0.6 -- o que houver aqui pode chegar um instante depois
    while os.clock() < limit and go() do task.wait(0.1) end
    if stop or not Dungeon.on(d) then return true end
    spot.swept = true -- chegou, ou nao deu para chegar: segue para o proximo
    w.places += 1
    return true
end
-- Para o relatorio: quando e onde ele apareceu, e o que a passada achou carregado.
function Dungeon.hunted(d)
    return (d.first and " | " .. d.first or "") .. (d.swept and " | passada: " .. d.swept or "")
end

-- Para onde ir sem NPC a vista: a proxima sala, na ordem do numero; sem salas, o pedaco de piso mais perto que ele ainda nao viu. Vistos todos,
-- comeca outra volta: NPC e pergaminho podem ter nascido depois.
function Dungeon.next(d, root)
    local best, bestD
    local last -- a ultima sala, a do boss: o tesouro fica depois dela
    for _, r in pairs(d.rooms) do if not last or r.order > last.order then last = r end end
    local function near(list, from)
        local at, far
        for _, h in ipairs(list) do
            local dist = not h.seen and (h.pos - from).Magnitude
            if dist and (not at or dist < far) then at, far = h, dist end
        end
        return at, far
    end
    local function hall() -- onde ficam os baus do fim
        if d.paid then return nil end
        local at, far = near(d.hall, last and last.pos or root.Position)
        if at then at.wait = far < 500 and 8 or 1.5 end -- o bau dele pode demorar a aparecer
        return at
    end
    if d.late and hall() then return hall() end -- a contagem do tesouro e curta
    for _, r in pairs(d.rooms) do
        if not r.seen and (not best or r.order < bestD) then best, bestD = r, r.order end
    end
    if best then return best end
    if d.roomCount > 0 and hall() then -- passou por todas e a tela nao disse que acabou
        d.hallAt = os.clock()
        return hall()
    end
    local side = (d.late or d.hallAt) and near(d.tunnels, root.Position)
    if side then return side end
    if d.roomCount == 0 then
        for _, c in pairs(d.cells) do
            local dist = not c.seen and flatDist(c.pos, root.Position) + 2 * math.abs(c.pos.Y - root.Position.Y)
            if dist and dist < 700 and (not best or dist < bestD) then best, bestD = c, dist end
        end
        if best or d.n == 0 then return best end
    end
    if os.clock() - d.lapAt < 5 then return nil end
    d.laps, d.lapAt, d.passed = d.laps + 1, os.clock(), 0
    for _, c in pairs(d.cells) do c.seen = nil end
    for _, r in pairs(d.rooms) do r.seen = nil end
    for _, h in ipairs(d.hall) do h.seen = nil end
    for _, t in ipairs(d.tunnels) do t.seen = nil end
    return nil
end
function Dungeon.explore(d, root)
    local spot = Dungeon.next(d, root)
    State.status = "Mana Dungeon: " .. (spot and spot.name and not spot.tunnel and "indo para a sala " .. (spot.hall and "dos baús" or spot.name) or "procurando") .. (d.cur and (" (salas %s)"):format(Dungeon.count(d)) or "")
    if not spot then
        State.hint = d.n == 0 and d.roomCount == 0 and "Ainda não achei o chão da dungeon. Ande um pouco dentro dela." or nil
        Farm.wait(0.5)
        return
    end
    State.hint = d.loose and d.forced and "Não reconheci a dungeon. Se você não está nela, aperte Parar a dungeon na aba Boss." or nil
    local stop, from, at = false, flatDist(root.Position, spot.pos), os.clock()
    local function go()
        if not Dungeon.on(d) or stop then return false end
        if os.clock() - d.lookAt > 0.25 then
            d.lookAt = os.clock()
            local _, _, r = World.character()
            if not r then return false end
            Dungeon.pass(d, r.Position)
            Dungeon.scan(d, r)
            stop = Dungeon.scroll(d) ~= nil or Dungeon.chest(d) ~= nil or not d.late and Dungeon.mob(d, r) ~= nil or not Dungeon.inside(d, r)
        end
        return true
    end
    local ok = Move.to(spot.pos, spot.tunnel and 25 or 8, go)
    if spot.name and not spot.tunnel and ok and not stop then -- os NPCs podem nascer so com ele la dentro
        local limit = os.clock() + (d.late and spot.wait or 1.5)
        while os.clock() < limit and go() and not stop do task.wait(0.1) end
    end
    if stop or not Dungeon.on(d) or spot.seen then return end
    spot.seen = true -- chegou, ou nao deu para chegar: segue para o proximo
    if not spot.name then d.passed += 1 end
    if not spot.name or spot.tunnel then return end
    table.insert(Dungeon.trail, ("%s: %d studs em %d s, %s, salas %s, inimigos %s"):format(spot.name, from, os.clock() - at, ok and "chegou" or "nao chegou", Dungeon.count(d),
        tostring(LocalPlayer:GetAttribute("DungeonEnemies"))))
    if #Dungeon.trail > 14 then table.remove(Dungeon.trail, 1) end
end

-- Acabou, e os 2 minutos do tesouro passaram sem o jogo tirar ele de la: sai pelo prompt da saida (ou pelo botao da tela), para voltar ao farm.
function Dungeon.exit(d)
    if not d.doneAt or os.clock() - d.doneAt < 150 or os.clock() - (d.exitAt or -99) < 5 then return false end
    d.exitAt, d.exits = os.clock(), (d.exits or 0) + 1
    local btn = Screen.findButton({ "leave dungeon" })
    if btn then Input.press(btn); return true end
    local map = workspace:FindFirstChild(Dungeon.MAP)
    local door = map and map:FindFirstChild("DungeonExit")
    local prompt = door and door:FindFirstChildWhichIsA("ProximityPrompt", true)
    local pos = prompt and World.promptPos(prompt)
    if not pos then return false end
    State.status = "Mana Dungeon: saindo"
    if Move.to(pos, 6, function() return Dungeon.on(d) and Dungeon.scroll(d) == nil end) then
        Move.stay()
        Input.start(prompt, d.exits)
        task.wait(2)
    end
    return true
end

-- Para o relatorio: o que o jogo mostra la dentro. Cada linha entra uma vez.
function Dungeon.note(kind, line, max)
    local list = Dungeon.notes[kind]
    if Dungeon.seen[kind .. line] or #list >= (max or 12) then return end
    Dungeon.seen[kind .. line] = true
    table.insert(list, line)
end
function Dungeon.sample(d, root)
    if os.clock() - d.sampleAt < 4 then return end
    d.sampleAt = os.clock()
    for _, t in ipairs(Screen.scan().texts) do
        local path = Screen.path(t)
        local panel = string.sub(path, 1, 8) == "Dungeon."
        local text = Logic.fold(t.Text)
        for _, w in ipairs(panel and { "" } or { "room", "treasure", "tesouro", "dungeon", "scroll", "pergaminho", "corridor", "spirit", "espirito", "chest", "bau", "reward" }) do
            if string.find(text, w, 1, true) and #text < 90 and Screen.onScreen(t) then
                Dungeon.note("tela", ("'%s' em %s"):format(string.gsub(t.Text, "%d+", "N"), path), 16)
                break
            end
        end
    end
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        local r = model and model:IsA("Model") and not World.isPlayer(model) and World.rootOf(model)
        if r and (r.Position - root.Position).Magnitude < 300 then
            Dungeon.note("npc", ("%s | nivel %s | %s"):format(model.Name, tostring(model:GetAttribute("MobLevel")), model.Parent and model.Parent:GetFullName() or "?"))
        end
    end
    for prompt in pairs(World.prompts) do
        local pos = World.promptPos(prompt)
        if pos and (pos - root.Position).Magnitude < 1500 then
            Dungeon.note("prompt", ("'%s' '%s' | %s"):format(prompt.ObjectText, prompt.ActionText, prompt:GetFullName()))
        end
    end
    local map = workspace:FindFirstChild(Dungeon.MAP)
    local folder = map and map:FindFirstChild("Map")
    for _, c in ipairs(folder and folder:GetChildren() or {}) do Dungeon.note("objeto", ("%s %s"):format(c.ClassName, c.Name), 16) end
end

-- Um passo la dentro. false: ele nao esta na dungeon, o farm segue normal.
function Dungeon.step(root)
    local d = State.dungeon
    if not CONFIG.Farm.Dungeon then
        if d then Dungeon.leave(d, "desligada no hub") end
        return false
    end
    if not d then
        local seen = Dungeon.map(root) ~= nil and (Dungeon.hud() or (tonumber(LocalPlayer:GetAttribute("DungeonTimer")) or 0) > 0) -- so o painel nao prova que ele esta la
        if not seen then return false end
        d = Dungeon.enter(root)
    end
    Dungeon.scan(d, root)
    if not Dungeon.inside(d, root) then
        Dungeon.leave(d, "saiu")
        return false
    end
    Dungeon.sample(d, root)
    Dungeon.pass(d, root.Position)
    if Dungeon.asking(d) then return true end
    local s = Dungeon.scroll(d)
    if s then
        Dungeon.take(d, s)
        return true
    end
    if Dungeon.search(d, root) then return true end
    local m = Dungeon.mob(d, root)
    local box = (d.late or not m) and Dungeon.chest(d)
    if box then Dungeon.take(d, box) elseif m then Dungeon.fight(d, m) elseif not Dungeon.exit(d) then Dungeon.explore(d, root) end
    return true
end

-- O botao do hub: comeca quando a dungeon nao for reconhecida, e encerra a que estiver em andamento.
function Dungeon.toggle()
    local _, _, root = World.character()
    local d = State.dungeon
    if d and State.farming then -- para o farm todo: sem isso ele voaria da dungeon para a missao. Ligou de novo, continua de onde estava
        Farm.set(false)
        if not d.lo then Dungeon.leave(d, "parada pelo botao") end
        return
    end
    if not root then return end
    local npc = not Dungeon.hud() and not Dungeon.map(root) and Dungeon.outside(root.Position)
    if npc then
        State.hint = "Você está fora da dungeon, perto de " .. npc .. ". Entre nela e aperte de novo."
        notify(State.hint)
        return
    end
    CONFIG.Farm.Dungeon = true
    markDirty()
    if not d then Dungeon.enter(root, true) end
    Farm.set(true)
end

------------------------------------------------------------------------------------------------
-- Minerar: vai na jazida marcada mais perto, bate com a picareta ate ela quebrar e segue para a proxima. Os nomes, a lista de tipos e o que foi medido
-- ficam junto de World.track e no topo do arquivo.
------------------------------------------------------------------------------------------------
function Mine.label(kind)
    for _, k in ipairs(Mine.KINDS) do if k[1] == kind then return k[2] end end
    return kind
end

-- Vem marcado sem o jogador tocar? Os que ele pediu, e o que o jogo chama de Rare para cima; sem a raridade lida, tudo que nao e dos comuns.
function Mine.rare(kind)
    if Mine.RARE[kind] or Mine.PLAIN[kind] then return Mine.RARE[kind] == true end
    local st = Hunt.stats[Logic.key(kind .. " Ore")] or Hunt.stats[Logic.key(kind)]
    return not (st and st.rarity and (st.rarity == "Common" or st.rarity == "Uncommon"))
end
function Mine.on(kind)
    local own = CONFIG.Farm.Ores[kind]
    if own ~= nil then return own end
    return Mine.rare(kind)
end
function Mine.toggle(kind)
    CONFIG.Farm.Ores[kind] = not Mine.on(kind)
    Mine.kindRest[kind], Mine.kindFails[kind] = nil, nil
    markDirty()
end

-- Vida da jazida, de onde o jogo mostrar: Humanoid, atributo, valor solto ou a placa ("70/110"). nil: nao achei.
function Mine.hp(inst)
    local left = tonumber(inst:GetAttribute("MiningHealth")) -- MEDIDO; ela tem tambem Health, com o mesmo numero
    if left then return math.min(left, tonumber(inst:GetAttribute("Health")) or left), tonumber(inst:GetAttribute("MiningMaxHealth")) end
    for k, v in pairs(inst:GetAttributes()) do
        local n = type(v) == "number" and string.lower(k)
        if n == "health" or n == "hp" or n == "currenthealth" or n == "hitsleft" or n == "durability" then return v end
    end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("Humanoid") then return d.Health, d.MaxHealth end
        local n = d:IsA("ValueBase") and string.lower(d.Name)
        if (n == "health" or n == "hp") and tonumber(d.Value) then return tonumber(d.Value) end
        if d:IsA("TextLabel") then
            local cur, max = Logic.vital(d.Text)
            if cur then return cur, max end
        end
    end
    return nil
end

-- Prompt da propria jazida; o de comprar ("Iron Ore" numa banca) nao conta.
function Mine.prompt(inst)
    for _, d in ipairs(inst:GetDescendants()) do if d:IsA("ProximityPrompt") and not World.isTrade(d) then return d end end
    return nil
end

-- Ainda da para bater nela? Jazida quebrada pode sumir do mapa, ficar invisivel, zerar a vida ou so mudar um atributo.
function Mine.alive(inst)
    if not inst:IsDescendantOf(workspace) then return false end
    local hp, active = Mine.hp(inst), inst:GetAttribute("MiningActive")
    if hp and hp <= 0 or active == false then return false end
    if active == true then return true end
    for k, v in pairs(inst:GetAttributes()) do
        local n = string.lower(k)
        if v == true and (n == "mined" or n == "depleted" or n == "broken" or n == "destroyed" or n == "respawning" or n == "empty") then return false end
        if v == false and (n == "active" or n == "available" or n == "alive" or n == "canmine") then return false end
    end
    if inst:IsA("BasePart") and inst.Transparency < 1 then return true end
    for _, d in ipairs(inst:GetDescendants()) do if d:IsA("BasePart") and d.Transparency < 1 then return true end end
    return false
end

-- O que diz que um objeto e jazida, alem do nome. nil: nada.
function Mine.why(inst)
    if Mine.hp(inst) then return "vida" end
    local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
    for _, t in ipairs(ok and type(tags) == "table" and tags or {}) do if Mine.isHome(t) then return "tag " .. t end end
    local p = inst.Parent
    while p and p ~= workspace do
        if World.homes[p] then return "pasta " .. p.Name end
        p = p.Parent
    end
    return Mine.prompt(inst) and "prompt" or nil
end

-- Le um candidato uma vez a cada 10 a 15 segundos: que minerio e, e se e jazida (ok). hint: o tipo, quando quem diz e a pasta, a tag ou a placa.
function Mine.look(inst, hint)
    local c = Mine.info[inst]
    if c and os.clock() < c.till and (c.kind or not hint) then return c end
    local kind, node = Mine.kindOf(inst.Name)
    local ore = inst:GetAttribute("MiningOre") -- MEDIDO: Workspace.OpenWorld.Ores.OreSpot, MiningOre=Silver
    if type(ore) == "string" and ore ~= "" then kind, node = Mine.kindOf(ore) or (string.gsub(ore, "%s*Ore$", "")), true else ore = nil end
    for k, v in pairs(kind and {} or inst:GetAttributes()) do -- OreType = "Ruby"
        if type(v) == "string" and Mine.isHome(k) then kind = kind or Mine.kindOf(v) end
    end
    if not kind and hint then kind, node = hint, true end
    local banned, p = false, inst
    while p and p ~= workspace do -- na mao ou na roupa de alguem, e as coisas dos NPCs
        banned = banned or p:IsA("Tool") or p:IsA("Accessory") or p ~= inst and p:IsA("Model") and p:FindFirstChildOfClass("Humanoid") ~= nil or p.Name == NAMES.Mobs
        p = p.Parent
    end
    for _, d in ipairs(kind and not banned and inst:GetDescendants() or {}) do banned = banned or d:IsA("ProximityPrompt") and World.isTrade(d) end
    local why = kind and not banned and (ore and "MiningOre" or Mine.why(inst)) or nil
    c = { kind = kind, why = why, ok = kind ~= nil and not banned and (node or why ~= nil), till = os.clock() + 10 + math.random() * 5 }
    Mine.info[inst] = c
    return c
end

-- O que pode ser jazida sem o nome dizer: o que esta em pasta de minerio, com tag de minerio ou debaixo de uma placa "Ruby Deposit".
function Mine.gather()
    local found = {}
    local function add(inst, kind) if inst:IsA("Model") or inst:IsA("BasePart") then found[inst] = kind or found[inst] or false end end
    for home in pairs(World.homes) do
        local own = Mine.kindOf(home.Name)
        for _, c in ipairs(home:GetChildren()) do
            if c:IsA("Folder") then for _, x in ipairs(c:GetChildren()) do add(x, Mine.kindOf(c.Name) or own) end else add(c, own) end
        end
    end
    local ok, tags = pcall(function() return CollectionService:GetAllTags() end)
    for _, t in ipairs(ok and type(tags) == "table" and tags or {}) do
        if Mine.isHome(t) then for _, inst in ipairs(CollectionService:GetTagged(t)) do add(inst, (Mine.kindOf(t))) end end
    end
    for board in pairs(World.boards) do
        local on = board.Adornee or board.Parent
        if on and on:IsA("Attachment") then on = on.Parent end
        for _, l in ipairs(on and board:GetDescendants() or {}) do
            if l:IsA("TextLabel") and #l.Text < 40 then
                local kind, node = Mine.kindOf(l.Text)
                if kind and node and (string.find(Logic.key(l.Text), "deposit", 1, true) or Mine.hp(on)) then add(on, kind) end -- "Ruby Ore" sozinho pode ser a placa de uma banca
            end
        end
    end
    Mine.found, Mine.foundAt = found, os.clock()
end

-- Lugar guardado daquele minerio (a ate 12 studs); add: guarda se for novo.
function Mine.spot(kind, pos, add)
    local list = Store.place().ores
    for _, s in ipairs(list) do
        if s[1] == kind and math.abs(s[2] - pos.X) < 12 and math.abs(s[3] - pos.Y) < 12 and math.abs(s[4] - pos.Z) < 12 then return s end
    end
    if not add or #list >= 200 then return nil end
    local s = { kind, math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), math.floor(pos.Z + 0.5) }
    table.insert(list, s)
    markDirty()
    return s
end
function Mine.state(s)
    local r = Mine.live[s]
    if not r then r = { miss = 0 }; Mine.live[s] = r end
    return r
end

-- Atualiza as jazidas do mapa, os lugares conhecidos e a lista da tela.
function Mine.read()
    local now = os.clock()
    Mine.readAt = now
    if not Mine.clean then -- lugares que a v45 guardou com o nome errado
        Mine.clean = true
        local list = Store.place().ores
        for i = #list, 1, -1 do if list[i][1] == "Spot" or list[i][1] == "Golem" then table.remove(list, i); markDirty() end end
    end
    if now - Mine.foundAt > 6 then Mine.gather() end
    local nodes, done, count = {}, {}, {}
    local function offer(inst, hint)
        local top, p = inst, inst.Parent
        while p and p ~= workspace do -- a peca "Ruby" dentro do Model "Ruby Deposit" e a mesma jazida
            if p:IsA("Model") and (World.ores[p] or World.gems[p] or Mine.found[p] ~= nil) then top = p end
            p = p.Parent
        end
        if done[top] then return end
        done[top] = true
        local c = Mine.look(top, hint or nil)
        local pos = c.ok and World.partPos(top)
        if pos then table.insert(nodes, { inst = top, kind = c.kind, why = c.why, pos = pos, up = Mine.alive(top) }) end
    end
    for inst, kind in pairs(Mine.found) do if inst.Parent then offer(inst, kind) end end
    for inst in pairs(World.ores) do offer(inst) end
    for inst in pairs(World.gems) do offer(inst) end
    Mine.nodes = nodes
    local up, _, _, root = {}, World.character()
    for _, n in ipairs(nodes) do
        local s = Mine.spot(n.kind, n.pos, Mine.on(n.kind))
        if n.up then count[n.kind] = (count[n.kind] or 0) + 1 else Mine.work[n.inst] = nil end -- o mesmo objeto volta cheio depois: comeca do zero
        if n.why == "MiningOre" then -- mede se o mesmo lugar troca de minerio
            local at = ("%d %d %d"):format(n.pos.X, n.pos.Y, n.pos.Z)
            local was = Mine.sites[at]
            if was and was ~= n.kind then local t = was .. " para " .. n.kind; Mine.swaps[t] = (Mine.swaps[t] or 0) + 1 end
            Mine.sites[at] = n.kind
        end
        if s and n.up then up[s] = true end
    end
    local known = {}
    for _, s in ipairs(Store.place().ores) do
        local r = Mine.state(s)
        known[s[1]] = (known[s[1]] or 0) + 1
        if up[s] then
            if r.goneAt and r.near then -- voltou na frente do hub: mede quanto demora
                local back = math.floor(now - r.goneAt)
                if back >= 5 and (not s[5] or back < s[5]) then s[5] = back; markDirty() end
            end
            r.up, r.goneAt, r.miss = true, nil, 0
        elseif r.up then
            r.up, r.goneAt = false, now
            r.near = root ~= nil and (Vector3.new(s[2], s[3], s[4]) - root.Position).Magnitude < 150
        elseif r.near and root and (Vector3.new(s[2], s[3], s[4]) - root.Position).Magnitude > 150 then
            r.near = false -- saiu de perto: a volta pode acontecer sem ele ver
        end
    end
    local rows, listed = {}, {}
    local function row(kind)
        if listed[kind] then return end
        listed[kind] = true
        table.insert(rows, { kind = kind, up = count[kind] or 0, known = known[kind] or 0 })
    end
    for _, k in ipairs(Mine.KINDS) do row(k[1]) end
    for kind in pairs(count) do row(kind) end
    Mine.rows = rows
end

function Mine.pick(root)
    local now, best, bestD = os.clock(), nil, nil
    for _, n in ipairs(Mine.nodes) do
        if n.up and Mine.on(n.kind) and (Mine.rest[n.inst] or 0) <= now and (Mine.kindRest[n.kind] or 0) <= now and n.inst.Parent then
            local d = (n.pos - root.Position).Magnitude
            if not best or d < bestD then best, bestD = n, d end
        end
    end
    return best
end

-- Sinal de que o jogador tem picareta: a Tool, um item da mochila ou um atributo que cita uma.
function Mine.owned(char)
    local tool = char and Track.pickaxe(char)
    if tool then return "Tool " .. tool.Name end
    for _, it in ipairs(Hunt.bag() or {}) do if Mine.isPick(it.name) then return ("mochila: %s, slot %s%s"):format(it.name, tostring(it.slot), it.flag and ", " .. it.flag or "") end end
    for k, v in pairs(LocalPlayer:GetAttributes()) do
        if v ~= "" and v ~= false and v ~= 0 and (Mine.isPick(k) or type(v) == "string" and Mine.isPick(v)) then return ("atributo %s=%s"):format(k, string.sub(tostring(v), 1, 60)) end
    end
    return nil
end
-- Picareta na mao: a Tool, ou o objeto que apareceu quando o hub apertou a tecla dela. Um modelo com esse nome que ja estava no corpo pode ser so enfeite.
function Mine.held(char)
    for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") and Mine.isPick(c.Name) then return c end end
    return Mine.inHand and Mine.inHand.Parent == char and Mine.inHand or nil
end

-- Teclas da barra que podem ser a da picareta: o slot que a mochila diz; sem ele, os numeros sem nenhum item em cima, para nunca gastar uma pocao.
Mine.KEYS = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" }
function Mine.digits()
    local taken, out = { [1] = true, [2] = true }, {} -- 1 e a arma, 2 o grimorio (MEDIDO)
    for _, it in ipairs(Hunt.bag() or {}) do
        if it.slot and Mine.isPick(it.name) then return { it.slot } end
        if it.slot then taken[it.slot] = true end
    end
    if Mine.digit and not taken[Mine.digit] then return { Mine.digit } end
    if Hunt.bag() then for d = 3, #Mine.KEYS do if not taken[d] then table.insert(out, d) end end end
    return out
end

-- Picareta na mao. A tecla da barra tambem guarda, entao ela nao se repete logo.
function Mine.wield(char, hum)
    local tool = Track.pickaxe(char)
    if tool then
        if tool.Parent ~= char then hum:EquipTool(tool); task.wait(0.15) end
        Combat.held = {}
        return tool
    end
    local held = Mine.held(char)
    if held or os.clock() - Mine.pressAt < 8 or not Mine.owned(char) then return held end
    local before = {}
    for _, c in ipairs(char:GetChildren()) do before[c] = true end
    for _, d in ipairs(Mine.digits()) do
        if Mine.KEYS[d] then
            Input.key(Mine.KEYS[d])
            local limit = os.clock() + 1
            repeat
                task.wait(0.1)
                for _, c in ipairs(char:GetChildren()) do if not before[c] and Mine.isPick(c.Name) then Mine.inHand = c end end
                held = Mine.held(char)
            until held or os.clock() > limit
            Combat.held = {}
            if held then Mine.digit = d; return held end
        end
    end
    Mine.pressAt = os.clock() -- apertou e nao viu a picareta: ela pode estar na mao com outro nome
    return nil
end

-- Jeitos de bater, um por vez; o que ja funcionou vem primeiro. Nenhum foi medido.
function Mine.ways(inst, tool)
    local list, prompt, click = {}, Mine.prompt(inst), nil
    for _, d in ipairs(inst:GetDescendants()) do if d:IsA("ClickDetector") then click = d end end
    if prompt then table.insert(list, "prompt") end
    if tool and tool:IsA("Tool") then table.insert(list, "ferramenta") end
    if Combat.remote() then table.insert(list, "ataque") end
    if click and type(fireclickdetector) == "function" then table.insert(list, "detector") end
    if Input.mouseOk() then table.insert(list, "clique") end
    local at = Mine.way and table.find(list, Mine.way)
    if at then table.insert(list, 1, table.remove(list, at)) end
    return list, prompt, click
end

-- O que muda quando um golpe pega: vida da jazida, contagem e XP de mineracao do jogador, e quantos daquele minerio ha na mochila.
function Mine.mark(inst, kind)
    local n = 0
    for _, it in ipairs(Hunt.bag() or {}) do
        local k, node = Mine.kindOf(it.name)
        if k == kind and (node or Mine.WORDS[Logic.key(it.name)] or string.find(it.name, "Gem", 1, true)) then n += tonumber(it.n) or 1 end
    end
    return { hp = (Mine.hp(inst)), mined = tonumber(LocalPlayer:GetAttribute("MiningOresMined")) or 0, xp = tonumber(LocalPlayer:GetAttribute("MiningExp")) or 0, bag = n }
end
function Mine.moved(a, b)
    if b.mined > a.mined then return "contagem", true end
    if b.bag > a.bag then return "mochila", true end
    if a.hp and b.hp and b.hp < a.hp then return "vida", false end
    if b.xp ~= a.xp then return "xp", true end
    return nil
end

-- Avisos do jogo que explicam por que nao minera, para a tela e para o relatorio.
function Mine.watch()
    if os.clock() - Mine.noteAt < 0.8 then return nil end
    Mine.noteAt = os.clock()
    local need
    for _, t in ipairs(Screen.scan().texts) do
        local text = Logic.fold(t.Text)
        if #text > 5 and #text < 120 then
            local pick = Mine.isPick(text)
            local full = (string.find(text, "full", 1, true) or string.find(text, "chei", 1, true)) and (string.find(text, "bag", 1, true) or string.find(text, "inventory", 1, true) or string.find(text, "bolsa", 1, true) or string.find(text, "mochila", 1, true))
            if (pick or full or string.find(text, "mining", 1, true) or string.find(text, "minera", 1, true)) and Screen.onScreen(t) then
                if full then Mine.fullAt = os.clock() end
                for _, w in ipairs(pick and { "need", "require", "better", "stronger", "precisa", "melhor", "fraca", "weak" } or {}) do if string.find(text, w, 1, true) then need = t.Text end end
                local line = ("'%s' em %s"):format(string.gsub(t.Text, "%d+", "N"), Screen.path(t))
                if not Mine.seen[line] and #Mine.notes < 12 then Mine.seen[line] = true; table.insert(Mine.notes, line) end
            end
        end
    end
    return need
end

function Mine.write(line)
    table.insert(Mine.log, line)
    if #Mine.log > 12 then table.remove(Mine.log, 1) end
end

-- Vai ate a jazida e bate ate ela quebrar. Apanhou: larga, revida e volta nela (Farm.step).
function Mine.dig(n, on)
    local inst, kind, name = n.inst, n.kind, Mine.label(n.kind)
    local function alive() return on() and Mine.on(kind) and Mine.alive(inst) end
    local _, _, root = World.character()
    State.hint = nil
    local w = Mine.work[inst] or { at = os.clock(), i = 1, swings = 0, tried = {} }
    Mine.work[inst] = w
    if (n.pos - root.Position).Magnitude > Mine.REACH + 1 then
        State.status = "Indo até o minério: " .. name
        if not Move.to(n.pos, Mine.REACH, alive) then
            if alive() and World.character() then
                Mine.rest[inst] = os.clock() + 60
                Mine.write(name .. ": nao consegui chegar")
            end
            return
        end
    end
    local char, hum = World.character()
    if not char then return end
    State.status = "Minerando " .. name
    Broom.dismount()
    local tool = Mine.wield(char, hum)
    local ways, prompt, click = Mine.ways(inst, tool)
    local before, lastAt, began, need = Mine.mark(inst, kind), os.clock(), os.clock(), nil
    local function finish(how, rest)
        Move.stop()
        local s = Mine.spot(kind, n.pos, true)
        if how then
            Mine.total += 1
            Mine.got[kind] = (Mine.got[kind] or 0) + 1
            Mine.fails, Mine.kindFails[kind], Mine.noPick = 0, nil, -math.huge
            if s then local r = Mine.state(s); r.up, r.goneAt, r.near = false, os.clock(), true end
        end
        Mine.rest[inst] = os.clock() + rest
        Mine.work[inst] = nil
        n.up = false
        Mine.write(("%s em %d, %d, %d: %s | %d golpes em %d s | jeito %s | %s"):format(name, n.pos.X, n.pos.Y, n.pos.Z, how or "nao quebrou", w.swings, os.clock() - w.at,
            w.proof and Mine.way or table.concat(w.tried, ", "), w.proof and "mudou: " .. w.proof or "nada mudou"))
    end
    while true do
        if not on() or not Mine.on(kind) then Move.stop(); return end
        local now, body, r = World.character()
        if not now or now ~= char then return end
        if not Mine.alive(inst) then
            if w.proof or w.swings >= 2 then finish("quebrou", 5) else Mine.work[inst], n.up = nil, false end -- sumiu sem golpe dele: outro jogador, ou saiu de perto
            return
        end
        if Foe.due() then return end
        if Mine.fullAt > began then Move.stop(); return end
        local way = ways[(w.i - 1) % math.max(#ways, 1) + 1]
        if way and not table.find(w.tried, way) then table.insert(w.tried, way) end
        if tool and tool:IsA("Tool") and tool.Parent ~= now and tool.Parent then body:EquipTool(tool) end
        if (n.pos - r.Position).Magnitude > 1 then r.CFrame = CFrame.lookAt(r.Position, n.pos) end
        Broom.dismount()
        Move.stay()
        w.swings += 1
        if way == "ferramenta" then tool:Activate()
        elseif way == "ataque" then Combat.remote():FireServer()
        elseif way == "prompt" then Input.start(prompt, w.swings)
        elseif way == "detector" then fireclickdetector(click)
        elseif way == "clique" then Input.click(n.pos, true) end
        task.wait(0.35)
        need = Mine.watch() or need
        local after = Mine.mark(inst, kind)
        local proof, gain = Mine.moved(before, after)
        if proof then
            before, lastAt, w.proof, w.gain, Mine.way = after, os.clock(), proof, w.gain or gain, way
        elseif os.clock() - lastAt > Mine.LOOK then
            if w.gain then finish("deu minerio", Mine.BACK / 2); return end -- ela continua no mapa, mas parou de render
            w.i, lastAt = w.i + 1, os.clock()
            if w.i == #ways + 1 then Move.to(n.pos, 2, alive) end -- segunda volta, colado nela
            if w.i > 2 * #ways then
                if w.proof then finish(nil, 120); return end
                finish(nil, 600)
                Mine.fails += 1
                Mine.kindFails[kind] = (Mine.kindFails[kind] or 0) + 1
                if need or Mine.kindFails[kind] >= 3 and not Mine.got[kind] then Mine.kindRest[kind] = os.clock() + 900 end
                if need then Mine.said = "O jogo avisou: " .. string.sub(need, 1, 100) end
                if not Mine.owned(char) then Mine.noPick = os.clock() end
                return
            end
        end
    end
end

function Mine.streaming()
    local ok, stream = pcall(function() return workspace.StreamingEnabled end)
    return not (ok and stream == false)
end

-- Lugar conhecido que ja pode ter voltado. So faz falta quando o jogo carrega o mapa aos pedacos; cada visita sem nada dobra a espera, ate 30 minutos.
function Mine.due(root)
    if not Mine.streaming() then return nil end
    local now, best, bestD = os.clock(), nil, nil
    for _, s in ipairs(Store.place().ores) do
        local r = Mine.state(s)
        if Mine.on(s[1]) and not r.up and (Mine.kindRest[s[1]] or 0) <= now and now - math.max(r.goneAt or -math.huge, r.lookedAt or -math.huge) >= math.min((s[5] or Mine.BACK) * 2 ^ r.miss, 1800) then
            local d = (Vector3.new(s[2], s[3], s[4]) - root.Position).Magnitude
            if not best or d < bestD then best, bestD = s, d end
        end
    end
    return best
end

-- Vai olhar um lugar; larga na hora em que aparece uma jazida marcada. Devolve se chegou a olhar.
function Mine.visit(pos, on)
    local function empty()
        local _, _, root = World.character()
        return on() and root ~= nil and Mine.pick(root) == nil
    end
    local there = Move.to(pos + Vector3.new(0, 15, 0), 20, empty)
    local limit = os.clock() + 2.5
    while there and empty() and not Foe.due() and os.clock() < limit do Move.stay(); task.wait(0.2) end
    return empty()
end

-- Nenhum lugar de minerio marcado conhecido ainda: uma volta pelos lugares do mapa que o hub ja conhece, ate ver o primeiro. No maximo uma a cada 30 minutos.
function Mine.tour(root, on)
    if not Mine.streaming() then return false end
    for _, s in ipairs(Store.place().ores) do if Mine.on(s[1]) then return false end end
    local t = Mine.round
    if not t then
        if os.clock() - Mine.roundAt < 1800 then return false end
        t = { left = {} }
        local p = Store.place()
        for _, kind in ipairs({ "givers", "mobs" }) do
            for name in pairs(p[kind]) do
                local pos, far = Store.position(kind, name), true
                for _, o in ipairs(t.left) do far = far and (o - (pos or o)).Magnitude > 400 end
                if pos and far and math.abs(pos.Y - root.Position.Y) < 2500 then table.insert(t.left, pos) end -- a Mana Dungeon fica la em cima
            end
        end
        t.total = #t.left
        Mine.round = t
    end
    local best, bestD
    for i, pos in ipairs(t.left) do
        local d = (pos - root.Position).Magnitude
        if not best or d < bestD then best, bestD = i, d end
    end
    if not best then
        Mine.round, Mine.roundAt = nil, os.clock()
        return false
    end
    State.status, State.hint = ("Procurando minério raro: lugar %d de %d"):format(t.total - #t.left + 1, t.total), nil
    Mine.visit(t.left[best], on)
    if on() then table.remove(t.left, best) end
    return true
end

-- Por que nao da para minerar agora; nil se da.
function Mine.blocked()
    if os.clock() - Mine.fullAt < 300 then return "Mochila cheia. Venda ou use itens para eu voltar a minerar." end
    if os.clock() - Mine.noPick < 300 and not Mine.owned((World.character())) then return "Não achei picareta com você. Compre no Item Seller de Hayvale e equipe em Bolsa > Pickaxe." end
    for _, r in ipairs(Mine.rows or {}) do if Mine.on(r.kind) then return nil end end
    return "Nenhum minério marcado. Marque na aba Minerar."
end

-- Uma volta do modo. false: nada para minerar agora, e o farm segue com a missao.
function Mine.step(root)
    if CONFIG.Farm.Mode ~= "Mine" then State.mining = nil; return false end
    if os.clock() - Mine.readAt > 1 then Mine.read() end
    local function on() return Farm.alive() and CONFIG.Farm.Mode == "Mine" end
    local why = Mine.blocked()
    if why and why ~= Mine.told then notify(why) end
    Mine.told = why
    if not why then
        local n = Mine.pick(root)
        if n then
            State.mining = n.kind
            Mine.dig(n, on)
            return true
        end
        local s = Mine.due(root)
        if s then
            State.mining, State.hint = s[1], nil
            State.status = "Indo ver se voltou: " .. Mine.label(s[1])
            if Mine.visit(Vector3.new(s[2], s[3], s[4]), on) then local r = Mine.state(s); r.lookedAt, r.miss = os.clock(), math.min(r.miss + 1, 6) end
            return true
        end
        State.mining = "procura"
        if Mine.tour(root, on) then return true end
    end
    State.mining = nil
    if CONFIG.Farm.MineFill then return false end
    State.status, State.hint = why and "Sem poder minerar" or "Esperando minério raro", why
    if not Farm.fightBack(root) then Move.stay(); Farm.wait(0.5) end
    return true
end

-- Uma linha para a tela.
function Mine.line()
    local why = Mine.blocked()
    if why then return why end
    local up, known = {}, 0
    for _, r in ipairs(Mine.rows or {}) do
        if Mine.on(r.kind) then
            if r.up > 0 then table.insert(up, Mine.label(r.kind) .. (r.up > 1 and " ×" .. r.up or "")) end
            known += r.known
        end
    end
    if Mine.fails >= 3 and Mine.total == 0 then return "Cheguei no minério e ele não quebra. " .. (Mine.said or "Em Extras, aperte Gravar minha mineração, minere um na mão e cole no chat.") end
    if #up > 0 then return "À vista: " .. table.concat(up, ", ") end
    return known > 0 and ("Nenhum à vista agora. Lugares que já conheço: %d"):format(known) or "Ainda não vi nenhum dos marcados."
end

-- Para o relatorio: o que falta medir da mineracao.
function Mine.report(add, short)
    Mine.foundAt = -99
    Mine.read()
    local char, _, root = World.character()
    local got, attrs = {}, {}
    for kind, n in pairs(Mine.got) do table.insert(got, kind .. " x" .. n) end
    for k, v in pairs(LocalPlayer:GetAttributes()) do
        if (string.find(k, "Mining", 1, true) or Mine.isPick(k)) and v ~= 0 and v ~= false and v ~= "" then table.insert(attrs, k .. "=" .. string.sub(tostring(v), 1, 50)) end
    end
    table.sort(got)
    table.sort(attrs)
    add("Mineracao: %s | %s | quebrou %d%s | jeito que pegou: %s | StreamingEnabled %s", CONFIG.Farm.Mode == "Mine" and "ligada" or "desligada", Mine.line(), Mine.total,
        #got > 0 and " (" .. table.concat(got, ", ") .. ")" or "", Mine.way or "nenhum ainda", tostring(select(2, pcall(function() return workspace.StreamingEnabled end))))
    add("  picareta: %s | na mao: %s%s | atributos: %s", Mine.owned(char) or "NAO achei", char and Mine.held(char) and Mine.held(char).Name or "nao", Mine.digit and " | tecla " .. Mine.digit or "",
        #attrs > 0 and table.concat(attrs, " ") or "nenhum")
    for _, line in ipairs(Mine.log) do add("  jazida: %s", line) end
    for _, line in ipairs(Mine.notes) do add("  aviso na tela: %s", line) end
    local function describe(inst, kind, tail)
        local list, kids = {}, {}
        for k, v in pairs(inst:GetAttributes()) do if string.sub(k, 1, 4) ~= "RBX_" then table.insert(list, k .. "=" .. string.sub(tostring(v), 1, 30)) end end
        for _, c in ipairs(inst:GetChildren()) do if #kids < 6 then table.insert(kids, c.ClassName .. " " .. c.Name) end end
        table.sort(list)
        local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
        local pos = World.partPos(inst)
        return ("%s | %s %s | %s st | vida %s | tags %s | atributos %s | filhos %s%s"):format(tostring(kind), inst.ClassName, inst:GetFullName(), pos and root and ("%d"):format((pos - root.Position).Magnitude) or "?",
            tostring((Mine.hp(inst))), ok and type(tags) == "table" and table.concat(tags, ",") or "?", string.sub(table.concat(list, " "), 1, 140), string.sub(table.concat(kids, ", "), 1, 120), tail or "")
    end
    local nodes, shown, per = table.clone(Mine.nodes), 0, {}
    if root then table.sort(nodes, function(a, b) return (a.pos - root.Position).Magnitude < (b.pos - root.Position).Magnitude end) end
    for _, n in ipairs(nodes) do
        per[n.kind] = (per[n.kind] or 0) + 1
        if per[n.kind] <= (short and 1 or 2) and shown < (short and 6 or 14) then
            shown += 1
            add("  %s%s", Mine.on(n.kind) and "[x] " or "[ ] ", describe(n.inst, n.kind, " | " .. (n.up and "inteira" or "quebrada") .. (n.why and " | " .. n.why or "")))
        end
    end
    if next(Mine.swaps) then add("  o mesmo lugar trocou de minerio: %s", Logic.dump(Mine.swaps, 2, 200)) end
    if short then return end -- fora do modo Minerar, o resto so ocuparia o espaco da copia
    local doubt, told = 0, {}
    for _, set in ipairs({ World.ores, World.gems, Mine.found }) do
        for inst in pairs(set) do
            local c = Mine.info[inst]
            if c and not c.ok and not told[inst] and doubt < 8 and inst.Parent and not inst:IsDescendantOf(LocalPlayer.Character or inst) then
                doubt, told[inst] = doubt + 1, true
                add("  duvida: %s", describe(inst, c.kind))
            end
        end
    end
    local places = {}
    for _, s in ipairs(Store.place().ores) do if #places < 20 then table.insert(places, ("%s %d, %d, %d%s"):format(s[1], s[2], s[3], s[4], s[5] and " volta em " .. s[5] .. " s" or "")) end end
    if #places > 0 then add("  lugares: %s", table.concat(places, " ; ")) end
    if #nodes == 0 then -- nada reconhecido: o que ha no mapa, para achar o nome certo
        local tops, tags = {}, {}
        for _, c in ipairs(workspace:GetChildren()) do if (c:IsA("Folder") or c:IsA("Model")) and not c:FindFirstChildOfClass("Humanoid") and #tops < 40 then table.insert(tops, c.Name) end end
        local ok, all = pcall(function() return CollectionService:GetAllTags() end)
        for _, t in ipairs(ok and type(all) == "table" and all or {}) do if #tags < 40 then table.insert(tags, t) end end
        add("  nenhuma jazida reconhecida | pastas do mapa: %s | tags: %s", table.concat(tops, ", "), #tags > 0 and table.concat(tags, ", ") or "nao li")
    end
    local remotes, tables, loaded = {}, {}, {}
    local ok, list = pcall(function() return getloadedmodules() end)
    for _, m in ipairs(ok and type(list) == "table" and list or {}) do loaded[m] = true end
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        local hit = Mine.isHome(d.Name) or Mine.isPick(d.Name)
        if hit and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("ModuleScript")) and #remotes < 25 then
            table.insert(remotes, d.ClassName .. " " .. (string.gsub(d:GetFullName(), "^ReplicatedStorage%.", "")))
            if d:IsA("ModuleScript") and loaded[d] and #tables < 3 then
                local good, value = pcall(require, d)
                if good and type(value) == "table" then table.insert(tables, d.Name .. " = " .. Logic.dump(value, 4, 700)) end
            end
        end
    end
    add("  pedidos e modulos: %s", #remotes > 0 and table.concat(remotes, " ; ") or "nenhum com nome de minerio")
    for _, t in ipairs(tables) do add("  tabela %s", t) end
end

------------------------------------------------------------------------------------------------
-- Presentes do evento de Natal. MEDIDO no relatorio da v51 (PlaceVersion 2769): cada presente e um Model de Workspace.ChristmasGifts, com o prompt em
-- Hit.ChristmasGift ('Christmas Gift' ou 'Golden Christmas Gift', 'Open', segurar 0.6 s, alcance 10) e os atributos From, Ground, SpawnAt, LandAt, Kind,
-- Guarded e, depois de aberto, Opened=true. Aparecem para o cliente de qualquer distancia.
-- ASSUMIDO: LandAt no relogio do servidor (InCombatUntil, que esta no mesmo relatorio, usa ele) e Ground como o lugar da queda.
-- NAO MEDIDO: quanto um presente dura ate outro jogador abrir e se o prompt fica desligado com o guarda vivo. O relatorio grava os dois.
-- DITO pelo Pedro: presente primeiro, boss e o resto depois, e nada de seguir o Papai Noel. Enquanto ha presente, Farm.alive() responde false para todo o resto do farm.
------------------------------------------------------------------------------------------------
function Gift.on() return State.running and State.farming and CONFIG.Farm.Gifts end
function Gift.focus()
    if not Gift.on() or State.dungeon or Act.busy then return false end
    local now = os.clock()
    if Gift.pending then return true end
    if Gift.textAt and now - Gift.textAt > 6 then return now - Gift.sightAt < 5 end -- o jogo ja tirou o aviso do evento
    return now - Gift.sightAt < 30 -- daqui a pouco cai outro: nao sai para um boss e volta
end
-- Hora de largar o que o farm esta fazendo. A conversa com um NPC e o bau do boss que acabou de morrer terminam antes: sao poucos segundos.
function Gift.cut()
    if Gift.busy or coroutine.running() ~= Foe.thread or Quest.talking then return false end
    local k = State.bossKill
    return not (k and os.clock() - k.at < 20) and Gift.focus()
end

-- Prompt de presente fora da pasta medida (doce caido no chao, por exemplo).
function Gift.judge(inst)
    local i = Gift.info[inst]
    if i and i.a == inst.ActionText and i.o == inst.ObjectText then return i end
    i = { a = inst.ActionText, o = inst.ObjectText }
    Gift.info[inst] = i
    local name, up = i.o .. " " .. i.a, inst.Parent
    for _ = 1, 3 do
        if not up or up == workspace then break end
        name ..= " " .. up.Name
        if up:IsA("Model") and up:FindFirstChildOfClass("Humanoid") then i.no = true end -- NPC, loja ou jogador
        up = up.Parent
    end
    local event = false
    for w in string.gmatch(Logic.key(name), "%S+") do
        i.no, i.yes, event = i.no or Gift.NO[w], i.yes or Gift.WORDS[w], event or Gift.EVENT[w]
        i.gold = i.gold or w == "gold" or w == "golden" or w == "dourado"
    end
    for w in string.gmatch(Logic.key(i.a .. " " .. i.o), "%S+") do i.get = i.get or Gift.GET[w] end
    i.yes = i.yes or event and i.get -- "Christmas Box" + "Open"
    return i
end
function Gift.window()
    for _, t in ipairs(Screen.scan().texts) do
        if #t.Text < 80 and not t:FindFirstAncestorOfClass("ScrollingFrame") then
            local event, ends = false, false
            for w in string.gmatch(Logic.key(t.Text), "%S+") do event, ends = event or Gift.EVENT[w] == true, ends or w == "termina" or w == "end" or w == "ending" or w == "acaba" end
            if event and ends and Screen.onScreen(t) then return t.Text end
        end
    end
    return nil
end

function Gift.clock()
    local ok, now = pcall(function() return workspace:GetServerTimeNow() end)
    return ok and tonumber(now) or nil
end
-- Segundos desde que caiu; negativo: ainda esta caindo. Sem relogio que sirva, conta de quando o hub viu.
function Gift.age(g)
    local at, now = g.model and tonumber(g.model:GetAttribute("LandAt")), Gift.clock()
    if at and now and math.abs(now - at) < 3600 then return now - at end
    return os.clock() - (Gift.first[g.key] or os.clock())
end
function Gift.live(g)
    if not g.key.Parent or not g.key:IsDescendantOf(workspace) then return false end
    if g.model then return g.model:GetAttribute("Opened") ~= true end
    return g.prompt.Enabled
end
function Gift.pos(g)
    local ground = g.model and toVector(g.model:GetAttribute("Ground"))
    if ground and Gift.age(g) < 0 then return ground end
    return g.prompt and World.promptPos(g.prompt) or g.model and World.partPos(g.model) or ground
end
-- Quanto vale ir nele: a chance de ainda estar fechado quando eu chegar, por segundo gasto. O que ja resistiu fechado por mais tempo tende a durar mais.
function Gift.rate(g, from)
    local pos = Gift.pos(g)
    if not pos then return 0 end
    local eta, age = Move.eta((pos - from).Magnitude), Gift.age(g)
    local late, stood = math.max(eta + math.min(age, 0), 0), math.max(age, 0) + 5
    return stood / (stood + late) * (g.guarded and 0.6 or 1) * (g.prompt and age > 1 and not g.prompt.Enabled and 0.3 or 1) / (math.max(eta, -age) + 2)
end
-- Le os presentes do mapa e escolhe o que mais vale a pena agora.
function Gift.read()
    local now = os.clock()
    if now - (Gift.lookAt or -99) > 2 then
        Gift.lookAt = now
        local text = Gift.window()
        if text then Gift.activeText, Gift.textAt = text, now end
        Gift.active = text ~= nil
    end
    local _, _, root = World.character()
    local best, count, waiting, open = nil, 0, 0, 0
    local function add(g)
        if not Gift.live(g) then return end
        Gift.first[g.key] = Gift.first[g.key] or now
        count += 1
        if (Gift.fails[g.key] or 0) < 4 then waiting += 1 end
        if root and (Gift.skip[g.key] or 0) <= now then
            g.rate = Gift.rate(g, root.Position)
            if g.rate > 0 and (not best or g.gold and not best.gold or g.gold == best.gold and g.rate > best.rate) then best = g end -- o dourado vem antes de qualquer comum
        end
    end
    local folder = workspace:FindFirstChild(NAMES.Gifts)
    for _, m in ipairs(folder and folder:GetChildren() or {}) do
        if m:IsA("Model") then
            local kind, prompt = m:GetAttribute("Kind"), m:FindFirstChildWhichIsA("ProximityPrompt", true)
            local g = { key = m, model = m, prompt = prompt, guarded = m:GetAttribute("Guarded") == true,
                gold = type(kind) == "string" and kind ~= "Common" or prompt ~= nil and Gift.judge(prompt).gold == true }
            if m:GetAttribute("Opened") == true then
                open += 1
                if Gift.first[m] and not Gift.ended[m] then -- quanto ele durou no chao
                    table.insert(Gift.lives, ("%.0f%s"):format(Gift.age(g), Gift.mine[m] and " (eu)" or g.guarded and " (com guarda)" or ""))
                    if #Gift.lives > 12 then table.remove(Gift.lives, 1) end
                end
                Gift.ended[m] = true
            end
            local sample = (g.gold and "dourado" or "comum") .. (g.guarded and " com guarda" or "")
            if not Gift.raw[sample] and prompt and root then
                local attrs, hit = {}, World.promptPos(prompt)
                local function show(v) return typeof(v) == "Vector3" and ("(%d, %d, %d)"):format(v.X, v.Y, v.Z) or string.sub(tostring(v), 1, 60) end
                for k, v in pairs(m:GetAttributes()) do table.insert(attrs, k .. "=" .. show(v)) end
                table.sort(attrs)
                Gift.raw[sample] = ("%s | %s | prompt em %s, ligado %s | relogio do servidor %s"):format(m.Name, table.concat(attrs, " "), show(hit), tostring(prompt.Enabled), tostring(Gift.clock()))
            end
            add(g)
        end
    end
    for inst in pairs(World.prompts) do
        local i = Gift.judge(inst)
        if i.yes and not i.no and inst.Enabled and not (folder and inst:IsDescendantOf(folder)) then add({ key = inst, prompt = inst, gold = i.gold == true }) end
    end
    Gift.best, Gift.count, Gift.opened, Gift.pending = best, count, open, waiting > 0
    if waiting > 0 then Gift.sightAt = now end
end

function Gift.log(g, what, began, tries, how)
    table.insert(Gift.notes, ("%s%s%s: %s em %d s | %d tentativa(s)%s | caiu ha %d s | prompt %s | doces %s"):format(g.key.Name, g.gold and " dourado" or "", g.guarded and " com guarda" or "", what, os.clock() - began, tries,
        how and ", " .. how or "", Gift.age(g), g.prompt and (g.prompt.Parent and (g.prompt.Enabled and "ligado" or "desligado") or "apagado") or "nenhum", Gift.purse()))
    if #Gift.notes > 10 then table.remove(Gift.notes, 1) end
end
function Gift.purse()
    local out = {}
    for k, v in pairs(LocalPlayer:GetAttributes()) do
        local low = string.lower(k)
        if (string.find(low, "cand", 1, true) or string.find(low, "christmas", 1, true)) and type(v) ~= "boolean" then table.insert(out, k .. "=" .. string.sub(tostring(v), 1, 20)) end
    end
    table.sort(out)
    return #out > 0 and table.concat(out, " ") or "nao achei"
end

-- Quem sai do presente. DITO pelo Pedro (26/12/2026): de alguns, ao abrir, saem uns "Papai Noel do mal" que atacam, e matar da doce. NAO MEDIDO: o nome, a
-- pasta, a demora para aparecer e se o doce cai no chao. Por isso vale quem nasce junto do presente logo depois de abrir, tenha o nome que tiver.
function Gift.evil(model)
    if Gift.foes[model.Name] or model:GetAttribute("Event") == "Christmas" then return true end
    for w in string.gmatch(Logic.key(model.Name), "%S+") do if Gift.EVIL[w] then return true end end
    return false
end
-- since: quando o presente foi aberto; sem ele, so os que o hub ja sabe que sao do evento.
function Gift.foe(pos, since)
    local best
    for hum in pairs(World.humanoids) do
        local model = hum.Parent
        if model and model:IsA("Model") and hum.Health > 0 and not Gift.shy[model] and not World.isPlayer(model) then
            local root = World.rootOf(model)
            local d = root and (root.Position - pos).Magnitude
            if d and d <= (since and 80 or 50) and (not best or d < best.dist) then
                local evil = Gift.evil(model)
                if (evil or since and not Gift.usual[model.Name] and (World.born[hum] or -99) >= since) and not model:FindFirstChildWhichIsA("ProximityPrompt", true) then
                    best = { model = model, hum = hum, root = root, dist = d, sure = evil or World.hostile(model) }
                end
            end
        end
    end
    return best
end
function Gift.meet(foe, since)
    local name = foe.model.Name
    local f = Gift.foes[name] or { n = 0, where = foe.model.Parent and foe.model.Parent:GetFullName() or "?", hp = foe.hum.MaxHealth }
    Gift.foes[name] = f
    f.n += 1
    if since and World.born[foe.hum] then Gift.lag = math.clamp(World.born[foe.hum] - since + 0.7, Gift.lag, 4) end
end
function Gift.golden() return Gift.best ~= nil and Gift.best.gold and Gift.live(Gift.best) end
-- Mata todos os que sairam e pega o que cair. wait: segundos sem ninguem para dar o presente por limpo.
function Gift.clean(pos, since, wait)
    local began, quiet, new = os.clock(), os.clock(), {}
    World.onNew = function(inst) if #new < 150 and (inst:IsA("BasePart") or inst:IsA("Model")) then table.insert(new, inst) end end
    local function on() return Gift.on() and not Gift.golden() end -- caiu um dourado: vai nele, e quem vier atras apanha depois
    local ok, err = pcall(function()
        while on() and World.character() and os.clock() - began < 120 do
            local foe = Gift.foe(pos, since)
            if foe then
                Gift.meet(foe, since)
                State.status, State.hint = "Matando " .. foe.model.Name .. ", que saiu do presente", nil
                local result = Combat.fight(foe, 40, on, not foe.sure)
                if result == "abate" then Gift.slain += 1; State.kills += 1; pos = foe.root.Parent and foe.root.Position or pos
                elseif result ~= "morto" and on() then Gift.shy[foe.model] = true end
                quiet, wait = os.clock(), 1.2
            elseif os.clock() - quiet > wait then break
            else Move.stay(); task.wait(0.05) end
        end
        if on() then Gift.sweep(pos, since or began, new) end
    end)
    World.onNew = nil
    if not ok then error(err, 0) end
end
-- O que caiu por perto: o que pede E, pelo prompt novo; o que se pega encostando, pela peca nova que reage a toque. O resto so vai para o relatorio.
function Gift.sweep(pos, since, new)
    local limit = os.clock() + 12
    local function on() return Gift.on() and os.clock() < limit end
    local asks = {}
    for inst in pairs(World.prompts) do -- a lista antes: enquanto ele anda, a do mapa muda
        local at, i = World.promptPos(inst), Gift.judge(inst)
        if at and inst.Enabled and i.get and not i.no and (World.born[inst] or -99) >= since and (at - pos).Magnitude <= 60 and not inst:FindFirstAncestor(NAMES.Gifts) then table.insert(asks, inst) end
    end
    for _, inst in ipairs(asks) do
        local at = inst.Parent and inst.Enabled and World.promptPos(inst)
        State.status = "Pegando o que caiu"
        if at and on() and Move.to(at, 4, on) then
            for n = 1, 3 do
                Input.start(inst, n)
                task.wait(0.3)
                if not inst.Parent or not inst.Enabled then Gift.picked += 1; break end
            end
        end
    end
    for _, inst in ipairs(new) do
        local at, up, body = inst.Parent and inst:IsDescendantOf(workspace) and World.partPos(inst), inst, false
        while at and up and up ~= workspace do
            body = body or up:FindFirstChildOfClass("Humanoid") ~= nil
            up = up.Parent
        end
        if at and not body and (at - pos).Magnitude <= 60 and not inst:FindFirstAncestor(NAMES.Gifts) then
            local touch = inst:IsA("BasePart") and inst:FindFirstChildOfClass("TouchTransmitter") ~= nil
            local line = ("%s %s%s"):format(inst.ClassName, (string.gsub(inst:GetFullName(), "%d%d+", "N")), touch and " (toque)" or "")
            if not Gift.fell[line] and Gift.fellN < 12 then Gift.fellN += 1; Gift.fell[line] = true end
            if touch and on() then
                State.status = "Pegando o que caiu"
                if Move.to(at, 1.5, function() return on() and inst.Parent ~= nil end) then task.wait(0.15) end
                if not inst.Parent then Gift.picked += 1 end
            end
        end
    end
end

-- Fica nele ate abrir, alguem abrir antes ou nao dar. So troca por um dourado, ou no caminho por outro que valha mais que o dobro.
function Gift.grab(g)
    local began, tries, how, pressed, cut, lookAt, stuck, bare = os.clock(), 0, nil, -99, false, 0, 0, nil
    local spot, since
    local label = g.gold and "o presente dourado" or "o presente de Natal"
    local function live() return Gift.on() and Gift.live(g) end
    local function go()
        if os.clock() >= lookAt then
            lookAt = os.clock() + 0.5
            local other, _, _, root = Gift.best, World.character()
            cut = root ~= nil and other ~= nil and other.key ~= g.key and Gift.live(other) and (other.gold and not g.gold or other.gold == g.gold and other.rate > 2 * Gift.rate(g, root.Position))
        end
        return not cut and live()
    end
    State.hint = nil
    while live() and os.clock() - began < 150 do
        g.prompt = g.prompt and g.prompt.Parent and g.prompt or g.model and g.model:FindFirstChildWhichIsA("ProximityPrompt", true) or nil
        local pos, _, _, root = Gift.pos(g), World.character()
        if not root or not go() and cut then return end
        if not pos then break end
        local reach, left = math.clamp((g.prompt and g.prompt.MaxActivationDistance or 10) * 0.6, 3, 5), -Gift.age(g)
        if (pos - root.Position).Magnitude > reach + 2 then
            State.status = "Indo até " .. label
            if not Move.to(pos, reach, go) then
                if cut then return end
                stuck += 1
                if stuck >= 3 and live() then break end
            end
        elseif left > 0 or not g.prompt then
            State.status = "Esperando o presente cair"
            if left < 2 then Broom.dismount() end -- ja com a mao livre quando ele chegar
            Move.stay()
            bare = left <= 0 and (bare or os.clock()) or nil
            if bare and os.clock() - bare > 6 then break end
            task.wait(0.05)
        else
            Move.stay()
            State.status = "Abrindo " .. label
            tries += 1
            spot, since, Gift.mine[g.key] = pos, os.clock(), true
            how = Input.start(g.prompt, tries)
            local limit = os.clock() + 1
            repeat task.wait(0.05) until not live() or os.clock() > limit
            pressed = os.clock()
            local guards = live() and World.hostiles(pos, 60) or {}
            for k = 1, math.min(#guards, 6) do -- da wiki: elfos guardam alguns
                if not live() then break end
                State.status = "Matando quem guarda o presente"
                Combat.fight(guards[k], 40, live)
            end
            if tries >= 9 then break end
        end
    end
    if not Gift.on() then return end
    if not Gift.live(g) and os.clock() - pressed < 1 then
        Gift.taken, Gift.way = Gift.taken + 1, how
        Gift.log(g, "peguei", began, tries, how)
        Gift.clean(spot, since, g.guarded and 4 or Gift.lag)
    elseif not Gift.live(g) then
        Gift.mine[g.key], Gift.lost = nil, Gift.lost + 1
        Gift.log(g, g.model and g.model:GetAttribute("Opened") == true and "outro abriu antes" or "saiu do mapa", began, tries, how)
    else
        local n = (Gift.fails[g.key] or 0) + 1
        Gift.fails[g.key], Gift.mine[g.key], Gift.failed = n, nil, Gift.failed + 1
        Gift.skip[g.key] = os.clock() + (n < 4 and 5 * n or 600)
        Gift.log(g, tries > 0 and "apertei e nao abriu" or "nao cheguei nele", began, tries, how)
    end
end

function Gift.step(root)
    if not Gift.focus() then
        if Gift.since then
            Gift.spent, Gift.since = (Gift.spent or 0) + os.clock() - Gift.since, nil
            Move.stop()
        end
        return false
    end
    if not Gift.since then
        Gift.since = os.clock()
        for hum in pairs(World.humanoids) do -- mob comum que renascer perto de um presente aberto nao e dele
            if hum.Parent and not Gift.evil(hum.Parent) then Gift.usual[hum.Parent.Name] = true end
        end
        table.insert(Gift.drops, State.status)
        if #Gift.drops > 4 then table.remove(Gift.drops, 1) end
    end
    Gift.busy, Broom.low = true, true -- atras de presente troca de destino no ar toda hora: sem o limite, cada troca subiria mais
    local ok, err = pcall(function()
        Gift.read()
        if not Gift.golden() and Gift.foe(root.Position) then Gift.clean(root.Position, nil, 0.3) -- veio atras dele, ou saiu do presente de outro jogador
        elseif Gift.best and Gift.live(Gift.best) then Gift.grab(Gift.best)
        else
            State.status, State.hint = "Esperando o próximo presente", nil
            Move.stay()
            task.wait(0.2)
        end
    end)
    Gift.busy, Broom.low = false, false
    if not ok then error(err, 0) end
    return true
end

function Gift.line()
    local tally = (Gift.taken > 0 and ("  ·  %d pego(s)"):format(Gift.taken) or "") .. (Gift.slain > 0 and ("  ·  %d Noel(s) do mal"):format(Gift.slain) or "")
    if (Gift.count or 0) > 0 then return ("%d presente(s) no mapa"):format(Gift.count) .. tally end
    return (Gift.active and "Evento ativo, nenhum presente agora" or "Esperando o próximo evento") .. tally
end
function Gift.report(add)
    add("Presentes de Natal: %s | evento %s%s | fechados %d, abertos %d | peguei %d, outro pegou %d, falharam %d | jeito: %s | so presentes por %d s, larguei: %s", CONFIG.Farm.Gifts and "ligado" or "desligado",
        Gift.active and "ativo" or "parado", Gift.activeText and " ('" .. Gift.activeText .. "')" or "", Gift.count or 0, Gift.opened or 0, Gift.taken, Gift.lost, Gift.failed, Gift.way or "nenhum ainda",
        (Gift.spent or 0) + (Gift.since and os.clock() - Gift.since or 0), #Gift.drops > 0 and table.concat(Gift.drops, " ; ") or "nada")
    for _, l in ipairs(Gift.notes) do add("  presente: %s", l) end
    add("  segundos fechado depois de cair: %s | doces: %s", #Gift.lives > 0 and table.concat(Gift.lives, ", ") or "nenhum medido", Gift.purse())
    local foes, fell = {}, {}
    for name, f in pairs(Gift.foes) do table.insert(foes, ("%s x%d, vida %s, em %s"):format(name, f.n, tostring(f.hp), f.where)) end
    for l in pairs(Gift.fell) do table.insert(fell, l) end
    table.sort(fell)
    add("  saiu do presente: %s | matei %d, demoraram ate %.1f s", #foes > 0 and table.concat(foes, " ; ") or "ninguem ainda", Gift.slain, Gift.lag - 0.7)
    add("  apareceu perto depois de abrir: %s | peguei %d", #fell > 0 and table.concat(fell, " ; ") or "nada", Gift.picked)
    for k, l in pairs(Gift.raw) do add("  %s: %s", k, string.sub(l, 1, 420)) end
end

function Farm.step()
    if CONFIG.Safety.StopAfterMin > 0 and os.clock() - State.farmStart > CONFIG.Safety.StopAfterMin * 60 then
        Farm.set(false)
        State.hint = "Tempo de farm terminou."
        return
    end
    local _, hum, root = World.character()
    if not hum then
        State.status = "Esperando renascer"
        Farm.wait(1)
        return
    end
    if Act.busy then task.wait(0.1); return end
    Foe.thread = coroutine.running()
    if Foe.due() then Foe.fight(Farm.alive); return end
    if Dungeon.step(root) then return end
    if not Combat.lowHealth(hum) and Farm.bossChest(root) then return end
    if Gift.step(root) then return end
    if Hunt.step(root) then return end
    if Mine.step(root) then return end
    local q = State.quest
    if q and not q.done then -- a missao de NPC em andamento, para saber quando ela ficou para tras
        local a = Quest.inActive(q.mob)
        if a and a.npc and string.sub(a.npc, -#NAMES.GiverSuffix) == NAMES.GiverSuffix and not Store.place().swap then Quest.sub = { mob = q.mob, npc = a.npc } end
    end
    Quest.taking = false
    local swap = not Combat.lowHealth(hum) and Boss.swapping()
    -- so troca entre uma missao e outra: a atual completa, ou a do boss sem ele vivo e sem a da espera pela metade
    local free = q and q.done and Quest.sub and Quest.sub.mob == q.mob
    if swap then
        Quest.sub = { mob = swap.boss, npc = swap.npc }
        local a = Quest.inActive(swap.last, swap.lastNpc)
        free = swap.phase ~= "back" and (not a or a.cur == 0 or a.cur >= a.max)
    elseif q and not q.done and Quest.sub and Quest.sub.mob == q.mob and Boss.gone(q) then
        free = true
    end
    local open = swap and free or not swap and (free or q and q.done or not q and Quest.none()) -- nada pela metade
    local mark = open and not Combat.lowHealth(hum) and Quest.marker()
    if open and not mark and State.tracked and State.tracked.kind == "talk" and Quest.mark and (os.clock() - Quest.mark.at < 1.5 or Quest.soon > os.clock()) then
        if not Farm.fightBack(root) then Farm.wait(0.3) end -- o marcador acabou de mudar, ou o hub ja vai tentar de novo
        return
    end
    if mark and not mark.active then
        Quest.taking = true
        Quest.goMarked(mark)
        Quest.taking = false
        return
    end
    local up = free and not mark and not Combat.lowHealth(hum) and not (q and q.done and os.clock() - q.doneAt < 2) and Quest.nextUp()
    if up then
        Quest.taking = true
        Quest.goNext(up)
        Quest.taking = false
        return
    end
    if swap then Boss.swapStep(root, swap); return end
    local targets, level = Quest.targets(), (Quest.level())
    local entry, best = Quest.best(level)
    local subject = Park.subject()
    local action, why = Logic.decide({
        mode = State.mode(), lowHealth = Combat.lowHealth(hum), hasMobs = #targets > 0, quest = State.quest,
        targetVisible = #targets > 0 and #World.mobs(targets, root.Position, math.huge) > 0,
        bossGone = Boss.gone(State.quest), autoRepeat = CONFIG.Quest.AutoRepeat, now = os.clock(), level = level, entry = entry, best = best, tracked = State.tracked,
        fill = Park.enabled() and level ~= nil, parked = subject ~= nil and Park.on(subject.key) ~= nil, none = Quest.none(),
        blockedFor = State.blockedAt and os.clock() - State.blockedAt or 0,
    })
    if action ~= "REST" then State.blockedAt = why and not Quest.inScene() and (State.blockedAt or os.clock()) or nil end
    State.filling = action == "FILL" and Park.line(why) or nil
    local prey = (action == "FIGHT" or action == "SEARCH" or action == "GET_QUEST" or action == "FILL" or action == "WAIT_BOSS") and Farm.prey(root, level)
    if action == "REST" then
        Farm.rest(hum, root)
    elseif prey then
        Farm.huntBoss(prey)
    elseif action == "FILL" then
        Farm.fill(root, level)
    elseif (action == "BLOCKED" or action == "WAIT_REPEAT") and Farm.fightBack(root) then
        State.hint = nil
    elseif action == "FIGHT" then
        Farm.fight(targets, root)
    elseif action == "SEARCH" then
        Farm.search(targets, root)
    elseif action == "WAIT_BOSS" then
        local q, mode, name = State.quest, State.mode(), CONFIG.Farm.Boss
        if mode == "Boss" then
            Boss.wait(root, name, targets, function() return Boss.on(name) end)
        else
            Boss.wait(root, q.mob, targets, function() return State.quest == q and not q.done and State.mode() == mode end)
        end
    elseif action == "TRACK" then
        Track.run(State.tracked)
    elseif action == "WAIT_REPEAT" then
        State.status = "Missão completa"
        Farm.wait(0.3)
    elseif action == "GET_QUEST" then
        State.hint = best ~= entry and ("Melhor para o seu nível: %s, com %s. Vá até lá uma vez para eu gravar."):format(best.id, best.giver) or nil
        local ok, err, soft = Quest.accept(entry, Farm.alive)
        if not ok and Farm.alive() then
            local rest = Quest.again(entry.id, soft, 120)
            State.blocked[entry.id] = os.clock() + rest
            State.hint = (err or "Falhou") .. (rest < 120 and ". Já vou tentar de novo." or ". Tento de novo em 2 minutos.")
        end
    else
        State.status, State.hint = "Esperando você", why
        Farm.wait(1)
    end
end

------------------------------------------------------------------------------------------------
-- Codigos, ESP e relatorio
------------------------------------------------------------------------------------------------
local Codes = { busy = false, status = "" }

-- Codigos que o jogo ja aceitou nesta conta, em maiusculas. nil: nao deu para ler.
function Codes.have()
    local list = Logic.unpack(LocalPlayer:GetAttribute("Codes") or "")
    if type(list) ~= "table" then return nil end
    local set = {}
    for _, c in ipairs(list) do set[string.upper(tostring(c))] = true end
    return set
end

-- O que falta enviar. Sozinho, o hub tenta cada codigo uma vez so; quando voce aperta o botao, tenta de novo os que o jogo nao aceitou.
function Codes.pending(list, auto)
    local have, out = Codes.have(), {}
    for _, c in ipairs(list) do
        local done = have and have[string.upper(c)] or (auto or not have) and CONFIG.Codes.Tried[c]
        if not done then table.insert(out, c) end
    end
    return out
end

-- hidden: aceita o campo com o menu fechado, porque a funcao do botao funciona do mesmo jeito.
function Codes.box(hidden)
    local pg, found = LocalPlayer:FindFirstChildOfClass("PlayerGui"), nil
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("TextBox") and not (State.gui and d:IsDescendantOf(State.gui))
            and string.find(string.lower(d.PlaceholderText .. " " .. d.Name), "code", 1, true) then
            if Screen.isVisible(d) then return d end
            found = found or hidden and Codes.button(d) and d or nil
        end
    end
    return found
end

function Codes.button(box)
    local parent = box.Parent
    for _ = 1, 4 do
        if not parent or parent:IsA("LayerCollector") then return nil end
        for _, d in ipairs(parent:GetDescendants()) do
            if d:IsA("GuiButton") and Logic.pickButton({ Screen.buttonText(d) }, { "go", "redeem", "submit", "resgatar" }) then return d end
        end
        parent = parent.Parent
    end
    return nil
end

function Codes.redeem(list, auto)
    if Codes.busy then return end
    local todo = Codes.pending(list, auto)
    if #todo == 0 then
        if not auto then Codes.status = "Todos já foram resgatados ou enviados antes." end
        return
    end
    local box = Codes.box(type(getconnections) == "function")
    local btn = box and Codes.button(box)
    if not btn then
        if not auto then Codes.status = "Abra o menu do jogo (M) em Info, com o campo de código na tela, e aperte de novo." end
        return
    end
    Codes.busy = true
    local sent, won, no = 0, 0, {}
    for i, code in ipairs(todo) do
        if not State.running or not box.Parent or auto and not Codes.ready() then break end
        if not (auto and EXP_CODES[code] and (tonumber(LocalPlayer:GetAttribute("DoubleExp")) or 0) > 0) then
            Codes.status = ("Enviando %d de %d: %s"):format(i, #todo, code)
            box.Text = code
            task.wait(0.3)
            if not Input.signal(btn) then
                if auto or not Screen.isVisible(btn) then Codes.status = "O botão de resgatar não respondeu. Abra o menu do jogo (M) em Info."; break end
                Input.clickGui(btn, true)
            end
            CONFIG.Codes.Tried[code] = true
            markDirty()
            sent += 1
            task.wait(2)
            local limit, have = os.clock() + 2, Codes.have()
            while have and not have[string.upper(code)] and os.clock() < limit do
                task.wait(0.25)
                have = Codes.have()
            end
            if have and have[string.upper(code)] then won += 1 elseif have then table.insert(no, code) end
        end
    end
    Codes.busy = false
    if sent == 0 then return end
    Codes.status = not Codes.have() and ("%d código(s) enviado(s). Confira no jogo se foram aceitos."):format(sent)
        or ("O jogo aceitou %d de %d."):format(won, sent) .. (#no > 0 and " Recusados: " .. table.concat(no, ", ") .. "." or "")
end

function Codes.ready() return State.farming and not State.dungeon and CONFIG.Codes.Auto and not Act.busy and not Quest.inScene() end

-- So com a lista de aceitos legivel, porque sem ela nao da para saber se valeu.
function Codes.tick()
    if Codes.ready() and type(getconnections) == "function" and Codes.have() then Codes.redeem(CODES, true) end
end

------------------------------------------------------------------------------------------------
-- Recompensas gratis: passe da temporada, conquistas e missoes diarias. O jogo conta em atributos o que esta pronto; o hub acha o botao de
-- pegar pelo texto, chama a funcao dele (sem mouse) e confere no atributo se valeu. Botao que nao deu nada descansa cada vez mais.
------------------------------------------------------------------------------------------------
local Prize = { at = -99, got = 0, found = 0, ready = 0, log = {}, rest = setmetatable({}, { __mode = "k" }), strikes = setmetatable({}, { __mode = "k" }) }

function Prize.number(name) return tonumber(LocalPlayer:GetAttribute(name)) or 0 end
function Prize.count() return Prize.number("SeasonClaimable") + Prize.number("AchievementsReady") end

-- Fotografia do que muda quando uma recompensa entra.
function Prize.marks()
    local claimed = 0
    local function walk(t, inside)
        for k, v in pairs(t) do
            local mark = inside or type(k) == "string" and string.sub(k, 1, 7) == "Claimed"
            if type(v) == "table" then walk(v, mark) elseif mark and v ~= false and v ~= 0 then claimed += 1 end
        end
    end
    for _, name in ipairs({ "Missions", "Battlepass" }) do
        local t = Logic.unpack(LocalPlayer:GetAttribute(name) or "")
        if type(t) == "table" then walk(t, false) end
    end
    return { claimed, -Prize.number("SeasonClaimable"), -Prize.number("AchievementsReady"), Prize.number("DoubleExp"), Prize.number("GrimoireSpins"),
        Prize.number("GrimoireKidSpins"), Prize.number("RaceSpins"), Prize.number("LineageSpins") }
end

function Prize.gained(before)
    for i, v in ipairs(Prize.marks()) do if v > before[i] then return true end end
    return false
end

-- A linha da recompensa em volta do botao: contagem "3/5" e se diz completa ou trancada.
do
    local DONE = { complete = true, completed = true, ready = true, completo = true, completa = true, concluido = true, concluida = true, pronto = true, pronta = true }
    local SHUT = { locked = true, claimed = true, expired = true, bloqueado = true, bloqueada = true, resgatado = true, resgatada = true, coletado = true, coletada = true }
    function Prize.row(btn)
        local box, row = btn.Parent, {}
        for _ = 1, 3 do
            if not box or box:IsA("LayerCollector") or box:IsA("ScrollingFrame") then break end
            local claims = 0
            for _, d in ipairs(box:GetDescendants()) do
                if d:IsA("GuiButton") and Logic.isClaim(Screen.buttonText(d)) then claims += 1 end
                if d:IsA("TextLabel") and d.Visible then
                    local word = Logic.fold(d.Text)
                    if SHUT[word] then row.shut = true elseif DONE[word] then row.done = true end
                    local cur, max = Logic.parseCount(d.Text)
                    if cur then row.cur, row.max = cur, max end
                end
            end
            if claims > 1 then return {} end -- ja e a lista inteira
            if row.shut or row.done or row.cur then break end
            box = box.Parent
        end
        return row
    end
end

-- Botoes de pegar que existem na tela do jogo, abertos ou nao. Loja, passe pago, presente e troca ficam de fora.
function Prize.buttons()
    local pg, list = LocalPlayer:FindFirstChildOfClass("PlayerGui"), {}
    for _, d in ipairs(pg and pg:GetDescendants() or {}) do
        if d:IsA("GuiButton") and not (State.gui and d:IsDescendantOf(State.gui)) and Logic.isClaim(Screen.buttonText(d)) then
            local path, cur, paid = {}, d, false
            while cur and cur ~= pg do table.insert(path, 1, cur.Name); cur = cur.Parent end
            local where = table.concat(path, ".")
            for _, w in ipairs({ "shop", "store", "loja", "robux", "premium", "paid", "gift", "presente", "trade", "troca", "market", "invite", "convite", "friend", "adreward", "watchad" }) do
                paid = paid or string.find(string.lower(where), w, 1, true) ~= nil
            end
            if not paid then
                local row = Prize.row(d)
                row.btn, row.path, row.visible = d, where, Screen.isVisible(d)
                table.insert(list, row)
            end
        end
    end
    return list
end

-- Vale apertar: a linha diz que esta completa, a tela esta aberta ou o jogo avisa que ha algo pronto.
function Prize.due(b)
    if b.shut or b.cur and b.cur < b.max then return false end
    return b.done or b.cur ~= nil or b.visible or Prize.count() > 0
end

function Prize.free() return State.farming and not State.dungeon and CONFIG.Prize.Auto and not Act.busy and not Quest.inScene() end

function Prize.collect()
    local list, won, dry = Prize.buttons(), 0, 0
    Prize.found = #list
    for _, b in ipairs(list) do
        if not Prize.free() or dry >= 3 then break end
        if (Prize.rest[b.btn] or 0) <= os.clock() and b.btn.Parent and Prize.due(b) then
            local before, note = Prize.marks(), nil
            if Input.signal(b.btn) then
                local limit = os.clock() + 2.5
                repeat task.wait(0.25) until Prize.gained(before) or os.clock() > limit
                if Prize.gained(before) then
                    won, note = won + 1, "pegou"
                    Prize.got += 1
                    Prize.strikes[b.btn], Prize.rest[b.btn] = nil, os.clock() + 5
                else
                    local n = (Prize.strikes[b.btn] or 0) + 1
                    dry += 1
                    note, Prize.strikes[b.btn], Prize.rest[b.btn] = "nada mudou", n, os.clock() + math.min(1800 * 2 ^ (n - 1), 14400)
                end
            else
                note, Prize.rest[b.btn] = "botao sem funcao", os.clock() + 3600
            end
            table.insert(Prize.log, ("%s | %s | %s"):format(note, b.cur and ("%d/%d"):format(b.cur, b.max) or b.done and "completa" or "sem contagem", b.path))
            if #Prize.log > 10 then table.remove(Prize.log, 1) end
        end
    end
    return won
end

function Prize.tick()
    local count = Prize.count()
    local more = count > Prize.ready
    Prize.ready = count
    if type(getconnections) ~= "function" or not Prize.free() or not more and os.clock() - Prize.at < 60 then return end
    Prize.at = os.clock()
    if Prize.collect() > 0 then Prize.at = os.clock() - 55 end -- pode haver outra logo atras
end

function Prize.line()
    local parts = {}
    for _, p in ipairs({ { "SeasonClaimable", "passe" }, { "AchievementsReady", "conquistas" } }) do
        if Prize.number(p[1]) > 0 then table.insert(parts, ("%s: %d"):format(p[2], Prize.number(p[1]))) end
    end
    local got = Prize.got > 0 and ("Peguei %d desde que o hub abriu."):format(Prize.got) or nil
    if #parts == 0 then return got end
    local text = "Prontas para pegar: " .. table.concat(parts, ", ") .. "."
    if type(getconnections) ~= "function" then return text .. " Seu executor não deixa o hub apertar botões, então pegue você." end
    if CONFIG.Prize.Auto and State.farming and Prize.found == 0 then text ..= " Abra a tela delas uma vez, para o jogo criar o botão." end
    return got and text .. " " .. got or text
end

-- Pontos que sobram por nivel. O jogo tem a propria divisao automatica, entao o hub so avisa.
function Prize.points()
    if Prize.number("Points") <= 0 or LocalPlayer:GetAttribute("AutoPassOn") == true then return nil end
    return ("%d pontos de atributo parados. Na tela de atributos do jogo, ligue a divisão automática: ela gasta sozinha a cada nível."):format(Prize.number("Points"))
end

-- Para o relatorio: o que falta medir das recompensas e da masmorra.
function Prize.describe()
    local out = {}
    for _, b in ipairs(Prize.buttons()) do
        table.insert(out, ("%s | %s | %s | %s"):format(Screen.buttonText(b.btn), b.visible and "aberto" or "fechado",
            b.cur and ("%d/%d"):format(b.cur, b.max) or b.done and "completa" or b.shut and "trancada" or "sem contagem", b.path))
    end
    return out
end

function Prize.remotes()
    local out = {}
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
            for _, w in ipairs({ "mission", "reward", "daily", "stats", "point", "playtime", "title", "dungeon", "season", "battlepass", "claim", "achiev", "passe" }) do
                if string.find(string.lower(d.Name .. " " .. (d.Parent and d.Parent.Name or "")), w, 1, true) then
                    table.insert(out, (d:IsA("RemoteFunction") and "RF " or "RE ") .. d:GetFullName())
                    break
                end
            end
        end
    end
    return out
end

function Prize.dungeons()
    local out = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if #out < 10 and string.find(string.lower(d.Name), "dungeon", 1, true) then
            local p = World.partPos(d)
            table.insert(out, ("%s %s%s"):format(d.ClassName, d:GetFullName(), p and (" em %d, %d, %d"):format(p.X, p.Y, p.Z) or ""))
        end
    end
    return out
end

------------------------------------------------------------------------------------------------
-- Economia para o farm AFK: tela preta, limite de FPS e graficos leves. Nao abre nem muda o menu de configuracoes do jogo, e ao desligar tudo volta ao que era.
-- LIDO em 26/12/2026 (devforum.roblox.com/t/4559340 e /t/1175600): RunService:Set3dRenderingEnabled so aceita permissao alta, e um teste diz que hoje ela nao faz
-- nada. Por isso o hub confere as chamadas de desenho (Stats.SceneDrawcallCount) e, se elas nao cairem, fecha o angulo da camera para 1 grau: quase nada fica no
-- quadro. setfpscap e getfpscap vem do executor. Na simulacao, a 20 FPS o farm erra o anel e a 15 cai no vazio ao parar na dungeon; por isso o menor limite e 30.
------------------------------------------------------------------------------------------------
local Eco = { cap = 0, frames = 0, fpsAt = os.clock(), was = setmetatable({}, { __mode = "k" }), dimmed = 0, links = {}, job = 0, black = false, lit = false,
    KINDS = { ParticleEmitter = true, Trail = true, Fire = true, Smoke = true, Sparkles = true, BloomEffect = true, BlurEffect = true, SunRaysEffect = true, DepthOfFieldEffect = true } }

function Eco.scene()
    local ok, n = pcall(function() return game:GetService("Stats").SceneDrawcallCount end)
    return ok and tonumber(n) or nil
end

-- fps 0: devolve o limite que havia antes.
function Eco.limit(fps)
    if fps == Eco.cap or type(setfpscap) ~= "function" then return end
    if Eco.cap == 0 then
        local ok, n = pcall(function() return getfpscap() end)
        if ok and type(n) == "number" and n ~= fps then Eco.free = n
        else -- o executor nao diz: o limite comum logo acima do que estava rodando
            Eco.free = 60
            for _, v in ipairs({ 240, 165, 144, 120, 60 }) do if (Eco.fps or 60) <= v + 5 then Eco.free = v end end
        end
    end
    local ok, err = pcall(setfpscap, fps > 0 and fps or Eco.free)
    Eco.cap, Eco.capErr = fps, not ok and tostring(err) or nil
end

function Eco.dim(d)
    if Eco.KINDS[d.ClassName] and Eco.was[d] == nil and d.Enabled then
        Eco.was[d], d.Enabled, Eco.dimmed = true, false, Eco.dimmed + 1
    end
end
function Eco.light(on)
    if on == Eco.lit then return end
    Eco.lit, Eco.job = on, Eco.job + 1
    local job, lighting = Eco.job, game:GetService("Lighting")
    local ok, err = pcall(function() -- so o motor nesta sessao; so existe para executor
        local r = settings().Rendering
        if on then Eco.level = r.QualityLevel; r.QualityLevel = Enum.QualityLevel.Level01
        elseif Eco.level then r.QualityLevel, Eco.level = Eco.level, nil end
    end)
    Eco.levelNote = ok and "aceitou" or tostring(err)
    if on then
        Eco.shadows, lighting.GlobalShadows = lighting.GlobalShadows, false
        for _, holder in ipairs({ workspace, lighting }) do table.insert(Eco.links, holder.DescendantAdded:Connect(Eco.dim)) end
        task.spawn(function()
            for _, holder in ipairs({ workspace, lighting }) do
                for i, d in ipairs(holder:GetDescendants()) do
                    if Eco.job ~= job then return end
                    Eco.dim(d)
                    if i % 4000 == 0 then task.wait() end
                end
            end
        end)
    else
        for _, l in ipairs(Eco.links) do l:Disconnect() end
        lighting.GlobalShadows, Eco.links = Eco.shadows, {}
        for d in pairs(Eco.was) do if d.Parent then d.Enabled = true end end
        table.clear(Eco.was)
    end
end

-- Com o angulo fechado nada preso ao mundo aparece na tela, nem o aviso do E de um bau ou NPC. So na viagem de vassoura e na luta o hub nao precisa disso.
function Eco.calm()
    if not State.farming then return true end
    return (Move.combat or Broom.flying) and not Act.busy and not State.dungeon and CONFIG.Farm.FreeMouse
end
function Eco.widen()
    local cam = workspace.CurrentCamera
    if cam and Eco.fov then cam.FieldOfView, Eco.fov = Eco.fov, nil end
end
function Eco.frame()
    local cam = workspace.CurrentCamera
    if not (cam and Eco.narrow and Eco.calm()) then Eco.widen(); return end
    if cam.FieldOfView > 1.5 then Eco.fov = cam.FieldOfView end -- o jogo tambem muda o angulo: vale o ultimo dele
    cam.FieldOfView = 1
end
function Eco.dark(on)
    if on == Eco.black then return end
    Eco.black, Eco.darkAt, Eco.narrow, Eco.after, Eco.last = on, os.clock(), false, nil, nil
    if on then Eco.before = Eco.scene() end
    local ok, err = pcall(function() RunService:Set3dRenderingEnabled(not on) end)
    Eco.engine = ok and "aceitou" or tostring(err)
    if on then RunService:BindToRenderStep("GrimoiresHubEco", Enum.RenderPriority.Last.Value + 1, Eco.frame)
    else RunService:UnbindFromRenderStep("GrimoiresHubEco"); Eco.widen() end
end

connect(RunService.Heartbeat, function() Eco.frames += 1 end)
function Eco.tick()
    local now, e = os.clock(), CONFIG.Eco
    if now - Eco.fpsAt >= 1 then Eco.fps, Eco.frames, Eco.fpsAt = Eco.frames / (now - Eco.fpsAt), 0, now end
    Eco.limit(e.Fps > 0 and (Act.busy and math.max(e.Fps, 60) or e.Fps) or 0) -- minijogo depende do tempo: roda solto enquanto ele durar
    Eco.light(e.Light)
    Eco.dark(e.Black)
    if Eco.black and not Eco.after and now - Eco.darkAt > 2 then
        Eco.after = Eco.scene() or -1
        Eco.narrow = not Eco.before or Eco.before == 0 or Eco.after < 0 or Eco.after > Eco.before * 0.3
    elseif Eco.fov and not Eco.last and now - Eco.darkAt > 5 then Eco.last = Eco.scene() end
end
function Eco.off()
    Eco.limit(0)
    Eco.light(false)
    Eco.dark(false)
end
function Eco.text()
    local e = CONFIG.Eco
    local cover, vp = Eco.cover, workspace.CurrentCamera.ViewportSize
    local size = cover and ("%dx%d numa janela de %dx%d, em %s"):format(cover.AbsoluteSize.X, cover.AbsoluteSize.Y, vp.X, vp.Y, State.gui.Parent and State.gui.Parent.Name or "?") or "desligado"
    return ("tela preta %s | preto: %s | limite %s | graficos leves %s | FPS agora %s | desligar o 3D: %s, desenhos por quadro %s para %s, com a camera fechada %s | setfpscap %s%s | qualidade: %s, %d efeitos desligados"):format(
        e.Black and "ligada" or "desligada", size, e.Fps > 0 and e.Fps or "nenhum", e.Light and "ligados" or "desligados", Eco.fps and math.floor(Eco.fps + 0.5) or "?",
        Eco.engine or "nao usado", tostring(Eco.before), tostring(Eco.after), Eco.narrow and tostring(Eco.last or "?") or "nao precisou",
        type(setfpscap) == "function" and "existe" or "NAO existe", Eco.capErr and " (" .. Eco.capErr .. ")" or "", Eco.levelNote or "nao usada", Eco.dimmed)
end

local Esp = { marks = {} }

function Esp.mark(model, root, label, color)
    local m = Esp.marks[model]
    if not m then
        local bb = Instance.new("BillboardGui")
        bb.AlwaysOnTop = true
        bb.Size = UDim2.fromOffset(170, 32)
        bb.StudsOffset = Vector3.new(0, 4, 0)
        bb.Adornee = root
        local t = Instance.new("TextLabel")
        t.Size = UDim2.fromScale(1, 1)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = 13
        t.TextStrokeTransparency = 0.4
        t.TextColor3 = color
        t.Parent = bb
        bb.Parent = State.espFolder
        local hl = Instance.new("Highlight")
        hl.Adornee = model
        hl.FillColor, hl.OutlineColor = color, color
        hl.FillTransparency = 0.75
        hl.Parent = State.espFolder
        m = { bb = bb, text = t, hl = hl }
        Esp.marks[model] = m
    end
    m.text.Text, m.seen = label, true
end

function Esp.tick()
    local _, _, root = World.character()
    if Eco.black then root = nil end -- na tela preta nenhuma marca aparece por cima
    for _, m in pairs(Esp.marks) do m.seen = false end
    local c, targets, bosses = CONFIG.Esp, Quest.targets(), {}
    for _, e in ipairs(ROUTE) do if e.boss then table.insert(bosses, e.id) end end
    local function show(list, color)
        for _, m in ipairs(World.mobs(list, root.Position, c.Distance)) do
            Esp.mark(m.model, m.root, ("%s\n%d vida · %d st"):format(m.model.Name, m.hum.Health, m.dist), color)
        end
    end
    if root and c.Targets and #targets > 0 then show(targets, Color3.fromRGB(196, 164, 255)) end
    if root and c.Bosses then show(bosses, Color3.fromRGB(255, 110, 110)) end
    if root and c.Givers then
        for _, e in ipairs(ROUTE) do
            local g = World.giver(e.model)
            local model = g and g.prompt and g.prompt:FindFirstAncestorOfClass("Model")
            local dist = g and (g.pos - root.Position).Magnitude
            if model and model ~= workspace and dist <= c.Distance then
                Esp.mark(model, World.rootOf(model), ("%s\nmissão nv %d · %d st"):format(e.giver, e.level, dist), Color3.fromRGB(245, 196, 81))
            end
        end
    end
    for model, m in pairs(Esp.marks) do
        if not m.seen or not model.Parent then
            m.bb:Destroy()
            m.hl:Destroy()
            Esp.marks[model] = nil
        end
    end
end

------------------------------------------------------------------------------------------------
-- Camara AFK. MEDIDO pelo Pedro em 22/12/2026: depois de uma noite farmando ele acordou na camara AFK, com o hub fechado. O script so
-- fecha sozinho quando o jogo troca de place, e grimoires-era.wiki/afk-rewards chama a camara de "AFK Place". NAO MEDIDO: o que faz o
-- jogo mandar para la, o nome e o PlaceId dela. Por isso sao duas partes:
--   1) sinais de presenca enquanto o jogador esta fora: clique vazio, que o Roblox conta como atividade, e as teclas de andar;
--   2) se mesmo assim houver troca de place, o hub se deixa na fila do executor (queue_on_teleport), abre do outro lado, volta e religa.
------------------------------------------------------------------------------------------------
Afk.URL = "https://raw.githubusercontent.com/Pedroparis-game/grimoires-era-autofarm/main/src/GrimoiresHub.lua"
Afk.ASK = "Você está na câmara AFK. Aperte INICIAR FARM para eu voltar ao jogo e farmar."
Afk.LOADER = ([[
if not game:IsLoaded() then game.Loaded:Wait() end
for _ = 1, 30 do
    local ok, src = pcall(function() return game:HttpGet("%s") end)
    local run = ok and loadstring(src)
    if run then run() return end
    task.wait(10)
end
]]):format(Afk.URL)

-- Guardado em arquivo, porque a troca de place apaga tudo: { beat = farm ligado ate quando, place = onde, at = quando saiu,
-- manual = o jogador estava mexendo, hops = { idas a camara }, log = { o que aconteceu } }
Afk.saved = {}
if Store.available and isfile(Afk.path) then
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(Afk.path)) end)
    if ok and type(data) == "table" then Afk.saved = data end
end
for _, k in ipairs({ "beat", "at" }) do if type(Afk.saved[k]) ~= "number" then Afk.saved[k] = nil end end
if not tonumber(Afk.saved.place) then Afk.saved.place = nil end -- em texto: o PlaceId tem 15 algarismos e o JSON pode arredondar
for _, k in ipairs({ "hops", "log" }) do if type(Afk.saved[k]) ~= "table" then Afk.saved[k] = {} end end

function Afk.write()
    if not Store.available then return end
    pcall(function()
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(Store.dir) then makefolder(Store.dir) end
        writefile(Afk.path, HttpService:JSONEncode(Afk.saved))
    end)
end

function Afk.note(text)
    -- so ASCII: o JSON do Roblox recusa um acento cortado no meio, e ai nada do arquivo seria gravado
    table.insert(Afk.saved.log, os.date("%d/%m %H:%M ") .. string.sub((string.gsub(Logic.plain(text), "[\128-\255]", "")), 1, 300))
    if #Afk.saved.log > 12 then table.remove(Afk.saved.log, 1) end
    Afk.write()
end

-- Sinal de presenca. Voando, o W e o S nao tiram o personagem do lugar.
function Afk.sign()
    Afk.at, Afk.signs = os.clock(), Afk.signs + 1
    if os.clock() - Input.humanAt > 5 then -- com a mao no mouse o clique atrapalharia
        VirtualInputManager.at = os.clock() -- este clique e do hub, nao do jogador
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end
    if Act.busy or Act.active() or Move.paused or Quest.inScene() or UserInputService:GetFocusedTextBox() then return end
    if Broom.held then return end -- na vassoura o W ja esta apertado, e soltar aqui pararia a viagem
    Input.key("W")
    Input.key("S")
end

-- Aviso de AFK do jogo, na tela ou num atributo do jogador: responde na hora e anota, porque e a pista do que dispara a troca.
function Afk.look()
    local found = false
    local function saw(id, text)
        if Afk.seen[id] then return end
        Afk.seen[id], found = true, true
        Afk.note(text)
    end
    for _, t in ipairs(Screen.scan().texts) do
        if Logic.isAfk(t.Text) then saw(string.gsub(t.Text, "%d+", "#"), "a tela mostrou: " .. t.Text) end
    end
    for k, v in pairs(LocalPlayer:GetAttributes()) do
        if string.find(string.lower(k), "afk", 1, true) then saw(k .. tostring(v ~= false), ("atributo %s = %s"):format(k, tostring(v))) end
    end
    if found and os.clock() - Afk.at > 5 then Afk.sign() end
end

function Afk.tick()
    if Afk.here or not CONFIG.Safety.AntiAfk then return end
    if State.farming and os.time() - (Afk.saved.beat or 0) >= 60 then
        Afk.saved.beat, Afk.saved.place = os.time(), tostring(game.PlaceId)
        Afk.write()
    end
    local quiet = os.clock() - Input.pressedAt
    if quiet >= Afk.EVERY and os.clock() - Afk.at >= Afk.EVERY then Afk.sign() end
    if quiet >= Afk.EVERY then Afk.look() end
end

-- O jogo esta trocando de place: guarda o que estava acontecendo e deixa o hub na fila para abrir do outro lado.
function Afk.leave(state, place)
    if state == Enum.TeleportState.Failed then
        Afk.left, Afk.saved.at = nil, nil
        Afk.write()
        return
    end
    if Afk.left then return end
    Afk.left = true
    local quiet, _, _, root = os.clock() - Input.humanAt, World.character()
    if (State.farming or Afk.going) and CONFIG.Safety.AntiAfk then
        Afk.saved.at, Afk.saved.manual = os.time(), quiet < 60 and not Afk.going
        if State.farming then Afk.saved.place = tostring(game.PlaceId) end
        if type(Afk.queue) == "function" and not Afk.queued then Afk.queued = pcall(Afk.queue, Afk.LOADER) end
    end
    Afk.note(("saiu do place %s para o %s | farm %s ha %s | jogador parado ha %d s | %d sinais, o ultimo ha %d s | %s | em %s"):format(tostring(game.PlaceId),
        tostring(place), State.farming and "ligado" or "desligado", Logic.formatTime(Farm.elapsed()), quiet, Afk.signs, math.min(os.clock() - Afk.at, 9999),
        State.status, root and ("%d, %d, %d"):format(root.Position.X, root.Position.Y, root.Position.Z) or "sem personagem"))
    Store.dirty = true
    Store.save()
end

-- Este place e a camara? due: o farm estava ligado antes da troca, entao parar aqui e errado.
function Afk.chamber(due)
    if game.PlaceId == GAME.PlaceId then return false end
    local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
    local name = ok and type(info) == "table" and tostring(info.Name) or "?"
    if Logic.isAfk(name) or due and not Farm.gameOk() then return true, name end
    for i = 1, due and 60 or 10 do -- outro mapa do jogo tem a pasta de mobs
        if workspace:FindFirstChild(NAMES.Mobs) then return false, name end
        for _, t in ipairs(Screen.scan().texts) do if i > (due and 10 or 3) and Logic.isAfk(t.Text) then return true, name end end
        task.wait(1)
    end
    return due and true or false, name
end

function Afk.goBack()
    if Afk.going then return end
    Afk.going = true
    local home, n = tonumber(Afk.saved.place) or GAME.PlaceId, 0
    if home == game.PlaceId then home = GAME.PlaceId end
    while State.running and Afk.going do
        n += 1
        State.status = "Voltando para o jogo"
        State.hint = n > 1 and ("O jogo ainda não me levou de volta. Tentativa %d."):format(n) or nil
        local ok, err = pcall(function() game:GetService("TeleportService"):Teleport(home, LocalPlayer) end)
        if not ok then Afk.note("a volta falhou: " .. tostring(err)) end
        local limit = os.clock() + (n <= 3 and 20 or n <= 10 and 60 or 300)
        while State.running and Afk.going and os.clock() < limit do task.wait(0.5) end
    end
end

-- De volta ao jogo: passa pelo menu inicial, se houver, e liga o farm. "Play" e o nome do botao na wiki (beginner-guide), sem medicao.
function Afk.resume()
    State.status, State.hint = "Voltando ao farm", "O jogo trocou de servidor. Vou religar o farm."
    local from, tapped = os.clock(), 0
    while State.running and not State.farming and os.clock() - from < 180 do
        local play = tapped < 5 and Screen.findButton({ "play", "jogar" })
        if play and Screen.onScreen(play) then
            tapped += 1
            Input.press(play, not Afk.saved.manual)
            task.wait(3)
        elseif World.character() and os.clock() - from > 5 then
            break
        else
            task.wait(1)
        end
    end
    Afk.saved.at = nil
    if not State.running or State.farming then return Afk.write() end
    if not World.character() then
        local names = {}
        for _, b in ipairs(Screen.scan(true).buttons) do if #names < 12 then table.insert(names, Screen.buttonText(b)) end end
        Afk.note("voltou, mas sem personagem depois de 3 min | botoes na tela: " .. table.concat(names, " ; "))
    end
    Afk.write()
    Farm.set(true)
end

-- Roda uma vez, quando o hub abre.
function Afk.arrive()
    local now, s = os.time(), Afk.saved
    local due = s.at ~= nil and now - s.at < 900
    -- o jogo pode trocar de place sem avisar o hub; com o link na pasta autoexec do executor, o farm ligado ha pouco tambem conta
    local lost = not due and s.beat ~= nil and now - s.beat < 300 and s.place ~= tostring(game.PlaceId)
    local here, name = Afk.chamber(due or lost)
    if not here then
        if due then Afk.resume() end
        return
    end
    Afk.here = true
    Afk.note(("chegou na camara: place %s, '%s'"):format(tostring(game.PlaceId), tostring(name)))
    State.status, State.hint = "Parado", Afk.ASK
    if not (due or lost) or due and s.manual or not CONFIG.Safety.AntiAfk then return end
    local recent = {}
    for _, t in ipairs(s.hops) do if type(t) == "number" and now - t < 3600 then table.insert(recent, t) end end
    table.insert(recent, now)
    s.hops = recent
    Afk.write()
    local pause = #recent > 6 and 600 or 10 -- o jogo insistindo em mandar para ca: nao fica indo e voltando sem parar
    State.hint = ("O jogo me mandou para a câmara AFK. Volto a farmar em %s. Mexa no jogo para ficar aqui."):format(pause > 60 and "10 minutos" or "10 segundos")
    local touched, limit = Input.pressedAt, os.clock() + pause
    while State.running and os.clock() < limit do
        if Input.pressedAt ~= touched then State.hint = Afk.ASK; return end
        task.wait(0.5)
    end
    Afk.goBack()
end

-- Objetos do jogo com AFK no nome, para o relatorio: dizem como o jogo decide.
function Afk.names()
    local out = {}
    for _, place in ipairs({ game:GetService("ReplicatedStorage"), LocalPlayer }) do
        for _, d in ipairs(place:GetDescendants()) do
            if #out < 15 and string.find(string.lower(d.Name), "afk", 1, true) and not (State.gui and d:IsDescendantOf(State.gui)) then
                table.insert(out, d.ClassName .. " " .. d:GetFullName())
            end
        end
    end
    return out
end

-- Tabela em texto, com limite de profundidade e de tamanho.
function Logic.dump(value, depth, limit)
    local out, size, seen = {}, 0, {}
    local function put(s) table.insert(out, s); size += #s end
    local function walk(v, level)
        if type(v) ~= "table" then
            put(type(v) == "string" and ("%q"):format(string.sub(v, 1, 80)) or tostring(v))
            return
        end
        if seen[v] or level > depth then put("{...}"); return end
        seen[v] = true
        put("{")
        for k, item in pairs(v) do
            if size > limit then put(" ..."); break end
            put(" " .. tostring(k) .. "=")
            walk(item, level + 1)
            put(",")
        end
        put("}")
        seen[v] = nil
    end
    walk(value, 1)
    return table.concat(out)
end

-- Modulos do jogo com nome de missao, NPC, mob ou combate; dos que ja estao carregados, tambem o conteudo.
-- E o que falta para o hub usar os dados do proprio jogo em vez de ler a tela.
-- A missao atual dentro das tabelas do jogo (MainQuests, Missions...), para o relatorio dizer como cada etapa e descrita la.
function Farm.questData()
    local id = LocalPlayer:GetAttribute("CurrentQuest")
    if type(id) ~= "string" or id == "" or type(getloadedmodules) ~= "function" then return nil end
    local ok, list = pcall(getloadedmodules)
    for _, m in ipairs(ok and list or {}) do
        local n = string.lower(m.Name)
        if string.find(n, "quest", 1, true) or string.find(n, "mission", 1, true) then
            local loaded, value = pcall(require, m)
            local function search(t, level)
                if type(t) ~= "table" or level > 4 then return nil end
                if rawget(t, id) ~= nil then return rawget(t, id) end
                if rawget(t, "Id") == id or rawget(t, "ID") == id then return t end
                for _, v in pairs(t) do
                    local found = search(v, level + 1)
                    if found then return found end
                end
                return nil
            end
            local found = loaded and search(value, 1)
            if found then return m.Name .. " " .. id .. " = " .. Logic.dump(found, 6, 2500) end
        end
    end
    return nil
end

-- Lista de etapas de todas as missoes, lida das tabelas que o proprio jogo ja carregou (no relatorio da v10: Datas.MainQuests,
-- Datas.Missions e Datas.BoardQuests). O formato delas nao foi medido, entao aqui nada depende de nome de campo: cada item de uma
-- lista chamada steps/objectives/tasks vira uma linha com todos os campos simples dele. Devolve todas e so as que nao sao de matar nem
-- de conversar, que e o que falta conhecer.
function Farm.questMap()
    local all, other, seen = {}, {}, {}
    local function add(id, text, fields)
        if #all >= 3000 then return end
        local line = tostring(id) .. " | " .. fields
        table.insert(all, line)
        local kind = text and Logic.objective(text)
        if kind ~= "kill" and kind ~= "talk" then table.insert(other, line) end
    end
    local function simple(t)
        local text, list = nil, {}
        for k, v in pairs(t) do
            local kind = typeof(v)
            if kind == "string" and v ~= "" or kind == "number" or kind == "boolean" or kind == "Vector3" or kind == "EnumItem" then
                if kind == "string" and string.find(v, "%a %a") and (not text or #v > #text) then text = v end
                table.insert(list, tostring(k) .. "=" .. string.sub(tostring(v), 1, 90))
            end
        end
        table.sort(list)
        return text, table.concat(list, " ; ")
    end
    local function walk(t, id, level)
        if seen[t] or level > 8 then return end
        seen[t] = true
        if type(rawget(t, "Id")) == "string" then id = rawget(t, "Id") end
        local keys = {}
        for k in pairs(t) do table.insert(keys, k) end
        table.sort(keys, function(a, b)
            if type(a) == type(b) and (type(a) == "number" or type(a) == "string") then return a < b end
            return type(a) == "number" and type(b) ~= "number"
        end)
        for _, k in ipairs(keys) do
            local v, name = t[k], type(k) == "string" and string.lower(k) or ""
            if type(v) == "table" and (string.find(name, "step", 1, true) or string.find(name, "objective", 1, true) or string.find(name, "task", 1, true)) then
                for i, step in pairs(v) do
                    if type(step) == "string" then add(id .. "." .. tostring(i), step, step)
                    elseif type(step) == "table" then
                        local text, fields = simple(step)
                        if fields ~= "" then add(id .. "." .. tostring(i), text, fields) end
                        walk(step, id, level + 1)
                    end
                end
            elseif type(v) == "table" then
                walk(v, type(k) == "string" and k or id, level + 1)
            end
        end
    end
    local ok, list = pcall(function() return getloadedmodules() end)
    for _, m in ipairs(ok and type(list) == "table" and list or {}) do
        local n = string.lower(m.Name)
        if (string.find(n, "quest", 1, true) or string.find(n, "mission", 1, true)) and not string.find(n, "reward", 1, true) then
            local loaded, value = pcall(require, m)
            if loaded and type(value) == "table" then walk(value, m.Name, 1) end
        end
    end
    if Store.available and #all > 0 then pcall(writefile, Store.dir .. "/missoes.txt", table.concat(all, "\n")) end
    return all, other
end

function Farm.gameData()
    local names, data, loaded = {}, {}, {}
    if type(getloadedmodules) == "function" then
        local ok, list = pcall(getloadedmodules)
        for _, m in ipairs(ok and list or {}) do loaded[m] = true end
    end
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if d:IsA("ModuleScript") then
            local n = string.lower(d.Name)
            local fight = string.find(n, "combat", 1, true) or string.find(n, "attack", 1, true) or string.find(n, "hitbox", 1, true)
                or string.find(n, "damage", 1, true) or string.find(n, "skill", 1, true) or string.find(n, "remote", 1, true)
            local quest = string.find(n, "quest", 1, true) or string.find(n, "mission", 1, true) or string.find(n, "objective", 1, true)
            local other = string.find(n, "npc", 1, true) or string.find(n, "mob", 1, true) or string.find(n, "enem", 1, true)
                or string.find(n, "boss", 1, true) or fight or string.find(n, "marker", 1, true)
                or string.find(n, "waypoint", 1, true) or string.find(n, "network", 1, true)
            if quest or other then table.insert(names, d:GetFullName() .. (loaded[d] and " (carregado)" or "")) end
            if (quest or other) and loaded[d] and #data < 12 then
                local ok, value = pcall(require, d)
                if ok and type(value) == "table" then
                    table.insert(data, d:GetFullName() .. " = " .. Logic.dump(value, 5, quest and 4000 or 1200))
                end
            end
        end
    end
    return names, data
end

-- Grava os pedidos que o proprio jogo manda ao servidor enquanto o jogador ataca com a mao. So escuta quando o botao e
-- apertado, e nao muda nem bloqueia nada.
local Spy = { on = false, raw = {}, lines = {} }
function Spy.install()
    if Spy.ready ~= nil then return Spy.ready end
    Spy.ready = type(hookmetamethod) == "function" and type(getnamecallmethod) == "function"
    if not Spy.ready then return false end
    local wrap = type(newcclosure) == "function" and newcclosure or function(f) return f end
    local old
    old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
        if Spy.on and #Spy.raw < 500 then
            local method = getnamecallmethod() -- nenhum metodo pode ser chamado aqui dentro: trocaria o nome para o original
            if method == "FireServer" or method == "InvokeServer" then
                table.insert(Spy.raw, { remote = self, method = method, args = table.pack(...) })
            end
        end
        return old(self, ...)
    end))
    return true
end

function Spy.text(v)
    local t = typeof(v)
    if t == "Instance" then return v:GetFullName() end
    if t == "Vector3" then return ("Vector3(%.1f, %.1f, %.1f)"):format(v.X, v.Y, v.Z) end
    if t == "CFrame" then return ("CFrame(%.1f, %.1f, %.1f)"):format(v.Position.X, v.Position.Y, v.Position.Z) end
    return Logic.dump(v, 3, 300)
end

function Spy.finish()
    Spy.on, Spy.lines = false, {}
    local count, order = {}, {}
    for _, r in ipairs(Spy.raw) do
        local name = r.remote:GetFullName() .. ":" .. r.method
        if not count[name] then count[name] = { n = 0, samples = {} }; table.insert(order, name) end
        local c, args = count[name], {}
        c.n += 1
        for i = 1, r.args.n do table.insert(args, Spy.text(r.args[i])) end
        local text = table.concat(args, ", ")
        if #c.samples < 4 and not table.find(c.samples, text) then table.insert(c.samples, text) end
    end
    for _, name in ipairs(order) do
        table.insert(Spy.lines, ("%dx %s"):format(count[name].n, name))
        for _, sample in ipairs(count[name].samples) do table.insert(Spy.lines, "    (" .. sample .. ")") end
    end
    Spy.raw = {}
    if #Spy.lines == 0 then Spy.lines = { "nenhum pedido com FireServer/InvokeServer apareceu" } end
end

-- Tudo que falta medir no jogo, em texto. O mais importante vem primeiro, porque o chat corta mensagens longas: a area de
-- transferencia leva ate 12 mil letras e o arquivo leva tudo.
-- Os itens do jogador, para o relatorio. Devolve a lista de linhas.
function Farm.bag()
    local out, me = {}, {}
    for k, v in pairs(LocalPlayer:GetAttributes()) do
        local low, skip = string.lower(k), v == false or v == 0 or v == ""
        for _, w in ipairs({ "spin", "enabled", "emote", "title", "since", "unlocked", "first" }) do skip = skip or string.find(low, w, 1, true) ~= nil end
        for _, w in ipairs(skip and {} or { "race", "lineage", "grimoire", "clan", "spirit", "demon", "equip", "weapon" }) do
            if string.find(low, w, 1, true) then
                local t = Logic.unpack(v)
                table.insert(me, k .. "=" .. string.sub(type(t) == "table" and Logic.dump(t, 3, 100) or tostring(t ~= nil and t or v), 1, 100))
                break
            end
        end
    end
    table.sort(me)
    table.insert(out, "  personagem: " .. (#me > 0 and string.sub(table.concat(me, " | "), 1, 900) or "nenhum atributo com raca, linhagem, grimorio ou equipado no nome"))
    local items, sample = Hunt.bag()
    if not items then
        table.insert(out, "  nao li a mochila: " .. string.sub(tostring(LocalPlayer:GetAttribute("Inventory")), 1, 300))
        return out
    end
    local missing = {}
    for _, it in ipairs(items) do if Hunt.stats[Logic.key(it.name)] == nil and not table.find(missing, it.name) then table.insert(missing, it.name) end end
    if #missing > 0 and not Hunt.scanning and not Hunt.scanned then
        local ok, err = pcall(Hunt.scanItems, missing)
        Hunt.scanned, Hunt.worn = true, nil
        if not ok then State.fault("itens da mochila", err) end
    end
    -- primeiro o equipado, depois o que da atributo, depois o resto
    local function stat(it) return Hunt.stats[Logic.key(it.name)] or { nums = {}, text = "" } end
    local function gives(it) return next(stat(it).nums) ~= nil end
    items = table.clone(items)
    table.sort(items, function(a, b)
        if (a.on == true) ~= (b.on == true) then return a.on == true end
        if gives(a) ~= gives(b) then return gives(a) end
        return a.name < b.name
    end)
    table.insert(out, ("  mochila: %d item(ns) diferentes | atributo do ataque: %s"):format(#items, Hunt.main()))
    local slots, order = {}, {}
    for _, it in ipairs(items) do
        local st = stat(it)
        if gives(it) and st.slot then
            if not slots[st.slot] then slots[st.slot] = { best = {} }; table.insert(order, st.slot) end
            local s = slots[st.slot]
            if it.on then s.on = (s.on and s.on .. " + " or "") .. it.name end
            for name, n in pairs(st.nums) do if not s.best[name] or n > s.best[name].n or n == s.best[name].n and it.on then s.best[name] = { n = n, item = it.name, on = it.on } end end
        end
    end
    table.sort(order)
    table.insert(out, "  melhor por espaco:" .. (#order == 0 and " nenhum item com numero nas tabelas" or ""))
    for _, slot in ipairs(order) do
        local s, parts = slots[slot], {}
        for _, name in ipairs({ "Damage", "Magic", "SkillDamage", "DamageMultiplier", "FlatDamage", "Strength", "WeaponDamage", "Health", "Mana" }) do
            local b = s.best[name]
            if b then table.insert(parts, ("%s: %s (%s)"):format(name, b.on and "o equipado" or b.item, tostring(b.n))) end
        end
        table.insert(out, ("    %s | equipado: %s | %s"):format(slot, s.on or "nada", table.concat(parts, " ; ")))
    end
    if sample then table.insert(out, "  um item cru: " .. Logic.dump(sample, 3, 260)) end
    local rest, size = {}, 0
    for _, it in ipairs(items) do
        local st = stat(it)
        local text = it.name .. (tonumber(it.n) ~= 1 and " x" .. tostring(it.n) or "")
        if it.on or gives(it) then
            local line = ("  %s%s%s"):format(it.on and "[" .. (it.flag or "equipado") .. "] " or "", text, st.text ~= "" and " {" .. st.text .. "}" or "")
            if #it.more > 0 then line ..= " " .. string.sub(table.concat(it.more, " "), 1, 90) end
            size += #line
            if size < 3000 then table.insert(out, line) end
        else
            table.insert(rest, text)
        end
    end
    if size >= 3000 then table.insert(out, "  (a lista continua em GrimoiresHub/mochila.txt)") end
    if #rest > 0 then table.insert(out, "  outros: " .. string.sub(table.concat(rest, ", "), 1, 500)) end
    if Store.available then
        local all = {}
        for _, it in ipairs(items) do table.insert(all, ("%s%s x%s | %s | %s"):format(it.on and "[equipado] " or "", it.name, tostring(it.n), stat(it).text, table.concat(it.more, " "))) end
        pcall(writefile, Store.dir .. "/mochila.txt", table.concat(all, "\n"))
    end
    return out
end

function Farm.report()
    local out = {}
    local function add(...) table.insert(out, string.format(...)) end
    local function section(title, items, max)
        add("\n== %s (%d)", title, #items)
        for i = 1, math.min(#items, max) do table.insert(out, items[i]) end
    end
    local long = { ActiveQuests = 500, EscortReady = 200, SkillLevels = 200, QuestGuide = 200 }
    local noise = { "^QuestDone_", "Tree", "Upg", "^Audio", "^Cooking", "^Crafting", "^Fishing", "^Harvest", "^Mining", "^Guild", "^AdReward", "^Emotes",
        "^EquippedTitle", "^Broom", "^Flight", "^GrimoireS", "^Codes$", "^Appearance", "^Battlepass$", "^Missions$", "^PaidRandom", "Enabled$", "^Dash" }
    -- short: so o que diz algo (o jogador tem mais de 300 atributos, quase todos zerados)
    local function attributes(inst, short)
        local list = {}
        for k, v in pairs(inst:GetAttributes()) do
            local skip = short and (v == false or v == 0 or v == "")
            for _, p in ipairs(noise) do skip = skip or short and string.find(k, p) ~= nil end
            if not skip then table.insert(list, k .. "=" .. string.sub(tostring(v), 1, long[k] or 60)) end
        end
        table.sort(list)
        return table.concat(list, " | ")
    end
    local function children(inst)
        local list = {}
        for _, c in ipairs(inst:GetChildren()) do
            if not c:IsA("BasePart") and #list < 40 then table.insert(list, c.ClassName .. " " .. c.Name) end
        end
        return table.concat(list, " | ")
    end
    local char, hum, root = World.character()
    local from = root and root.Position or Vector3.zero
    local lvl, src = Quest.level()
    add("Grimoires Hub v%d | GameId %s | PlaceId %s | PlaceVersion %s", VERSION, tostring(game.GameId), tostring(game.PlaceId), tostring(game.PlaceVersion))
    add("Nivel: %s (%s) | modo %s | voo %d | status: %s | aviso: %s", tostring(lvl), tostring(src), CONFIG.Farm.Mode,
        CONFIG.Move.FlySpeed, State.status, tostring(State.filling or State.hint))
    add("Economia: %s", Eco.text())
    Gift.report(add)
    if CONFIG.Farm.Mode == "Mine" then Mine.report(add) end -- a copia corta o fim: no modo Minerar, ele vem antes dos itens
    table.insert(out, "Seus itens:")
    local ok, bag = pcall(Farm.bag)
    for _, line in ipairs(ok and bag or { "  erro ao ler: " .. tostring(bag) }) do table.insert(out, line) end
    add("Voo: so vassoura | ja montou %s | montada agora %s | velocidade para encostar %d | puxoes %d (%d em luta) | saltos de skill %d",
        Broom.ok == true and "sim" or Broom.ok == false and "nao" or "?",
        Broom.state() == true and "sim" or "nao", CONFIG.Move.FlySpeed * Move.slow, Move.pullCount, Move.pullFight, Move.dashes)
    local function key(k) return k .. (UserInputService:IsKeyDown(Enum.KeyCode[k]) and " apertado" or " solto") end
    add("Vassoura: %d viagens, %d chegaram | %s, %s%s | %s | %s, %s%s", Broom.trips, Broom.arrived, key("W"), key("Q"),
        Broom.flying and " (viajando)" or "", Broom.turn.n > 0 and ("vai para %.0f graus fora de onde a camera olha"):format(Broom.turn.sum / Broom.turn.n) or "direcao ainda nao medida",
        Broom.rise and ("sobe ate %d studs por segundo com a camera para cima"):format(Broom.rise) or "subida ainda nao medida",
        Broom.sink and ("desce ate %d"):format(-Broom.sink) or "descida ainda nao medida", Broom.nextAt > os.clock() and (" | tenta de novo em %d s"):format(Broom.nextAt - os.clock()) or "")
    for i = math.max(1, #Broom.log - 3), #Broom.log do add("  %s", Broom.log[i]) end
    add("Luta na vassoura: %s | %d acertos montado", Broom.noFight and "os golpes montado nao contaram, luta a pe"
        or Broom.hits > 0 and "funciona" or "ainda nao medida", Broom.hits)
    local sc = Combat.id and Combat.score[Combat.id]
    local how, marks = {}, {}
    for k, n in pairs(Foe.how) do table.insert(how, k .. " " .. n) end
    for k, t in pairs(Foe.traces) do table.insert(marks, { k, t }) end
    table.sort(how)
    table.sort(marks, function(a, b) return a[2].n > b[2].n end)
    add("Revide: %s | golpes levados %d | quem bateu: %s", CONFIG.Combat.HitBack and "ligado" or "desligado", Foe.hits, #how > 0 and table.concat(how, ", ") or "ninguem")
    for _, line in ipairs(Foe.log) do add("  revidou: %s", line) end
    for i = 1, math.min(#marks, 6) do marks[i] = ("%s=%s (%dx)"):format(marks[i][1], marks[i][2].value, marks[i][2].n) end
    add("  ao apanhar mudou: %s", #marks > 0 and table.concat(marks, " | ", 1, math.min(#marks, 6)) or "nada")
    if Foe.other then add("  atributos de outro player: %s", Foe.other) end
    if Dungeon.runs > 0 then
        local d = State.dungeon
        add("Mana Dungeon: entrou %d vez(es) | %d NPCs mortos | %d pergaminho(s) | %d bau(s)%s", Dungeon.runs, Dungeon.kills, Dungeon.scrolls, Dungeon.chests,
            d and (" | la dentro agora, salas %s, %s, inimigos %s"):format(Dungeon.count(d), Dungeon.path(d), tostring(LocalPlayer:GetAttribute("DungeonEnemies"))) or "")
        if d and d.forced then add("  comecou pelo botao") end
        if d then add("  procura: %s%s", d.sweep and "em andamento" or d.swept and "terminou" or "desligada no hub", Dungeon.hunted(d)) end
        for _, line in ipairs(Dungeon.log) do add("  dungeon: %s", line) end
        for _, line in ipairs(Dungeon.trail) do add("  sala %s", line) end
        for _, line in ipairs(Dungeon.takes) do add("  pegou: %s", line) end
        for _, kind in ipairs({ "pergaminho", "bau", "tela", "npc", "prompt", "objeto" }) do
            for _, line in ipairs(Dungeon.notes[kind]) do add("  %s: %s", kind, line) end
        end
    end
    Hunt.readAt = -99
    Hunt.read()
    add("World boss: %s | %s | mortos: %s", CONFIG.Farm.Mode == "World" and "ligado" or "desligado", Hunt.line(), next(Hunt.kills) and Logic.dump(Hunt.kills, 2, 200) or "nenhum")
    for _, l in ipairs(Shell.log) do add("  protecao: %s%s", l.n > 1 and l.n .. "x, a ultima: " or "", l.line) end
    if #Shell.texts > 0 then
        local out = {}
        for _, l in ipairs(Shell.texts) do table.insert(out, ("%d s '%s' em %s"):format(l.at, l.text, l.path)) end
        add("  textos novos na tela nessas lutas: %s", table.concat(out, " ; "))
    end
    for _, l in ipairs(Hunt.long) do add("  luta: %s", l.text) end
    for _, line in ipairs(Hunt.log) do add("  luta: %s", line) end
    for _, r in ipairs(Hunt.list) do
        local items = {}
        for _, item in ipairs(r.on and r.items or {}) do
            local st = Hunt.stats[Logic.key(item)]
            local verdict, text = Hunt.judge(item)
            table.insert(items, (r.says and r.says[item] or item) .. (not st and " {nao achei}" or not st.material and st.text ~= "" and " {" .. st.text .. "}" or "")
                .. (verdict and " [" .. (verdict == "melhor" and "melhor: " or "") .. text .. "]" or ""))
        end
        add("  %s%s | %s | drops (%s): %s", r.on and "[x] " or "[ ] ", r.name, not r.seen and "sem painel" or r.up and "vivo" or Hunt.left(r) and "nasce em " .. Logic.formatTime(Hunt.left(r)) or "?",
            #r.items > 0 and r.from or "nao lidos", r.on and string.sub(table.concat(items, ", "), 1, 600) or string.sub(table.concat(r.show or r.items, ", "), 1, 160))
    end
    if CONFIG.Farm.Mode ~= "Mine" then Mine.report(add, true) end
    add("Mortes: %d | na posicao atual perde %s da vida por minuto%s", Combat.deaths, sc and (sc.near or 0) > 1 and ("%d%%"):format(Combat.hurt(sc) * 6000) or "?",
        Combat.guard and " | medindo posicoes onde apanhe menos" or "")
    for _, line in ipairs(Combat.deathLog) do add("  morreu: %s", line) end
    add("Luta: deu a vez ao jogo %d vez(es)%s", Move.yields, #Move.log > 0 and " | puxoes:" or " | nenhum puxao")
    if next(Move.tally) then add("  puxoes por motivo: %s", Move.reasons()) end
    if Move.lateText() ~= "" then add("  skill que ainda andava com ele depois de o hub voltar: %s", Move.lateText()) end
    for _, line in ipairs(Move.log) do add("  puxao: %s", line) end
    add("Noclip: %d paredes abertas no caminho, %d abertas agora%s", Move.opened, (function() local n = 0; for _ in pairs(Move.open) do n += 1 end; return n end)(),
        Broom.bump and (" | ainda assim parou %d vez(es), a ultima em: %s"):format(Broom.bumps, Broom.bump) or "")
    if Move.landing or Move.landed then add("Ao desligar: %s", Move.landing and "ainda descendo ate um piso" or "solto num piso, " .. Move.landed) end
    add("Ataque: %s | calibrado: %s | golpes %d | acertos %d | sem lugar para clicar %d | abates %d | missoes %d", Combat.setup(), tostring(Combat.calibrated),
        Combat.clicks, Combat.hits, Combat.noSpot or 0, State.kills, State.missions)
    for i = math.max(1, #Combat.log - 5), #Combat.log do add("  posicao medida: %s", Combat.log[i]) end -- a lista inteira fica no fim, que a copia corta
    add("Arma: na mao %s | tecla do slot apertada %d vezes%s | ataque por %s | pedido de ataque do jogo %s", tostring(Combat.armed(Combat.parts(Combat.setup()))),
        Combat.presses, Combat.blind >= 2 and " (nao mudou a leitura)" or "", Combat.way() == "Remote" and "pedido do jogo" or "clique", Combat.remote() and "achado" or "NAO achado")
    local skills = {}
    for _, k in ipairs({ "Z", "X", "C", "V", "E" }) do table.insert(skills, k .. "=" .. tostring(Combat.skillState(k))) end
    add("Mouse livre: %s | mira das skills: %d pedidos do jogo achados, resposta %s, %d trocadas", tostring(CONFIG.Farm.FreeMouse), #Combat.aim.hooks,
        tostring(Combat.aim.kind), Combat.aim.swaps)
    add("Skills: %s | usadas %d", table.concat(skills, " "), Combat.casts)
    add("Vida: Humanoid %s | barra %s | Mastery %s", hum and ("%d/%d"):format(hum.Health, hum.MaxHealth) or "morto",
        tostring(Screen.value(NAMES.Vitals, "Health")), tostring(Screen.value(NAMES.Mastery, "Bar")))
    local q = State.quest
    add("Missao: %s | placas lidas: %d", q and ("%s %s/%s (%s)"):format(q.mob, tostring(q.cur), tostring(q.max), q.source) or "nenhuma", World.routeRead or 0)
    local tr = Quest.readTracked()
    add("Rastreada: %s | bussola: %s m | ultima opcao de dialogo: %s", tr and ("%s [%s] %s/%s"):format(tr.text, tr.kind,
        tostring(tr.cur), tostring(tr.max)) or "nenhuma", tostring(Nav.distance()), tostring(State.lastChoice))
    local at, escort = Quest.target(tr), Quest.escort()
    add("Alvo dado pelo jogo: %s | ponto lido: %s | texto '%s' | guia %s | escolta %s", at and ("%.0f, %.0f, %.0f"):format(at.X, at.Y, at.Z) or "nao usado", tostring(LocalPlayer:GetAttribute(NAMES.QuestPos)),
        tostring(LocalPlayer:GetAttribute(NAMES.QuestText)), tostring(LocalPlayer:GetAttribute("QuestGuide")),
        escort and ("%s, raio %s, posicao %s"):format(tostring(escort.name), tostring(escort.radius), tostring(escort.pos)) or "nenhuma")
    add("Escolhas apertadas: %s", #Input.log > 0 and table.concat(Input.log, " | ") or "nenhuma")
    for _, line in ipairs(Quest.talks) do add("  conversa: %s", line) end
    add("Camara AFK: protecao %s | reabrir depois da troca de place: %s | sinais %d, o ultimo ha %d s", tostring(CONFIG.Safety.AntiAfk),
        type(Afk.queue) == "function" and "o executor tem" or "o executor NAO tem", Afk.signs, math.min(os.clock() - Afk.at, 9999))
    section("Trocas de place e avisos de AFK", Afk.saved.log, 12)
    section("Objetos do jogo com AFK no nome", Afk.names(), 15)
    add("Recompensas: pegar sozinho %s | passe %d | conquistas %d | pegas %d | XP em dobro %d s | pontos parados %d | divisao automatica do jogo %s (%s)",
        tostring(CONFIG.Prize.Auto), Prize.number("SeasonClaimable"), Prize.number("AchievementsReady"), Prize.got, Prize.number("DoubleExp"), Prize.number("Points"),
        tostring(LocalPlayer:GetAttribute("AutoPassOn")), tostring(LocalPlayer:GetAttribute("AutoPassSplit")))
    section("Recompensas: o que o hub apertou", Prize.log, 10)
    section("Botoes de pegar recompensa", Prize.describe(), 5)
    add("Missoes diarias e semanais: %s", Logic.dump(Logic.unpack(LocalPlayer:GetAttribute("Missions") or ""), 5, 900))
    section("Pedidos do jogo com nome de recompensa, ponto, titulo ou masmorra", Prize.remotes(), 30)
    section("Objetos com Dungeon no nome", Prize.dungeons(), 10)
    section("Comeco das etapas", Track.starts, 8)
    section("Etapas que travaram (o hub farmou outra coisa e voltou depois)", Park.log, 10)
    section("Etapas que nao sao de matar", Act.log, 10)
    for _, n in ipairs(Act.notes) do
        table.insert(out, n.title)
        for i = 1, math.min(#n.lines, 30) do table.insert(out, n.lines[i]) end
    end
    local faults = {}
    for _, f in ipairs(State.faults) do table.insert(faults, ("%s (%d vezes): %s"):format(f.where, f.n, f.err)) end
    section("Erros internos do hub", faults, 8)
    local all, other = Farm.questMap()
    add("Etapas nas tabelas do jogo: %d, das quais %d nao sao de matar nem de conversar (todas em GrimoiresHub/missoes.txt)", #all, #other)
    local quest = Farm.questData()
    if quest then add("Missao atual nos dados do jogo: %s", quest) end
    local bosses = {}
    for _, b in ipairs(Boss.list) do
        local k, at = Logic.key(b.name), Store.position("mobs", b.name)
        if at or Boss.alive[k] then
            table.insert(bosses, ("%s | nivel %s | %s | nasce em %s | volta em %s s | %d mortos"):format(b.name, tostring(b.level), Boss.state(b.name),
                at and ("%d, %d, %d"):format(at.X, at.Y, at.Z) or "?", Boss.respawn[k] and ("%d"):format(Boss.respawn[k]) or "?", Boss.kills[k] or 0))
        end
    end
    add("Espera do boss: %s | missao anterior %s | %d mobs mortos na espera | missoes ativas ao mesmo tempo: no maximo %d", CONFIG.Quest.BossFill and "farma" or "parado",
        tostring(Boss.previous(State.quest and State.quest.mob or CONFIG.Farm.Boss)), Boss.filled, Quest.most or 0)
    add("Proxima missao: %s", Quest.nextNote or "a atual ainda serve")
    add("Marcador do jogo: %s | CurrentQuest %s | LastQuest %s%s", Quest.readMark() and Quest.mark.name or "nenhum", tostring(LocalPlayer:GetAttribute("CurrentQuest")),
        tostring(LocalPlayer:GetAttribute("LastQuest")), #Quest.markLog > 0 and " | mudancas:" or "")
    for _, line in ipairs(Quest.markLog) do add("  marcou: %s", line) end
    local signs = {}
    for _, e in ipairs(ROUTE) do
        if e.level and e.level >= (Quest.level() or 0) - 400 then
            local at = Store.position("givers", e.model)
            table.insert(signs, ("%s | %s | nivel %d%s | x%s | %s"):format(e.id, e.model, e.level, e.top and " a " .. e.top or "", tostring(e.count or "?"),
                at and ("%d, %d, %d"):format(at.X, at.Y, at.Z) or "lugar desconhecido"))
        end
    end
    section("Missoes do seu nivel, das placas e tabelas", signs, 14)
    if Quest.rows then add("NPCs de missao nas tabelas do jogo: %d%s", #Quest.rows, Quest.rows[1] and (" | exemplo: %s, nivel %s a %s"):format(Quest.rows[1].npc, tostring(Quest.rows[1].level), tostring(Quest.rows[1].top)) or "") end
    add("Boss visto vivo de longe: voltou %d vez(es)%s | mais longe que um boss vivo apareceu: %s%s", Boss.backs or 0, Boss.backLog and ", a ultima: " .. Boss.backLog or "",
        Boss.reach.name and ("%s a %d studs"):format(Boss.reach.name, Boss.reach.dist) or "nenhum", Boss.panelBad > os.clock() and " | o painel disse vivo sem ter boss: ignorado" or "")
    for i, x in ipairs(Boss.panels()) do
        if i <= 12 then add("  painel %s | %s | %s", x.name, x.up == nil and "sem sinal claro" or x.up and "vivo" or "morto", x.says ~= "" and x.says or "sem texto") end
    end
    add("Ultima missao na espera: pegou %d, completou %d, repetiu %d, pegou a do boss de novo %d | %s%s", Boss.takes or 0, Boss.swaps or 0, Boss.repeats or 0, Boss.retakes or 0,
        Boss.takeLog or "ainda nao tentou", Store.place().swap and " | agora: " .. tostring(Store.place().swap.phase) or "")
    if Boss.turns.n then add("Transformacao: %d vista(s) | a ultima: %s", Boss.turns.n, Boss.turns.text) end
    add("Boss escolhido: %s", CONFIG.Farm.Boss ~= "" and CONFIG.Farm.Boss or "nenhum")
    section("Bosses vistos", bosses, 24)
    section("Baus de boss", State.chestLog, 6)
    section("Teste das posicoes", Combat.log, 16)
    if #Spy.lines > 0 then section("Pedidos gravados", Spy.lines, 60) end

    add("\n== Personagem")
    if char then
        add("atributos: %s", attributes(char))
        add("filhos: %s", children(char))
    end
    add("atributos do jogador: %s", attributes(LocalPlayer, true))
    local mob = World.hostiles(from, 2000)[1]
    if mob then
        add("\n== Mob mais perto: %s | vida %d/%d | %d st", mob.model.Name, mob.hum.Health, mob.hum.MaxHealth, mob.dist)
        add("atributos: %s", attributes(mob.model))
        add("filhos: %s", children(mob.model))
    end

    local remotes = {}
    for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then
            table.insert(remotes, (d.ClassName == "RemoteFunction" and "RF " or "RE ") .. string.gsub(d:GetFullName(), "^ReplicatedStorage%.", ""))
        end
    end
    section("Remotes (so nomes)", remotes, 100)
    local names, data = Farm.gameData()
    section("Modulos do jogo", names, 60)
    section("Dados dos modulos", data, 12)

    local npcs, prompts, seen = {}, {}, {}
    for h in pairs(World.humanoids) do
        local model = h.Parent
        if model and model:IsA("Model") and not World.isPlayer(model) then
            local r = World.rootOf(model)
            local parent = model.Parent and model.Parent:GetFullName() or "?"
            local id = parent .. "/" .. Logic.key(model.Name)
            if r and not seen[id] then
                seen[id] = true
                table.insert(npcs, ("%s | em %s | vida %d/%d | %d st | nomes: %s"):format(model.Name, parent, h.Health, h.MaxHealth,
                    (r.Position - from).Magnitude, (string.gsub(table.concat(World.namesOf(model), " ; "), "\n", " / "))))
            end
        end
    end
    for p in pairs(World.prompts) do
        local pos = World.promptPos(p)
        if pos and (pos - from).Magnitude < 300 then
            table.insert(prompts, ("%s | objeto '%s' | acao '%s' | segurar %.1fs"):format(p:GetFullName(), p.ObjectText, p.ActionText, p.HoldDuration))
        end
    end
    local texts, buttons, boxes, tools, levels = {}, {}, {}, {}, {}
    local s = Screen.scan(true)
    for _, t in ipairs(s.texts) do
        if Logic.parseCount(t.Text) or Logic.levelFromText(t.Text) or Logic.objective(t.Text) or Logic.markerDistance(t.Text) then
            table.insert(texts, ("'%s' em %s"):format(t.Text, t:GetFullName()))
        end
    end
    local choices = {}
    for _, c in ipairs(Screen.choices()) do
        if c.digit or CLOSE_WORDS[c.word] or Quest.pickWord({ c }, ACCEPT_WORDS) then
            table.insert(choices, ("'%s' tecla %s | %s %s"):format(c.text, tostring(c.digit), c.gui.ClassName, c.gui:GetFullName()))
        end
    end
    for _, b in ipairs(s.buttons) do table.insert(buttons, ("'%s' em %s"):format(Screen.buttonText(b), b:GetFullName())) end
    for _, d in ipairs(LocalPlayer:GetDescendants()) do
        if d:IsA("TextBox") then table.insert(boxes, ("'%s' em %s"):format(d.PlaceholderText, d:GetFullName())) end
        if d:IsA("Tool") then table.insert(tools, d.Name) end
        if d:IsA("ValueBase") and string.find(string.lower(d.Name), "level", 1, true) then
            table.insert(levels, ("%s = %s"):format(d:GetFullName(), tostring(d.Value)))
        end
    end
    section("Ferramentas (Tool) com o jogador", tools, 40)
    section("Escolhas do dialogo", choices, 20)
    section("Missoes, contadores e niveis na tela", texts, 40)
    section("Prompts a menos de 300 st", prompts, 40)
    section("NPCs e mobs", npcs, 120)
    section("Valores com nome de nivel", levels, 30)
    section("Botoes na tela", buttons, 80)
    section("Campos de texto", boxes, 20)
    World.anchorAt = nil
    World.anchor("")
    local anchors = {}
    for name, pos in pairs(World.anchors) do table.insert(anchors, ("%s em %d, %d, %d"):format(name, pos.X, pos.Y, pos.Z)) end
    section("Pontos com nome de NPC ou mob", anchors, 60)
    local text = table.concat(out, "\n")
    if Store.available then pcall(writefile, Store.dir .. "/relatorio.txt", text) end
    local short = #text > 12000 and string.sub(text, 1, 12000) .. "\n(cortado aqui; completo em GrimoiresHub/relatorio.txt)" or text
    local copied = type(setclipboard) == "function" and pcall(setclipboard, short)
    return text, copied
end

------------------------------------------------------------------------------------------------
-- Interface
------------------------------------------------------------------------------------------------
local UI = { updaters = {}, tabs = {}, tabButtons = {}, controls = {} }

function UI.build()
    local C = {
        bg = Color3.fromRGB(17, 15, 27), side = Color3.fromRGB(23, 20, 37), card = Color3.fromRGB(31, 27, 49),
        item = Color3.fromRGB(45, 39, 71), stroke = Color3.fromRGB(62, 54, 96),
        text = Color3.fromRGB(243, 240, 252), dim = Color3.fromRGB(163, 155, 190),
        accent = Color3.fromRGB(139, 92, 246), accent2 = Color3.fromRGB(192, 110, 248),
        gold = Color3.fromRGB(245, 196, 81), gold2 = Color3.fromRGB(255, 226, 150),
        good = Color3.fromRGB(74, 222, 150), danger = Color3.fromRGB(232, 72, 85), danger2 = Color3.fromRGB(246, 120, 100),
    }
    local WHITE = Color3.new(1, 1, 1)
    local BOLD, MEDIUM, REGULAR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham

    local function guiParent()
        if type(gethui) == "function" then
            local ok, h = pcall(gethui)
            if ok and h then return h end
        end
        local ok, core = pcall(function()
            local cg = game:GetService("CoreGui")
            local probe = Instance.new("Folder")
            probe.Parent = cg
            probe:Destroy()
            return cg
        end)
        return ok and core or LocalPlayer:WaitForChild("PlayerGui")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "GrimoiresHub"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 50
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = guiParent()
    State.gui = gui
    State.espFolder = Instance.new("Folder")
    State.espFolder.Name = "Esp"
    State.espFolder.Parent = gui
    local uiScale = Instance.new("UIScale")
    uiScale.Parent = gui

    ---------------- pecas ----------------
    local function make(class, parent, props)
        local i = Instance.new(class)
        for k, v in pairs(props) do i[k] = v end
        i.Parent = parent
        return i
    end
    local function round(inst, r) make("UICorner", inst, { CornerRadius = UDim.new(0, r) }) end
    local function outline(inst, color, t)
        return make("UIStroke", inst, { Color = color, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    end
    local function gradient(inst, a, b, rot)
        return make("UIGradient", inst, { Color = ColorSequence.new(a, b), Rotation = rot or 0 })
    end
    local function pad(inst, x, y)
        make("UIPadding", inst, { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y), PaddingBottom = UDim.new(0, y) })
    end
    local function list(inst, gap)
        make("UIListLayout", inst, { Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder })
    end
    local function frame(parent, props)
        props.BorderSizePixel = 0
        return make("Frame", parent, props)
    end
    local function label(parent, str, size, color, font, props)
        local l = make("TextLabel", parent, {
            BackgroundTransparency = 1, Text = str, TextSize = size, TextColor3 = color or C.text, Font = font or REGULAR,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        })
        for k, v in pairs(props or {}) do l[k] = v end
        return l
    end
    local function textButton(parent, str, size, props)
        local b = make("TextButton", parent, {
            Text = str, TextSize = size, Font = BOLD, TextColor3 = C.text, BackgroundColor3 = C.item, AutoButtonColor = false, BorderSizePixel = 0,
        })
        for k, v in pairs(props or {}) do b[k] = v end
        return b
    end
    local function anim(inst, props)
        TweenService:Create(inst, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end
    -- Atualiza so quando o valor muda (evita recriar tweens a cada volta).
    local function watch(get, apply)
        local last = {}
        table.insert(UI.updaters, function()
            local v = get()
            if v ~= last[1] then last[1] = v; apply(v) end
        end)
    end

    local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

    -- Arrasta com mouse ou toque sem deixar sair da tela; onTap quando quase nao houve movimento.
    local function draggable(handle, target, onTap)
        local from, origin, moved
        connect(handle.InputBegan, function(i)
            if isPress(i) then from, origin, moved = i.Position, target.AbsolutePosition + GuiService:GetGuiInset(), false end
        end)
        connect(UserInputService.InputChanged, function(i)
            if not from or not isMove(i) then return end
            local d = i.Position - from
            if math.abs(d.X) + math.abs(d.Y) > 8 then moved = true end
            if not moved then return end
            local vp, sz, s = workspace.CurrentCamera.ViewportSize, target.AbsoluteSize, uiScale.Scale
            local x = math.clamp(origin.X + d.X, 0, math.max(0, vp.X - sz.X))
            local y = math.clamp(origin.Y + d.Y, 0, math.max(0, vp.Y - sz.Y))
            target.Position = UDim2.fromOffset(x / s, y / s)
        end)
        connect(UserInputService.InputEnded, function(i)
            if from and isPress(i) then
                from = nil
                if not moved and onTap then onTap() end
            end
        end)
    end

    ---------------- janela ----------------
    local W, H = 520, 356
    local window = frame(gui, { Name = "Window", Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.bg, Active = true })
    round(window, 14)
    outline(window, C.stroke)

    local header = frame(window, { Name = "Header", Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Active = true })
    local logo = frame(header, { Size = UDim2.fromOffset(32, 32), Position = UDim2.fromOffset(12, 9), BackgroundColor3 = WHITE })
    round(logo, 9)
    gradient(logo, C.gold2, C.gold, 60)
    label(logo, "G", 19, C.bg, BOLD, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    label(header, "Grimoires Hub", 16, C.text, BOLD, { Position = UDim2.fromOffset(54, 8), Size = UDim2.fromOffset(200, 18) })
    label(header, "Grimoires Era  ·  v" .. VERSION, 11, C.dim, MEDIUM, { Position = UDim2.fromOffset(54, 27), Size = UDim2.fromOffset(200, 14) })

    local pill = frame(header, { Size = UDim2.fromOffset(92, 24), Position = UDim2.new(1, -144, 0, 13), BackgroundColor3 = C.card })
    round(pill, 12)
    local pillDot = frame(pill, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(12, 8), BackgroundColor3 = C.dim })
    round(pillDot, 4)
    local pillText = label(pill, "PARADO", 11, C.dim, BOLD, { Position = UDim2.fromOffset(27, 0), Size = UDim2.new(1, -30, 1, 0) })

    local minBtn = textButton(header, "–", 18, { Name = "Minimize", Size = UDim2.fromOffset(32, 28), Position = UDim2.new(1, -44, 0, 11) })
    round(minBtn, 8)
    frame(window, { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 50), BackgroundColor3 = C.stroke })

    local side = frame(window, { Size = UDim2.new(0, 112, 1, -51), Position = UDim2.fromOffset(0, 51), BackgroundTransparency = 1 })
    pad(side, 10, 10)
    list(side, 4)
    local content = frame(window, { Size = UDim2.new(1, -122, 1, -61), Position = UDim2.fromOffset(112, 61), BackgroundTransparency = 1 })

    ---------------- bolinha e barra (hub minimizado) ----------------
    local bubble = textButton(gui, "", 14, { Name = "Bubble", Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 18, 0.62, 0), BackgroundColor3 = WHITE, Visible = false }) -- abaixo do painel da missao
    round(bubble, 29)
    gradient(bubble, C.accent2, C.accent, 60)
    local ring = outline(bubble, C.stroke, 3)
    label(bubble, "G", 22, WHITE, BOLD, { Size = UDim2.new(1, 0, 0, 38), Position = UDim2.fromOffset(0, 4), TextXAlignment = Enum.TextXAlignment.Center })
    local bubbleCount = label(bubble, "", 11, C.gold2, BOLD, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 36), TextXAlignment = Enum.TextXAlignment.Center })

    local bar = frame(gui, { Name = "StatusBar", Size = UDim2.fromOffset(360, 30), Position = UDim2.new(0.5, -180, 0.1, 0), BackgroundColor3 = C.bg, BackgroundTransparency = 0.15, Visible = false })
    round(bar, 15)
    outline(bar, C.stroke)
    local barText = label(bar, "", 12, C.text, MEDIUM, { Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(14, 0), TextXAlignment = Enum.TextXAlignment.Center })

    ---------------- tela preta ----------------
    -- Bem maior que a janela: o UIScale do hub vai ate 0.6 e encolheria um quadro do tamanho exato.
    local dark = frame(gui, { Name = "Dark", Size = UDim2.fromScale(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = -10, Visible = false })
    local night = frame(gui, { Name = "Night", Size = UDim2.fromOffset(460, 230), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ZIndex = -9, Visible = false })
    local function line(y, h, size, color, font)
        return label(night, "", size, color, font, { Size = UDim2.new(1, 0, 0, h), Position = UDim2.fromOffset(0, y), TextXAlignment = Enum.TextXAlignment.Center })
    end
    line(0, 16, 12, C.dim, MEDIUM).Text = "Tela preta ligada. O farm continua."
    local nightStatus, nightMission, nightHint, nightStats = line(26, 28, 20, C.text, BOLD), line(60, 18, 13, C.dim, MEDIUM), line(82, 18, 12, C.gold, REGULAR), line(110, 18, 13, C.text, MEDIUM)
    local wake = textButton(night, "VOLTAR A VER O JOGO  (F7)", 14, { Name = "Wake", Size = UDim2.fromOffset(260, 42), Position = UDim2.new(0.5, -130, 0, 148), BackgroundColor3 = C.accent, Visible = false })
    round(wake, 11)
    connect(wake.MouseButton1Click, function() CONFIG.Eco.Black = false; markDirty() end)
    UI.controls.Wake = wake
    State.hubFrames = { window, bubble, bar, wake }

    local function fit()
        local vp = workspace.CurrentCamera.ViewportSize
        uiScale.Scale = math.clamp(math.min(vp.X / 860, vp.Y / 480), 0.6, 1.15) * CONFIG.UI.Scale
    end
    local function center()
        local vp, s = workspace.CurrentCamera.ViewportSize, uiScale.Scale
        window.Position = UDim2.fromOffset(math.max(0, (vp.X / s - W) / 2), math.max(0, (vp.Y / s - H) / 2))
    end
    fit()
    center()
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function() fit(); center() end)

    function UI.setMinimized(on)
        CONFIG.UI.Minimized = on
        markDirty()
        window.Visible, bubble.Visible = not on, on
        bar.Visible = on and CONFIG.UI.StatusBar
    end
    connect(minBtn.MouseButton1Click, function() UI.setMinimized(true) end)
    draggable(header, window)
    draggable(bubble, bubble, function() UI.setMinimized(false) end)

    ---------------- abas e controles ----------------
    local function selectTab(name)
        for n, page in pairs(UI.tabs) do
            local on = n == name
            page.Visible = on
            anim(UI.tabButtons[n], { BackgroundTransparency = on and 0 or 1, TextColor3 = on and C.text or C.dim })
            UI.tabButtons[n]:FindFirstChild("Mark").Visible = on
        end
    end
    local order = 0
    local function nextOrder() order += 1; return order end

    local function tab(name)
        local b = textButton(side, "   " .. name, 13, {
            Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.card, BackgroundTransparency = 1, Font = MEDIUM, TextColor3 = C.dim,
            TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrder(),
        })
        round(b, 8)
        local mark = frame(b, { Name = "Mark", Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(0, 8), BackgroundColor3 = C.gold, Visible = false })
        round(mark, 2)
        local page = make("ScrollingFrame", content, {
            Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.stroke, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
        })
        make("UIPadding", page, { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10) })
        list(page, 8)
        UI.tabs[name], UI.tabButtons[name] = page, b
        connect(b.MouseButton1Click, function() selectTab(name) end)
        return page
    end

    local function card(page, title)
        local f = frame(page, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.card, LayoutOrder = nextOrder() })
        round(f, 10)
        pad(f, 12, 10)
        list(f, 8)
        if title then label(f, title, 13, C.text, BOLD, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = nextOrder() }) end
        return f
    end
    local function row(c, h) return frame(c, { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nextOrder() }) end
    local function rowText(r, name, desc, right)
        label(r, name, 13, C.text, MEDIUM, { Size = UDim2.new(1, -right, 0, desc and 16 or 28), TextTruncate = Enum.TextTruncate.AtEnd })
        if desc then label(r, desc, 11, C.dim, REGULAR, { Size = UDim2.new(1, -right, 0, 14), Position = UDim2.fromOffset(0, 17) }) end
    end
    local function note(c, get, color)
        local l = label(c, "", 12, color or C.dim, REGULAR, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, Visible = false, LayoutOrder = nextOrder() })
        watch(get, function(v) l.Text = v or ""; l.Visible = v ~= nil and v ~= "" end)
        return l
    end

    local function toggle(c, name, desc, tbl, key, after)
        local r = row(c, desc and 32 or 28)
        rowText(r, name, desc, 52)
        local sw = textButton(r, "", 12, { Size = UDim2.fromOffset(42, 24), Position = UDim2.new(1, -42, 0.5, -12) })
        round(sw, 12)
        local knob = frame(sw, { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE })
        round(knob, 9)
        connect(sw.MouseButton1Click, function()
            tbl[key] = not tbl[key]
            markDirty()
            if after then after(tbl[key]) end
        end)
        watch(function() return tbl[key] == true end, function(on)
            anim(sw, { BackgroundColor3 = on and C.accent or C.item })
            anim(knob, { Position = UDim2.fromOffset(on and 21 or 3, 3) })
        end)
        UI.controls[name] = sw
    end

    local function slider(c, name, tbl, key, min, max, step, suffix, after)
        local r = row(c, 36)
        rowText(r, name, nil, 80)
        local val = label(r, "", 12, C.gold, BOLD, { Size = UDim2.fromOffset(76, 28), Position = UDim2.new(1, -76, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
        local track = textButton(r, "", 12, { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 1, -7) })
        round(track, 3)
        local fill = frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent })
        round(fill, 3)
        local knob = frame(track, { Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE })
        round(knob, 7)
        local dragging = false
        local function fromX(x)
            local w = track.AbsoluteSize.X
            if w <= 0 then return end
            local rel = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
            tbl[key] = math.clamp(min + math.floor(rel * (max - min) / step + 0.5) * step, min, max)
            markDirty()
            if after then after() end
        end
        connect(track.InputBegan, function(i) if isPress(i) then dragging = true; fromX(i.Position.X) end end)
        connect(UserInputService.InputChanged, function(i) if dragging and isMove(i) then fromX(i.Position.X) end end)
        connect(UserInputService.InputEnded, function(i) if isPress(i) then dragging = false end end)
        watch(function() return tbl[key] end, function(v)
            local rel = math.clamp((v - min) / (max - min), 0, 1)
            fill.Size, knob.Position = UDim2.fromScale(rel, 1), UDim2.fromScale(rel, 0.5)
            val.Text = (step < 1 and ("%.2f"):format(v) or tostring(math.floor(v + 0.5))) .. suffix
        end)
        UI.controls[name] = track
    end

    -- Botoes lado a lado; so um fica marcado.
    local function choice(c, name, options, tbl, key, after)
        local f = frame(c, { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = C.bg, LayoutOrder = nextOrder() })
        round(f, 9)
        for i, o in ipairs(options) do
            local b = textButton(f, o[2], 12, {
                Size = UDim2.new(1 / #options, -6, 1, -6), Position = UDim2.new((i - 1) / #options, 3, 0, 3), BackgroundColor3 = C.accent, Font = MEDIUM,
            })
            round(b, 7)
            connect(b.MouseButton1Click, function()
                tbl[key] = o[1]
                markDirty()
                if after then after() end
            end)
            watch(function() return tbl[key] == o[1] end, function(on)
                anim(b, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and WHITE or C.dim })
            end)
            UI.controls[name .. "/" .. o[1]] = b
        end
    end

    -- Etiquetas que ligam e desligam, em linhas de `per`.
    local function chips(c, names, tbl, per, size)
        for start = 1, #names, per do
            local r = row(c, 26)
            for i = 0, per - 1 do
                local n = names[start + i]
                if n then
                    local b = textButton(r, n, size or 11, { Size = UDim2.new(1 / per, -4, 1, 0), Position = UDim2.new(i / per, 2, 0, 0), Font = MEDIUM, TextTruncate = Enum.TextTruncate.AtEnd })
                    round(b, 7)
                    connect(b.MouseButton1Click, function()
                        tbl[n] = not tbl[n] or nil
                        markDirty()
                    end)
                    watch(function() return tbl[n] == true end, function(on)
                        anim(b, { BackgroundColor3 = on and C.accent or C.item, TextColor3 = on and WHITE or C.dim })
                    end)
                    UI.controls["chip/" .. n] = b
                end
            end
        end
    end

    local function input(c, name, desc, placeholder, get, set)
        local r = row(c, 32)
        rowText(r, name, desc, 150)
        local box = make("TextBox", r, {
            Size = UDim2.fromOffset(140, 28), Position = UDim2.new(1, -140, 0.5, -14), BackgroundColor3 = C.bg, BorderSizePixel = 0, Font = MEDIUM,
            TextSize = 12, TextColor3 = C.text, PlaceholderText = placeholder, PlaceholderColor3 = C.dim, ClearTextOnFocus = false, Text = get(),
            TextTruncate = Enum.TextTruncate.AtEnd,
        })
        round(box, 7)
        outline(box, C.stroke)
        connect(box.FocusLost, function()
            set(box.Text)
            box.Text = get()
            markDirty()
        end)
        UI.controls[name] = box
        return box
    end

    local function action(c, str, fn, style)
        local b = textButton(c, str, 13, { Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(), BackgroundColor3 = style == "danger" and C.danger or C.item })
        round(b, 9)
        connect(b.MouseButton1Click, function() fn(b) end)
        UI.controls[str] = b
        return b
    end

    ---------------- Inicio ----------------
    local home = tab("Início")
    local live = card(home)
    local r1 = row(live, 18)
    local statusText = label(r1, "", 14, C.text, BOLD, { Size = UDim2.new(1, -70, 1, 0) })
    local timeText = label(r1, "", 12, C.dim, MEDIUM, { Size = UDim2.fromOffset(66, 18), Position = UDim2.new(1, -66, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
    local r2 = row(live, 28)
    local missionText = label(r2, "", 12, C.dim, MEDIUM, { Size = UDim2.new(1, -60, 0, 16) })
    local missionCount = label(r2, "", 12, C.gold, BOLD, { Size = UDim2.fromOffset(56, 16), Position = UDim2.new(1, -56, 0, 0), TextXAlignment = Enum.TextXAlignment.Right })
    local track = frame(r2, { Size = UDim2.new(1, 0, 0, 7), Position = UDim2.fromOffset(0, 21), BackgroundColor3 = C.bg })
    round(track, 4)
    local progress = frame(track, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE })
    round(progress, 4)
    gradient(progress, C.gold, C.gold2)
    note(live, function() return State.filling or State.hint end, C.gold)

    local tiles = row(home, 50)
    local function tile(i, name, get)
        local t = frame(tiles, { Size = UDim2.new(0.25, -6, 1, 0), Position = UDim2.new((i - 1) * 0.25, (i - 1) * 2, 0, 0), BackgroundColor3 = C.card })
        round(t, 10)
        local v = label(t, "", 17, C.text, BOLD, { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 8), TextXAlignment = Enum.TextXAlignment.Center })
        label(t, name, 11, C.dim, MEDIUM, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 30), TextXAlignment = Enum.TextXAlignment.Center })
        watch(get, function(x) v.Text = x end)
    end
    tile(1, "Nível", function() return tostring(Quest.level() or "?") end)
    tile(2, "Abates", function() return tostring(State.kills) end)
    tile(3, "Missões", function() return tostring(State.missions) end)
    tile(4, "Vida", function()
        local _, hum = World.character()
        return hum and ("%d%%"):format(World.health(hum) * 100) or "-"
    end)

    -- UIGradient tambem pinta o texto do proprio objeto: por isso o texto fica num TextLabel filho
    local startBtn = textButton(home, "", 15, { Name = "Start", Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = WHITE, LayoutOrder = nextOrder() })
    local startText = label(startBtn, "", 15, WHITE, BOLD, { Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center })
    round(startBtn, 11)
    local startFill = gradient(startBtn, C.accent, C.accent2)
    connect(startBtn.MouseButton1Click, function() Farm.set(not State.farming) end)
    UI.controls.Start = startBtn

    local what = card(home, "O que fazer")
    choice(what, "Modo", { { "Auto", "Por nível" }, { "Current", "Missão atual" }, { "Mobs", "Só mobs" }, { "Boss", "Boss" } }, CONFIG.Farm, "Mode", function() State.quest = nil end)
    choice(what, "Modo", { { "World", "World boss" }, { "Mine", "Minerar" } }, CONFIG.Farm, "Mode", function() State.quest = nil end)
    note(what, function()
        return ({ Auto = "Pega a melhor missão para o seu nível, mata os mobs e repete.",
            Current = "Segue a missão rastreada no jogo: conversa, mata, coleta, entrega e faz os minijogos. Se uma etapa travar, farma e volta nela depois.",
            Mobs = "Sem missão: mata os mobs marcados na aba Missões.",
            World = "Vai nos world bosses marcados na aba Boss." .. (CONFIG.Farm.WorldFill and " Sem nenhum vivo, faz a missão atual." or " Sem nenhum vivo, espera o próximo."),
            Mine = "Vai nos minérios marcados na aba Minerar." .. (CONFIG.Farm.MineFill and " Sem nenhum à vista, faz a missão atual." or " Sem nenhum à vista, espera."),
            Boss = CONFIG.Farm.Boss == "" and "Sem missão: mata só um boss. Escolha qual na aba Boss."
                or ("Caça %s. Enquanto ele está morto, farma a missão anterior ou mobs do seu nível."):format(CONFIG.Farm.Boss) })[CONFIG.Farm.Mode]
    end)
    local away = card(home, "Quando você sai do computador")
    toggle(away, "Não cair na câmara AFK", "Dá sinais de presença; se for levado, volta e religa o farm", CONFIG.Safety, "AntiAfk")
    note(away, function()
        return CONFIG.Safety.AntiAfk and type(Afk.queue) ~= "function"
            and "Seu executor não reabre o hub sozinho depois de uma troca de place. Coloque o link do hub no autoexec dele." or nil
    end, C.gold)
    toggle(away, "Mouse livre", "O hub não move nem clica com o seu mouse", CONFIG.Farm, "FreeMouse")
    toggle(away, "Mouse só quando você sair", "Só em minijogo de clique, 90 s depois de você parar", CONFIG.Farm, "MouseWhenAway")

    local xmas = card(home, "Evento de Natal")
    toggle(xmas, "Pegar presentes de Natal", "Larga tudo, pega todos e mata quem sair deles", CONFIG.Farm, "Gifts")
    note(xmas, function() return CONFIG.Farm.Gifts and Gift.line() or nil end)
    local eco = card(home, "Economia para farmar AFK")
    toggle(eco, "Tela preta", "Esconde o jogo e mostra só o status. F7 liga e desliga", CONFIG.Eco, "Black")
    toggle(eco, "Gráficos leves", "Sem sombras, partículas e efeitos. Ao desligar, volta", CONFIG.Eco, "Light")
    choice(eco, "FPS", { { 0, "FPS livre" }, { 60, "60" }, { 45, "45" }, { 30, "30" } }, CONFIG.Eco, "Fps")
    note(eco, function()
        if type(setfpscap) ~= "function" then return "Seu executor não tem a função que limita o FPS." end
        return ("FPS agora: %s. Nos minijogos o limite sobe para 60 sozinho."):format(Eco.fps and math.floor(Eco.fps + 0.5) or "?")
    end)

    ---------------- Missoes ----------------
    local missions = tab("Missões")
    local prefs = card(missions, "Preferências")
    input(prefs, "Meu nível", "Vazio: o hub lê do jogo", "automático", function()
        return CONFIG.Quest.Level > 0 and tostring(CONFIG.Quest.Level) or ""
    end, function(t)
        local n = tonumber(t)
        CONFIG.Quest.Level = n and math.clamp(math.floor(n), 0, 100000) or 0
    end)
    toggle(prefs, "Repetir missão", "Aperta Repeat Quest quando a missão termina", CONFIG.Quest, "AutoRepeat")
    toggle(prefs, "Ir para a próxima missão", "No modo Missão atual: terminou a sua, vai na que o jogo marcar", CONFIG.Quest, "NextUp")
    toggle(prefs, "Missões de boss", "Duas mortes num boss: volta às comuns por 15 min", CONFIG.Quest, "Bosses")
    toggle(prefs, "Farmar enquanto o boss não nasce", "Repete a sua última missão e volta na hora em que o boss nasce", CONFIG.Quest, "BossFill")

    local jam = card(missions, "Se uma etapa travar")
    choice(jam, "Travou", { { "Mobs", "Matar mobs" }, { "Boss", "Caçar boss" }, { "Stay", "Insistir nela" } }, CONFIG.Farm, "Stuck", Park.clear)
    note(jam, function()
        local boss = CONFIG.Farm.Boss
        return ({ Mobs = "Sem progresso por 2 a 5 minutos: mata mobs do seu nível e volta na etapa depois de 5, 10 e 20 minutos.",
            Boss = boss == "" and "Escolha um boss na aba Boss. Sem ele, mata mobs do seu nível." or ("Caça %s e, com ele morto, mata mobs do seu nível. Volta na etapa depois."):format(boss),
            Stay = "Fica tentando a mesma etapa sem parar." })[CONFIG.Farm.Stuck]
    end)
    note(jam, function() return State.filling end, C.gold)
    action(jam, "Tentar a etapa de novo agora", function() Park.clear() end)

    local pickMobs = card(missions, "Mobs do modo Só mobs")
    local mobNames = {}
    for _, e in ipairs(ROUTE) do table.insert(mobNames, e.id) end
    chips(pickMobs, mobNames, CONFIG.Farm.Mobs, 3)
    input(pickMobs, "Outros mobs", "Separe por vírgula", "nome do mob", function() return CONFIG.Farm.ExtraMobs end, function(t) CONFIG.Farm.ExtraMobs = string.sub(t, 1, 200) end)

    local routeCard = card(missions, "Rota por nível")
    note(routeCard, function() return "Lida das placas dos NPCs do jogo. Ponto verde: o hub sabe onde o NPC está." end)
    for _, e in ipairs(ROUTE) do
        local r = row(routeCard, 30)
        local dot = frame(r, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(2, 11), BackgroundColor3 = C.item })
        round(dot, 4)
        label(r, e.top and ("%d-%d"):format(e.level, e.top) or tostring(e.level), 12, C.gold, BOLD, { Size = UDim2.new(0, 54, 1, 0), Position = UDim2.fromOffset(18, 0) })
        local name = label(r, e.id .. (e.count and (" ×%d"):format(e.count) or "") .. (e.boss and "  (boss)" or ""), 12, C.text, MEDIUM, { Size = UDim2.new(0.62, -74, 1, 0), Position = UDim2.fromOffset(74, 0) })
        label(r, e.giver, 11, C.dim, REGULAR, { Size = UDim2.new(0.38, 0, 1, 0), Position = UDim2.fromScale(0.62, 0), TextXAlignment = Enum.TextXAlignment.Right })
        watch(function() return Store.position("givers", e.model) ~= nil or (World.giverCache[e.model] or {}).found ~= nil end, function(on) dot.BackgroundColor3 = on and C.good or C.item end)
        watch(function() return State.quest ~= nil and State.quest.entry == e end, function(on) name.TextColor3 = on and C.gold or C.text end)
    end

    ---------------- Minerar ----------------
    local mineTab = tab("Minerar")
    local ore = card(mineTab, "Auto minerar")
    note(ore, Mine.line, C.gold)
    local function mining() return State.farming and CONFIG.Farm.Mode == "Mine" end
    local pick = action(ore, "Minerar", function()
        if mining() then Farm.set(false); return end
        CONFIG.Farm.Mode, State.quest = "Mine", nil
        markDirty()
        Farm.set(true)
    end)
    watch(mining, function(on)
        pick.Text = on and "PARAR" or "MINERAR"
        anim(pick, { BackgroundColor3 = on and C.danger or C.accent })
    end)
    toggle(ore, "Missão enquanto espera", "Sem minério à vista: missão atual, e volta quando um aparecer", CONFIG.Farm, "MineFill")
    for i = 1, 14 do
        local r = row(ore, 28)
        local b = textButton(r, "", 12, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.item })
        round(b, 8)
        local dot = frame(b, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = C.dim })
        round(dot, 4)
        local name = label(b, "", 12, C.text, MEDIUM, { Size = UDim2.new(0.5, -28, 1, 0), Position = UDim2.fromOffset(28, 0), TextTruncate = Enum.TextTruncate.AtEnd })
        local info = label(b, "", 11, C.dim, REGULAR, { Size = UDim2.new(0.5, -10, 1, 0), Position = UDim2.fromScale(0.5, 0), TextXAlignment = Enum.TextXAlignment.Right })
        local function it() return Mine.rows and Mine.rows[i] end
        connect(b.MouseButton1Click, function() if it() then Mine.toggle(it().kind) end end)
        watch(function() return it() ~= nil end, function(on) r.Visible = on end)
        watch(function() return it() and Mine.label(it().kind) or "" end, function(v) name.Text = v end)
        watch(function() return it() ~= nil and it().up > 0 end, function(on) dot.BackgroundColor3 = on and C.good or C.dim end)
        watch(function()
            local x = it()
            if not x then return "" end
            local got = Mine.got[x.kind] and ("  ·  quebrou %d"):format(Mine.got[x.kind]) or ""
            return (x.up > 0 and x.up .. " à vista" or x.known > 0 and x.known .. (x.known == 1 and " lugar conhecido" or " lugares conhecidos") or "ainda não vi") .. got
        end, function(v) info.Text = v end)
        watch(function() return it() ~= nil and Mine.on(it().kind) end, function(on)
            anim(b, { BackgroundColor3 = on and C.accent or C.item })
            info.TextColor3 = on and WHITE or C.dim
        end)
        UI.controls["ore/" .. i] = b
    end
    note(ore, function() return "Roxo: ele minera. Os raros já vêm marcados; toque para mudar. Precisa de uma picareta equipada em Bolsa > Pickaxe." end)

    ---------------- Boss ----------------
    local bossTab = tab("Boss")
    local world = card(bossTab, "World boss")
    note(world, Hunt.line, C.gold)
    local function raiding() return State.farming and CONFIG.Farm.Mode == "World" end
    local raid = action(world, "Caçar world boss", function()
        if raiding() then Farm.set(false); return end
        CONFIG.Farm.Mode, State.quest = "World", nil
        markDirty()
        Farm.set(true)
    end)
    watch(raiding, function(on)
        raid.Text = on and "PARAR" or "CAÇAR WORLD BOSS"
        anim(raid, { BackgroundColor3 = on and C.danger or C.accent })
    end)
    toggle(world, "Fazer a missão na espera", "Sem nenhum vivo: missão atual, e volta quando um nascer", CONFIG.Farm, "WorldFill")
    for i = 1, 24 do
        local r = row(world, 40)
        local b = textButton(r, "", 12, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.item })
        round(b, 8)
        local dot = frame(b, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(10, 9), BackgroundColor3 = C.dim })
        round(dot, 4)
        local name = label(b, "", 12, C.text, MEDIUM, { Size = UDim2.new(0.66, -28, 0, 18), Position = UDim2.fromOffset(28, 3), TextTruncate = Enum.TextTruncate.AtEnd })
        local info = label(b, "", 11, C.dim, REGULAR, { Size = UDim2.new(0.34, -10, 0, 18), Position = UDim2.new(0.66, 0, 0, 3), TextXAlignment = Enum.TextXAlignment.Right })
        local drops = label(b, "", 11, C.dim, REGULAR, { Size = UDim2.new(1, -38, 0, 14), Position = UDim2.fromOffset(28, 22), TextTruncate = Enum.TextTruncate.AtEnd })
        local function it() return Hunt.list and Hunt.list[i] end
        connect(b.MouseButton1Click, function() if it() then Hunt.toggle(it().name) end end)
        watch(function() return it() ~= nil end, function(on) r.Visible = on end)
        watch(function() return it() and it().name or "" end, function(v) name.Text = v end)
        watch(function() return it() ~= nil and it().up == true end, function(on) dot.BackgroundColor3 = on and C.good or C.dim end)
        watch(function()
            local x = it()
            return not x and "" or x.up and "vivo" or Hunt.left(x) and Logic.formatTime(Hunt.left(x)) or "-"
        end, function(v) info.Text = v end)
        watch(function()
            local x = it()
            if not x then return "" end
            return #x.items == 0 and "drops ainda não lidos" or table.concat(x.show, "  ·  ") .. (x.from == "wiki" and "  (wiki)" or "")
        end, function(v) drops.Text = v end)
        watch(function() return it() ~= nil and it().on end, function(on)
            anim(b, { BackgroundColor3 = on and C.accent or C.item })
            info.TextColor3, drops.TextColor3 = on and WHITE or C.dim, on and WHITE or C.dim
        end)
        UI.controls["world/" .. i] = b
    end
    note(world, function() return "Roxo: marcado. Já vem marcado quem dropa algo melhor do que você usa, ou a Dungeon Key. Toque para mudar. Os drops saem do painel do jogo." end)
    local hunt = card(bossTab, "Matar só um boss")
    note(hunt, function()
        local name = CONFIG.Farm.Boss
        return name == "" and "Toque num nome da lista e aperte o botão." or ("%s  ·  %s"):format(name, (Boss.state(name)))
    end, C.gold)
    local function hunting() return State.farming and CONFIG.Farm.Mode == "Boss" end
    local go = action(hunt, "Caçar boss", function()
        if hunting() then Farm.set(false); return end
        if CONFIG.Farm.Boss == "" then return end
        CONFIG.Farm.Mode, State.quest = "Boss", nil
        markDirty()
        Farm.set(true)
    end)
    watch(function() return (hunting() and "PARAR" or CONFIG.Farm.Boss == "" and "ESCOLHA UM BOSS" or "CAÇAR " .. string.upper(CONFIG.Farm.Boss)) end, function(v)
        go.Text = v
        anim(go, { BackgroundColor3 = hunting() and C.danger or CONFIG.Farm.Boss ~= "" and C.accent or C.item })
    end)
    note(hunt, function() return "Vai até ele, mata, abre o baú e espera ele nascer de novo. Não pega missão." end)
    local passing = card(bossTab, "Bosses no caminho")
    toggle(passing, "Matar os bosses do meu nível", "Entre um abate e outro, sem largar a missão de vez", CONFIG.Farm, "BossHunt")
    slider(passing, "Esperar para repetir o mesmo boss", CONFIG.Farm, "BossEvery", 1, 60, 1, " min", function() Boss.rest = {} end)
    note(passing, function() return "Vale nos modos Por nível e Missão atual. O hub vai no boss vivo até o seu nível, abre o baú e volta para a missão." end)
    local pickBoss = card(bossTab, "Escolha o boss")
    input(pickBoss, "Outro boss", "Escreva o nome em inglês", "nome do boss", function() return "" end, function(t)
        if Logic.trim(t) ~= "" then Boss.choose(t); Boss.rebuild() end
    end)
    for i = 1, 24 do -- a lista cresce quando o hub ve um boss novo
        local r = row(pickBoss, 30)
        local b = textButton(r, "", 12, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.item })
        round(b, 8)
        local dot = frame(b, { Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(10, 11), BackgroundColor3 = C.dim })
        round(dot, 4)
        local name = label(b, "", 12, C.text, MEDIUM, { Size = UDim2.new(0.6, -28, 1, 0), Position = UDim2.fromOffset(28, 0), TextTruncate = Enum.TextTruncate.AtEnd })
        local info = label(b, "", 11, C.dim, REGULAR, { Size = UDim2.new(0.4, -10, 1, 0), Position = UDim2.fromScale(0.6, 0), TextXAlignment = Enum.TextXAlignment.Right })
        connect(b.MouseButton1Click, function() if Boss.list[i] then Boss.choose(Boss.list[i].name) end end)
        watch(function() return Boss.list[i] ~= nil end, function(on) r.Visible = on end)
        watch(function() return Boss.list[i] and Boss.list[i].name or "" end, function(v) name.Text = v end)
        watch(function() return Boss.list[i] ~= nil and Boss.find(Boss.list[i].name) ~= nil end, function(on) dot.BackgroundColor3 = on and C.good or C.dim end)
        watch(function()
            local x = Boss.list[i]
            if not x then return "" end
            local level = x.level and ("nv %d"):format(x.level) or ""
            local found, _, _, root = Boss.find(x.name), World.character()
            local dist = found and found.root.Parent and root and ("%d st"):format((found.root.Position - root.Position).Magnitude // 10 * 10)
            return level .. (level ~= "" and dist and "  ·  " or "") .. (dist or "")
        end, function(v) info.Text = v end)
        watch(function() return Boss.list[i] ~= nil and Boss.list[i].name == CONFIG.Farm.Boss end, function(on)
            anim(b, { BackgroundColor3 = on and C.accent or C.item })
            info.TextColor3 = on and WHITE or C.dim
        end)
        UI.controls["boss/" .. i] = b
    end
    note(pickBoss, function() return "Verde: vivo no mapa agora. Boss que o hub vir pela primeira vez entra na lista sozinho." end)

    local cave = card(bossTab, "Mana Dungeon")
    toggle(cave, "Matar os NPCs, pegar o pergaminho e os baús", "Começa sozinho quando você entra nela", CONFIG.Farm, "Dungeon")
    toggle(cave, "Pergaminho antes da luta", "Passa pelas salas procurando e só depois mata os NPCs", CONFIG.Farm, "ScrollFirst")
    local inCave = action(cave, "Já estou na dungeon", function() task.spawn(Dungeon.toggle) end)
    watch(function() return State.dungeon ~= nil and State.farming end, function(on) inCave.Text = on and "Parar a dungeon" or "Já estou na dungeon" end)
    note(cave, function()
        return Dungeon.runs > 0 and ("%d NPCs mortos  ·  %d pergaminhos  ·  %d baús"):format(Dungeon.kills, Dungeon.scrolls, Dungeon.chests) or "Você invoca e entra. Se o hub não começar sozinho, aperte o botão."
    end, C.gold)

    ---------------- Combate ----------------
    local combat = tab("Combate")
    local atk = card(combat, "Ataque")
    note(atk, function()
        if not Combat.id then return "Na primeira luta o hub testa as posições e fica com a que mais acerta." end
        local sc = Combat.score[Combat.id]
        local rate = sc and sc.t > 1 and (" · %.1f acertos por segundo"):format(sc.hits / sc.t) or ""
        return (Combat.calibrated and "Melhor até agora: " or "Testando: ") .. Combat.describe(Combat.id) .. rate
    end, C.gold)
    toggle(atk, "Revidar", "Bate em quem bater em você, player ou NPC, e volta ao que fazia", CONFIG.Combat, "HitBack")
    toggle(atk, "Achar a melhor posição sozinho", "Mede os acertos e o dano que você leva em cada uma", CONFIG.Combat, "AutoStance", Combat.recalibrate)
    action(atk, "Testar as posições de novo", Combat.recalibrate)
    slider(atk, "Tempo entre golpes", CONFIG.Combat, "Interval", 0.1, 1, 0.05, " s")
    slider(atk, "Alcance do golpe", CONFIG.Combat, "Range", 4, 20, 1, " st")
    label(atk, "Slot de ataque", 13, C.text, MEDIUM, { Size = UDim2.new(1, 0, 0, 16), LayoutOrder = nextOrder() })
    choice(atk, "Slot", { { "2", "2 (grimório)" }, { "1", "1 (arma)" }, { "None", "Não sacar" } }, CONFIG.Combat, "Slot", Combat.recalibrate)
    local sk = card(combat, "Skills")
    toggle(sk, "Usar skills", "Aperta as teclas marcadas durante a luta", CONFIG.Combat, "Skills")
    chips(sk, { "Z", "X", "C", "V", "E", "B", "G" }, CONFIG.Combat.SkillKeys, 7, 13)
    slider(sk, "Pausa mínima entre usos da skill", CONFIG.Combat, "SkillInterval", 0.5, 15, 0.5, " s")
    slider(sk, "Alcance das skills", CONFIG.Combat, "SkillRange", 5, 100, 5, " st")
    local fly = card(combat, "Voo")
    note(fly, function()
        if Broom.flying then return "Na vassoura. A câmera acompanha o destino até chegar." end
        if Broom.nextAt > os.clock() and not Broom.waits then return ("A vassoura não montou. Indo a pé; tento de novo em %d s."):format(Broom.nextAt - os.clock()) end
        if Broom.noFight then return "Os golpes não contam em cima da vassoura: viajo nela e luto a pé." end
        return "Vassoura para tudo. Fora dela o hub só anda a pé."
    end)
    action(fly, "Testar de novo a luta na vassoura", function() Broom.noFight, Broom.hits, Broom.misses = false, 0, 0 end)
    choice(fly, "Posição no combate", { { "Glue", "Colado" }, { "Above", "Em cima" }, { "Side", "Do lado" }, { "Under", "Por baixo" } }, CONFIG.Move, "FlyPosition", Combat.recalibrate)
    slider(fly, "Velocidade para encostar no mob", CONFIG.Move, "FlySpeed", 20, 600, 10, " st/s", function() Move.slow = 1 end)
    note(fly, function()
        return Move.slow < 1 and ("O jogo está puxando o personagem de volta, então reduzi para %d studs por segundo."):format(CONFIG.Move.FlySpeed * Move.slow) or nil
    end)
    slider(fly, "Altura em cima do mob", CONFIG.Move, "FlyHeight", 3, 12, 1, " st")
    local safe = card(combat, "Segurança")
    slider(safe, "Fugir com vida abaixo de (0 = nunca)", CONFIG.Safety, "RestBelow", 0, 80, 5, "%")
    slider(safe, "Voltar com vida em", CONFIG.Safety, "ResumeAt", 30, 100, 5, "%")
    slider(safe, "Parar após mortes em 5 min (0 = nunca)", CONFIG.Safety, "MaxDeaths", 0, 10, 1, "")

    ---------------- Visual ----------------
    local visual = tab("Visual")
    local espCard = card(visual, "Marcadores (ESP)")
    toggle(espCard, "Mobs da missão", "Nome, vida e distância", CONFIG.Esp, "Targets")
    toggle(espCard, "Bosses", "Os bosses da rota que estiverem carregados", CONFIG.Esp, "Bosses")
    toggle(espCard, "NPCs de missão", "Quem dá cada missão e o nível dela", CONFIG.Esp, "Givers")
    slider(espCard, "Distância", CONFIG.Esp, "Distance", 100, 2000, 100, " st")

    ---------------- Extras ----------------
    local extras = tab("Extras")
    local prizes = card(extras, "Recompensas grátis")
    toggle(prizes, "Pegar recompensas sozinho", "Passe, conquistas e missões diárias, sem usar o mouse", CONFIG.Prize, "Auto")
    note(prizes, Prize.line, C.gold)
    note(prizes, function()
        local left = Prize.number("DoubleExp")
        return left > 0 and "XP em dobro por mais " .. Logic.formatTime(left) .. "." or "Sem XP em dobro agora."
    end)
    note(prizes, Prize.points, C.gold)
    local codes = card(extras, "Códigos")
    toggle(codes, "Resgatar códigos sozinho", "Uma vez cada; os de XP em dobro, um por vez", CONFIG.Codes, "Auto")
    note(codes, function() return "Se não sair nada, abra o menu do jogo (M) em Info com o campo de código na tela e aperte o botão." end)
    action(codes, "Resgatar códigos ativos", function() task.spawn(Codes.redeem, CODES) end)
    input(codes, "Outro código", "Digite e aperte Enter", "código", function() return "" end, function(t)
        t = Logic.trim(t)
        if t ~= "" then task.spawn(Codes.redeem, { t }) end
    end)
    note(codes, function() return Codes.status end, C.gold)
    local rep = card(extras, "Relatório para ajustes")
    local function record(name, seconds, ask)
        action(rep, name, function(b)
            if Spy.on then return end
            Farm.set(false)
            if not Spy.install() then
                b.Text = "Seu executor não grava. Use Copiar relatório"
                task.delay(4, function() b.Text = name end)
                return
            end
            Spy.raw, Spy.on = {}, true
            for left = seconds, 1, -1 do
                b.Text = ("%s %d s"):format(ask, left)
                task.wait(1)
            end
            Spy.finish()
            local _, copied = Farm.report()
            b.Text = copied and "Copiado! Cole no chat" or "Salvo em GrimoiresHub/relatorio.txt"
            task.delay(5, function() b.Text = name end)
        end)
    end
    note(rep, function() return "Aperte Gravar, bata num mob com a mão e use as skills por 12 segundos, e cole o resultado no chat." end)
    record("Gravar meu ataque", 12, "Bata num mob agora!")
    record("Gravar minha mineração", 15, "Quebre um minério!")
    note(rep, function() return "Para o hub aprender um menu: aperte Gravar e, na mão, pegue uma recompensa, gaste um ponto ou entre numa masmorra." end)
    record("Gravar um menu", 25, "Faça na mão agora!")
    action(rep, "Copiar relatório", function(b)
        local _, copied = Farm.report()
        b.Text = copied and "Copiado! Cole no chat" or (Store.available and "Salvo em GrimoiresHub/relatorio.txt" or "Seu executor não copia nem salva")
        task.delay(4, function() b.Text = "Copiar relatório" end)
    end)
    note(rep, function() return "O jogo guarda a lista de todas as missões. Copie e cole no chat para eu cobrir o que faltar." end)
    local part = 0
    action(rep, "Copiar etapas das missões", function(b)
        local _, other = Farm.questMap()
        local text = table.concat(other, "\n")
        local parts = math.max(1, math.ceil(#text / 11500))
        part = part % parts + 1 -- cada aperto copia o pedaco seguinte, porque o chat corta mensagem longa
        local copied = #other > 0 and type(setclipboard) == "function" and pcall(setclipboard, ("Etapas das missões, parte %d de %d\n"):format(part, parts) .. string.sub(text, (part - 1) * 11500 + 1, part * 11500))
        b.Text = copied and (parts == 1 and "Copiado! Cole no chat" or ("Parte %d de %d copiada. Cole e aperte de novo"):format(part, parts))
            or #other == 0 and "O jogo ainda não carregou a lista" or "Salvo em GrimoiresHub/missoes.txt"
        task.delay(6, function() b.Text = "Copiar etapas das missões" end)
    end)
    local other = card(extras, "Outros")
    toggle(other, "Abrir baú de boss", "Depois de matar o boss, abre o baú e volta à missão", CONFIG.Farm, "BossChests")
    toggle(other, "Abrir baús perto do abate", "Não faz parte das missões", CONFIG.Farm, "LootChests")

    ---------------- Ajustes ----------------
    local settings = tab("Ajustes")
    local look = card(settings, "Janela")
    slider(look, "Tamanho", CONFIG.UI, "Scale", 0.7, 1.3, 0.05, "x", fit)
    toggle(look, "Barra de status", "Aparece no topo com o hub minimizado", CONFIG.UI, "StatusBar")
    note(look, function() return "F6 liga e desliga o farm. F7 liga e desliga a tela preta. Ctrl direito minimiza. End encerra." end)
    local lim = card(settings, "Limites")
    slider(lim, "Parar o farm após", CONFIG.Safety, "StopAfterMin", 0, 480, 15, " min")
    note(lim, function() return CONFIG.Safety.StopAfterMin == 0 and "0 = sem limite de tempo." or nil end)
    local bye = card(settings, "Encerrar")
    local confirmAt = 0
    action(bye, "Encerrar hub", function(b)
        if os.clock() - confirmAt < 3 then
            State.unload()
            return
        end
        confirmAt = os.clock()
        b.Text = "Toque de novo para confirmar"
        task.delay(3, function() b.Text = "Encerrar hub" end)
    end, "danger")

    ---------------- textos ao vivo ----------------
    watch(function() return State.farming end, function(on)
        startText.Text = on and "PARAR FARM" or "INICIAR FARM"
        startFill.Color = on and ColorSequence.new(C.danger, C.danger2) or ColorSequence.new(C.accent, C.accent2)
        pillText.Text, pillText.TextColor3 = on and "LIGADO" or "PARADO", on and C.good or C.dim
        pillDot.BackgroundColor3 = on and C.good or C.dim
        ring.Color = on and C.good or C.stroke
    end)
    watch(function() return State.status end, function(v) statusText.Text = v end)
    watch(function() return Logic.formatTime(Farm.elapsed()) end, function(v) timeText.Text = v end)
    local function missionLine()
        if CONFIG.Farm.Mode == "World" and (Hunt.cur or not CONFIG.Farm.WorldFill or not State.farming or Hunt.waiting()) then
            local n = 0
            for _, k in pairs(Hunt.kills) do n += k end
            return Hunt.line(), "×" .. n, 0
        end
        if CONFIG.Farm.Mode == "Mine" and (State.mining or not CONFIG.Farm.MineFill or not State.farming) then return Mine.line(), "×" .. Mine.total, 0 end
        if CONFIG.Farm.Mode == "Boss" then
            local name = CONFIG.Farm.Boss
            if name == "" then return "Nenhum boss escolhido", "", 0 end
            local state, b = Boss.state(name)
            return name .. "  ·  " .. state, "×" .. (Boss.kills[Logic.key(name)] or 0), b and math.clamp(b.hum.Health / math.max(b.hum.MaxHealth, 1), 0, 1) or 0
        end
        local q = State.quest
        local t = State.tracked
        if not q or (t and t.kind ~= "kill" and CONFIG.Farm.Mode == "Current") then
            local d = t and Nav.distance()
            return t and t.text or "Nenhuma missão ativa", d and ("%d m"):format(d) or "", 0
        end
        local rel = q.max and math.clamp(q.cur / q.max, 0, 1) or 0
        return q.mob .. (q.entry and "  ·  " .. q.entry.giver or ""), ("%d/%s"):format(q.cur, tostring(q.max or "?")), rel
    end
    local reopen = false
    watch(function() return CONFIG.Eco.Black == true end, function(on)
        dark.Visible, night.Visible, wake.Visible = on, on, on
        gui.DisplayOrder = on and 2147483647 or 50 -- na frente de qualquer tela do jogo ou do Roblox
        Eco.cover = on and dark or nil
        if on then reopen = not CONFIG.UI.Minimized; UI.setMinimized(true) elseif reopen then reopen = false; UI.setMinimized(false) end
    end)
    table.insert(UI.updaters, function()
        local name, count, rel = missionLine()
        missionText.Text, missionCount.Text = name, count
        progress.Size = UDim2.fromScale(rel, 1)
        bubbleCount.Text = count
        bar.Visible = CONFIG.UI.Minimized and CONFIG.UI.StatusBar and not dark.Visible
        if dark.Visible then
            nightStatus.Text, nightMission.Text, nightHint.Text = State.status, count ~= "" and name .. "  ·  " .. count or name, State.filling or State.hint or ""
            nightStats.Text = ("Nível %s  ·  %d abates  ·  %d missões  ·  %s  ·  %s FPS"):format(tostring(Quest.level() or "?"), State.kills, State.missions, Logic.formatTime(Farm.elapsed()), Eco.fps and math.floor(Eco.fps + 0.5) or "?")
        end
        barText.Text = count ~= "" and ("%s   |   %s"):format(State.status, count) or State.status
    end)

    selectTab("Início")
    UI.setMinimized(CONFIG.UI.Minimized)
    UI.selectTab, UI.window, UI.bubble, UI.bar, UI.minimize = selectTab, window, bubble, bar, minBtn
end

function UI.refresh()
    for _, fn in ipairs(UI.updaters) do fn() end
end

------------------------------------------------------------------------------------------------
-- Inicio e encerramento
------------------------------------------------------------------------------------------------
function State.unload()
    if not State.running or State.closing then return end
    State.closing = true
    Farm.set(false)
    Move.stop()
    Eco.off()
    if State.gui then State.gui.Enabled = false end
    Move.settle()
    Store.dirty = true
    Store.save()
    State.running = false
    for _, c in ipairs(State.connections) do c:Disconnect() end
    RunService:UnbindFromRenderStep("GrimoiresHubBroom")
    Spy.on = false
    Combat.unhookAim()
    if State.gui then State.gui:Destroy() end
    env.__GrimoiresHub = nil
end

World.loadSigns()
World.readRoute()
Boss.learn()
UI.build()

local function every(seconds, name, fn)
    task.spawn(function()
        while State.running do
            local ok, err = pcall(fn)
            if not ok then State.fault(name, err) end
            task.wait(seconds)
        end
    end)
end

every(0.25, "interface", UI.refresh)
every(0.4, "missao", function()
    State.tracked = Quest.readTracked()
    if State.tracked then State.step, State.stepAt = State.tracked, os.clock() end
    Quest.refresh()
    Quest.readMark()
    if State.farming and not Quest.taking then Boss.swapping() end -- voce mudou de missao no meio de uma viagem: ela para na hora
    Quest.tryRepeat()
    Quest.skipScene()
end)
every(0.4, "tela", Act.learn)
every(0.15, "minijogo", Act.tick)
every(1, "etapa", Park.tick)
every(0.5, "mapa", World.learn)
every(1, "boss", Boss.learn)
every(1, "world boss", Hunt.read)
every(1, "minerio", function() if CONFIG.Farm.Mode == "Mine" or os.clock() - Mine.readAt > 10 then Mine.read() end end) -- nos outros modos so guarda os lugares por onde passa
every(0.5, "vida", Combat.watch)
every(0.15, "revide", Foe.poll)
every(0.5, "esp", Esp.tick)
every(0.25, "economia", Eco.tick)
every(0.5, "presente", function() if CONFIG.Farm.Gifts then Gift.read() end end)
every(5, "config", Store.save)
every(5, "camara AFK", Afk.tick)
every(5, "recompensas", Prize.tick)
every(30, "codigos", Codes.tick)
every(0.1, "farm", function()
    if not State.farming then return end
    local ok, err = pcall(Farm.step)
    if not ok then
        Move.stop()
        State.hint = "Erro no farm: " .. tostring(err)
        State.fault("farm", err)
        task.wait(1)
    end
end)

connect(LocalPlayer.Idled, function() if CONFIG.Safety.AntiAfk then Afk.sign() end end)
connect(LocalPlayer.OnTeleport, Afk.leave)
connect(game:GetService("TeleportService").TeleportInitFailed, function(_, result, message)
    Afk.left = nil
    if Afk.going then Afk.note(("a volta falhou: %s %s"):format(tostring(result), tostring(message))) end
end)

local function watchDeath(char)
    local hum = char:WaitForChild("Humanoid", 10)
    if hum then
        connect(hum.Died, Farm.onDeath)
        Foe.watch(char, hum)
    end
end
if LocalPlayer.Character then task.spawn(watchDeath, LocalPlayer.Character) end
connect(LocalPlayer.CharacterAdded, watchDeath)

connect(UserInputService.InputBegan, function(i, processed)
    if processed then return end
    if i.KeyCode == Enum.KeyCode.F6 then Farm.set(not State.farming)
    elseif i.KeyCode == Enum.KeyCode.F7 then CONFIG.Eco.Black = not CONFIG.Eco.Black; markDirty()
    elseif i.KeyCode == Enum.KeyCode.RightControl then UI.setMinimized(not CONFIG.UI.Minimized)
    elseif i.KeyCode == Enum.KeyCode.End then State.unload() end
end)

env.__GrimoiresHub = {
    Version = VERSION, Job = game.JobId, Unload = State.unload,
    Auto = Afk.saved.at and os.time() - Afk.saved.at < 900 and os.clock() or nil, -- reaberto sozinho depois de uma troca de place
    Config = CONFIG, State = State, Report = Farm.report,
    _test = { Foe = Foe, Logic = Logic, World = World, Screen = Screen, Quest = Quest, Combat = Combat, Move = Move, Broom = Broom, Farm = Farm, Codes = Codes, UI = UI, Store = Store, Input = Input, Nav = Nav, Track = Track, Spy = Spy, Act = Act, Boss = Boss, Park = Park, Afk = Afk, Prize = Prize, Dungeon = Dungeon, Hunt = Hunt, Mine = Mine, Shell = Shell, Eco = Eco, Gift = Gift, ROUTE = ROUTE },
}

if not Farm.gameOk() then State.hint = "Este não é o Grimoires Era novo (place " .. GAME.PlaceId .. "). O farm fica travado aqui." end
notify("Grimoires Hub v" .. VERSION .. " carregado. Aperte INICIAR FARM ou F6.")
task.spawn(function()
    local ok, err = pcall(Afk.arrive)
    if not ok then State.fault("camara AFK", err) end
end)
