# Como colocar um modelo do Meshy (ou outro 3D) num guardião

O jogo troca sozinho o guardião de blocos por um modelo 3D, se você colocar o modelo no lugar certo.
Se o modelo não estiver lá, o jogo continua usando o de blocos (nada quebra).

1. No site do Meshy, baixe o modelo em **FBX** (ou GLB).
2. No Roblox Studio: aba **Home** (ou **Avatar**) > **Import 3D**, escolha o arquivo e clique em **Import**.
   O modelo aparece no Workspace.
3. No **Explorer**, clique com o botão direito em **ReplicatedStorage** > **Insert Object** > **Folder**
   e dê o nome **ModelosMeshy** (exatamente assim). Só precisa fazer isso uma vez.
4. Arraste o modelo importado para dentro de **ModelosMeshy**.
5. Renomeie o modelo com o **id** do guardião (exatamente assim, sem espaço):

| Guardião | Nome do modelo |
|---|---|
| Ember Knight | `EmberKnight` |
| Stone Golem | `StoneGolem` |
| Gale Sprite | `GaleSprite` |
| Frost Warden | `FrostWarden` |
| Volt Fang | `VoltFang` |
| Shade Stalker | `ShadeStalker` |
| Tide Oracle | `TideOracle` |
| Iron Colossus | `IronColossus` |
| Clockwork Sage | `ClockworkSage` |
| Star Weaver | `StarWeaver` |
| Void Monarch | `VoidMonarch` |
| Prism Seraph | `PrismSeraph` |

6. Dê Play e invoque o guardião (tecla Q). O jogo ajusta o tamanho sozinho (6,5 studs de altura)
   e coloca a luz e as chamas de aura em volta.

Ajustes (opcional, no modelo dentro de ModelosMeshy, em **Attributes** > **+**):
- `Altura` (número): muda o tamanho. Ex.: 8 = maior.
- `GirarY` (número): se ele aparecer de costas, coloque 180.

Dica: modelos com menos de 20 mil triângulos funcionam melhor no Roblox (no Meshy, use "Remesh"
para diminuir se precisar).
