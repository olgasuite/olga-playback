# Playback OLGA: especificação da Etapa 1

Software de projeção de imagens para cerimônias de abertura e premiação. Funciona como uma mesa de corte: o operador prepara a PRÓXIMA e a coloca NO AR com um comando.

**A Etapa 1 cobre só imagens estáticas.** Ao final dela o programa já serve para uma cerimônia sem vídeo.

| Etapa | Conteúdo |
|---|---|
| **1 (esta)** | Saída e controle, playlist de imagens, GO/Voltar/Pular, BLACK, CORINGA, atalhos e salvamento automático |
| 2 | Vídeo (play/pause, ao terminar), fade |
| 3 | Rotação, ajuste, zoom e posição por item, com editor visual |
| 4 | Salvar/Abrir show como arquivo, relink, instalação nos dois PCs |

O modelo de dados (seção 7) já reserva os campos das etapas 2 e 3. Assim o formato não muda depois.

---

## 1. Padrão técnico (igual aos alternadores)

- **Arquivos:** `Playback.ps1` e `Playback.vbs` em `OLGA_SOFTWARE\ALTERNADORES`. A instalação copia para `C:\Scripts`. O `.vbs` inicia o PowerShell sem janela, como o `Retorno.vbs`.
- **Código:** PowerShell com C# embutido via `Add-Type`. **Arquivo em ASCII puro.** Textos da interface com acento vão escapados em C# (`"Pr\u00f3xima"`, `"N\u00c3O"`).
- **Interface:** WPF montado em código C#, sem XAML. Referências: `PresentationFramework`, `PresentationCore`, `WindowsBase`, `System.Xaml`, mais `System.Windows.Forms` e `System.Drawing` para o ícone da bandeja e a lista de telas. O processo precisa rodar em STA (o padrão do Windows PowerShell 5.1).
- **Uma instância só:** mutex `Local\OLGA_Playback`. Se o programa já estiver aberto, a segunda chamada só traz a janela de controle para frente e sai.
- **DPI:** o processo é per-monitor DPI aware. As posições da saída são calculadas em pixels físicos da tela.
- **Configurações:** registro em `HKCU\Software\OLGA\Playback` (seção 8).
- **Bandeja e Barra OLGA:** usa um `NotifyIcon` e, como os outros, tenta `. (Join-Path $PSScriptRoot 'BarraCliente.ps1'); [OlgaBarCliente]::Ligar($tray, 'Playback', N)` dentro de `try { } catch { }`. Para escolher `N`, confira em `BarraCliente.ps1` o que esse número representa e use um valor que nenhum alternador use ainda (o Retorno usa 54 e o ModoSessao usa 8).

---

## 2. Janelas

### 2.1 Janela de SAÍDA (projetor)

- **Tela:** a primeira que não é a principal, mesma regra do Retorno. Pode ser trocada no menu (seção 6) e a escolha fica salva em `TelaSaida`.
- **Aparência:** sem borda (`WindowStyle=None`, `ResizeMode=NoResize`), ocupa a tela inteira (`Bounds`, não `WorkingArea`), fundo preto e cursor oculto.
- **Comportamento:** `Topmost=true` e `ShowInTaskbar=false`. **Nunca rouba o foco.** Usa `ShowActivated=false` e o estilo estendido `WS_EX_NOACTIVATE`, para o teclado continuar na janela de controle.
- **Mudança de tela:** escuta `SystemEvents.DisplaySettingsChanged`.
  - Se a tela de saída sumiu (projetor desligado ou modo Duplicar), a saída é escondida e o controle mostra **"SEM SEGUNDA TELA"** em vermelho. O estado continua: a playlist e o que está no ar não se perdem.
  - Quando a tela volta, a saída reaparece com o mesmo conteúdo.
- **Sem segunda tela ao abrir:** a saída fica escondida. O menu oferece **"Saída em janela (teste)"**, que mostra a saída como janela comum redimensionável na tela principal, para ensaiar no notebook.
- **Convivência com o Retorno:** a saída é uma janela comum na tela 2, então o Retorno a captura como qualquer outra. Isso precisa ser testado (seção 10).

### 2.2 Janela de CONTROLE (tela principal)

Janela normal, redimensionável. A posição e o tamanho ficam salvos. **Fechar no X só esconde a janela na bandeja.** A saída continua no ar.

```
+--------------------------------------------------------------------+
| Playback OLGA   [show: Premiacao2026]        SAIDA: Tela 2 1920x1080|
+---------------------------+---------------------------+------------+
|  PROXIMA  (5/12)          |  NO AR  (4/12)        ●  |  [ BLACK ] |
|  +---------------------+  |  +---------------------+  |            |
|  |                     |  |  |                     |  | [CORINGA ] |
|  |   premiado2.jpg     |  |  |   premiado1.jpg     |  |            |
|  +---------------------+  |  +---------------------+  |            |
|  premiado2.jpg            |  premiado1.jpg            |            |
+---------------------------+---------------------------+------------+
|   [ |<< VOLTAR ]      [   GO  (Espaco)   ]      [ PULAR >>| ]       |
+--------------------------------------------------------------------+
| PLAYLIST                                    [+ Importar] [Remover]  |
|  1  [mini] abertura_logo.png                                        |
|  2  [mini] categoria1.jpg                                           |
|  3  [mini] premiado1_cat1.jpg                                       |
|  4 ●[mini] premiado1.jpg          <- NO AR (borda vermelha)         |
|  5 ▶[mini] premiado2.jpg          <- PROXIMA (borda verde)          |
|  6  [mini] ...                                                      |
+--------------------------------------------------------------------+
| Coringa: logo_evento.png   |  Ultimo comando: GO 21:14:07           |
+--------------------------------------------------------------------+
```

- **Monitor NO AR:** mostra **exatamente o que o público vê**, inclusive BLACK e CORINGA. Com BLACK ativo fica preto e aparece a etiqueta "BLACK". Com CORINGA ativo mostra a imagem coringa e a etiqueta "CORINGA". A borda fica vermelha.
  - O monitor é desenhado pelo próprio programa (seção 4), não capturado da tela. Por isso não tem atraso.
  - A proporção do monitor é a da tela de saída. Com 16:9 aparecem barras se a imagem for 4:3, igual ao projetor.
- **Monitor PRÓXIMA:** mostra o item da posição Próxima, já com o enquadramento que terá no ar. Borda verde. No fim da playlist mostra "FIM DA LISTA" e o botão GO fica desabilitado.
- **Botões BLACK e CORINGA:** funcionam como toggle. Quando ligados ficam aceso: fundo vermelho e texto branco. Sem imagem coringa configurada, o botão CORINGA fica desabilitado e a dica diz "defina a imagem coringa no menu".
- **Barra de status:** imagem coringa atual, último comando com hora, e avisos como "SEM SEGUNDA TELA" ou "arquivo não encontrado".

---

## 3. Estados e comandos

### 3.1 Estado

```
itens[]        lista da playlist
idxNoAr        índice do item no ar (-1 = nada ainda, saída preta)
idxProxima     índice da próxima (0..n; n = fim da lista)
black          bool
coringa        bool
```

**O que vai para a saída**, em ordem de prioridade:

1. `black`: preto
2. `coringa`: imagem coringa
3. `idxNoAr >= 0`: item no ar
4. senão: preto

### 3.2 Comandos

| Comando | Efeito |
|---|---|
| **GO** | Se `idxProxima < n`: `idxNoAr = idxProxima`, `idxProxima++`, **desliga BLACK e CORINGA**. Corte seco nesta etapa (o fade vem na 2). No fim da lista não faz nada. |
| **PULAR** | `idxProxima = min(idxProxima+1, n)`. Não mexe no ar. |
| **VOLTAR** | `idxProxima = max(idxProxima-1, 0)`. Não mexe no ar. |
| **BLACK** | Alterna `black`. Não perde o item no ar nem a próxima. |
| **CORINGA** | Alterna `coringa`. Se ligar CORINGA com BLACK ativo, o preto continua por cima; ao sair do BLACK, aparece o coringa. |
| **Duplo clique num item** | `idxProxima = aquele item`. **Não põe no ar.** Só o GO coloca algo no ar. |
| **Ir para o início** | `idxProxima = 0`. |

Por que o GO desliga o BLACK? GO quer dizer "isto vai ao ar". Para preparar algo debaixo do preto, basta mover a Próxima com Voltar, Pular ou duplo clique. O monitor PRÓXIMA mostra o que vai entrar.

### 3.3 Proteções

- **Tecla segurada não repete comando.** Ignorar `IsRepeat` em GO, BLACK e CORINGA.
- **Bloqueio de 300 ms entre dois GO,** para evitar pular um item com toque duplo no passador.
- **Remover o item NO AR:** a imagem continua na saída, porque os bitmaps são independentes da lista. `idxNoAr` vira -1 e o monitor NO AR mostra "(removido da lista)". A saída só muda no próximo GO, BLACK ou CORINGA.
- **Reordenar ou remover itens** reajusta `idxNoAr` e `idxProxima` para continuarem apontando para os mesmos itens.
- **Arquivo sumiu do disco:** o item aparece na lista com um ícone de alerta e o nome em vermelho. Se ele chegar à Próxima, o monitor mostra "ARQUIVO NÃO ENCONTRADO". O GO nele **não muda a saída**, mantém o que está no ar e mostra o aviso na barra de status.
- **Sair do programa** (menu da bandeja) com algo no ar pede confirmação: "A saída vai apagar. Sair?"

---

## 4. Renderização (o mesmo para saída, NO AR e PRÓXIMA)

Um único componente, chamado aqui de `Palco`, desenha um item numa área do tamanho da tela de saída. A janela de saída usa um Palco em tamanho real. Os monitores NO AR e PRÓXIMA usam o mesmo Palco dentro de um `Viewbox`. Assim os três são idênticos por construção.

**Etapa 1: só *Fit*.** A imagem é proporcional, inteira e centralizada, com preto nas sobras. Os campos de ajuste, rotação, zoom e posição já existem no item (seção 7) e o Palco já os aplica, mas nesta etapa todos ficam no padrão. O editor vem na Etapa 3.

Ordem das transformações, já pensada para a Etapa 3:

```
1. orientação EXIF (correção automática, ver abaixo)
2. rotação do item (0/90/180/270)
3. ajuste (fit/fill/stretch) usando as dimensões já rotacionadas
4. zoom (escala em torno do centro)
5. posição (deslocamento em % da tela)
```

**Orientação EXIF:** o WPF **não** aplica sozinho a orientação de fotos de celular e câmera. Ler a tag 274 (`/app1/ifd/{ushort=274}` no `BitmapMetadata`, com `try/catch`) e corrigir antes de tudo. Os valores 1, 3, 6 e 8 cobrem os casos reais; os espelhados (2, 4, 5, 7) podem virar só a rotação equivalente.

**Carregamento:**

- `BitmapImage` com `CacheOption=OnLoad`, para não travar o arquivo no disco, e `Freeze()`.
- **Imagem de saída:** decodificar com `DecodePixelWidth` ou `DecodePixelHeight` limitado ao tamanho da tela de saída. Uma foto 6000x4000 não precisa ocupar 96 MB.
- **Pré-carregar a PRÓXIMA** numa thread de fundo sempre que `idxProxima` mudar. O GO tem que ser instantâneo e trocar uma imagem já decodificada. Manter em cache só o item no ar, a próxima e o coringa.
- **Miniaturas:** `DecodePixelWidth=160`, carregadas em segundo plano à medida que a lista é preenchida.
- **Coringa:** carregada e mantida em memória o tempo todo.

---

## 5. Teclado

Os atalhos valem sempre que a janela de controle tem foco. Tratar em `PreviewKeyDown` da janela, porque a lista não pode "comer" espaço e setas.

| Tecla | Comando |
|---|---|
| **Espaço** | GO |
| **→** ou **↓** ou **Page Down** | PULAR |
| **←** ou **↑** ou **Page Up** | VOLTAR |
| **B** ou **.** | BLACK |
| **C** | CORINGA |
| **Home** | Próxima = início |
| **Delete** | Remover item selecionado (só com foco na lista; pede confirmação se for o item NO AR) |
| **Ctrl+I** | Importar |

Page Up, Page Down e **.** são o que a maioria dos passadores de slide envia. Com isso o passador já funciona sem configurar nada. Esc **não** tem função: é tecla de pânico comum e não deve fazer nada inesperado ao vivo.

---

## 6. Playlist, importação e menus

- **Importar:** botão **+ Importar** (diálogo com múltipla seleção) ou arrastar arquivos e pastas para a lista.
  - Uma pasta importa as imagens dela em ordem natural de nome: `2.jpg` vem antes de `10.jpg`.
  - Os itens entram **depois do item selecionado**, ou no fim se nada estiver selecionado.
- **Formatos:** `.jpg .jpeg .png .bmp .gif` (primeiro quadro) `.tif .tiff`. Também `.webp .heic` se o codec estiver instalado no Windows: tentar decodificar e, se falhar, marcar o item como erro.
- **Vídeos** (`.mp4 .mov .m4v .wmv .avi .mkv .webm`) são recusados nesta etapa, com o aviso: "vídeo entra na etapa 2".
- **Reordenar** arrastando dentro da lista. A seleção múltipla com Shift e Ctrl vale para remover e arrastar.
- **Cada linha mostra:** número, miniatura, nome do arquivo, ● vermelho se estiver no ar, ▶ verde se for a próxima. Item com erro mostra o ícone de alerta.
- **Clique simples** só seleciona. **Duplo clique** define a Próxima (seção 3.2).
- **Botão direito num item:** *Definir como próxima*, *Usar como coringa*, *Mostrar no Explorer*, *Remover*.

**Menu da janela de controle** (botão ☰) **e da bandeja:**

- Abrir controle
- Tela de saída: Automático (primeira não principal) / lista das telas com nome e resolução / Saída em janela (teste)
- Imagem coringa…
- Limpar playlist (com confirmação)
- Sobre
- Sair

---

## 7. Modelo de dados e salvamento automático

Nesta etapa não existe "Salvar como". A playlist é **salva sozinha** em `%APPDATA%\OLGA\Playback\atual.json` a cada mudança, com espera de 1 s e gravação atômica: grava em `.tmp` e depois renomeia. Ao abrir, o programa recarrega a lista. **Nada vai ao ar ao abrir:** `idxNoAr = -1`, saída preta, e `idxProxima` restaurado.

Este formato será o do arquivo de show da Etapa 4. A serialização usa `JavaScriptSerializer` (`System.Web.Extensions`), que já vem no .NET Framework.

```json
{
  "formato": "olga-playback",
  "versao": 1,
  "nome": "Premiacao2026",
  "coringa": "C:\\Eventos\\Premiacao2026\\logo_evento.png",
  "proxima": 4,
  "itens": [
    {
      "id": "a1b2c3d4",
      "arquivo": "C:\\Eventos\\Premiacao2026\\premiado1.jpg",
      "tipo": "imagem",
      "nota": "",
      "ajuste": "fit",
      "rotacao": 0,
      "zoom": 1.0,
      "posX": 0.0,
      "posY": 0.0,
      "video": null
    }
  ]
}
```

- `tipo`: `"imagem"` nesta etapa. A Etapa 2 acrescenta `"video"`.
- `ajuste`: `"fit"`, `"fill"` ou `"stretch"`. Só `fit` nesta etapa.
- `rotacao`: 0, 90, 180 ou 270, em graus horários, aplicada **depois** do EXIF.
- `zoom`: 1.0 = ajuste puro.
- `posX` e `posY`: deslocamento em fração da tela (-1..1).
- `video`: reservado para a Etapa 2 (`loop`, `volume`, `aoTerminar`).
- `nota`: reservado (nota do operador).
- Campo desconhecido ao ler é **ignorado, não apaga o arquivo**. Versão maior que a suportada abre só para leitura e mostra um aviso.

---

## 8. Registro: `HKCU\Software\OLGA\Playback`

| Valor | Tipo | Uso |
|---|---|---|
| `TelaSaida` | string | `"auto"` ou o `DeviceName` da tela (ex.: `\\.\DISPLAY2`) |
| `SaidaJanela` | dword | 1 = modo teste em janela |
| `Coringa` | string | caminho da imagem coringa (também vai no JSON; o registro é o padrão para shows novos) |
| `Controle_X`, `_Y`, `_W`, `_H` | dword | posição da janela de controle (revalidar contra `AllScreens`, como o Retorno faz) |
| `Controle_Visivel` | dword | reabre visível ou na bandeja |
| `UltimaPasta` | string | pasta inicial do diálogo Importar |

---

## 9. Fora do escopo da Etapa 1

- Vídeo, áudio e fade: Etapa 2
- Edição de rotação, ajuste, zoom e posição: Etapa 3
- Salvar como, abrir, relink e instalador para os dois PCs: Etapa 4
- Texto sobre a imagem, controle remoto, MIDI e Stream Deck: talvez depois. Os atalhos de teclado já servem de ponte.

---

## 10. Critérios de aceite (testar no DESKTOP-LG com projetor ou segunda tela)

1. Abrir pelo `.vbs`: não aparece console. O ícone aparece na bandeja e na Barra OLGA, se ela estiver aberta. A saída fica preta na tela 2.
2. Importar uma pasta com 20 imagens misturadas (paisagem, retrato, foto de celular deitada pelo EXIF, PNG com transparência). A ordem é natural e as miniaturas aparecem sem travar a janela.
3. Espaço coloca cada uma no ar **sem atraso perceptível**. A foto de celular entra em pé. O PNG transparente aparece sobre preto.
4. O monitor NO AR é idêntico à saída. O PRÓXIMA mostra a seguinte. Setas e Page Up/Down movem só a PRÓXIMA.
5. Com espaço segurado, só um GO acontece. Dois toques em menos de 300 ms também dão um só.
6. B apaga e volta para a mesma imagem. C mostra o coringa. B com C ativo dá preto, e ao sair do B volta o coringa. GO com BLACK ativo põe a próxima no ar e apaga o BLACK.
7. A janela de saída nunca recebe foco: clicar no projetor (com ModoSessao desligado) não tira os atalhos do controle.
8. **O Retorno mostra a saída do Playback normalmente.** O Ctrl+clique no Retorno não causa efeito na saída, que não tem nada clicável.
9. Desligar o projetor ou ir para Duplicar com Ctrl+Alt+B: aparece "SEM SEGUNDA TELA" e o estado é mantido. Voltar para Estender: a saída reaparece com a mesma imagem.
10. Renomear no disco um arquivo da lista: o item fica em vermelho e o GO nele não altera a saída.
11. Fechar no X: o controle vai para a bandeja e a saída continua. Sair pelo menu com algo no ar: pede confirmação.
12. Fechar e reabrir: a playlist e a próxima voltam, e nada vai ao ar sozinho.
13. **Convivência com o TelaPreta:** com o TelaPreta ligado, confirmar quem fica por cima e anotar. O BLACK do Playback é independente do TelaPreta.
14. Abrir o `.vbs` duas vezes: continua uma instância só, e o controle vem para frente.

---

## 11. Ordem sugerida de implementação

1. Esqueleto: mutex, STA, DPI, bandeja, Barra OLGA, leitura e gravação do registro.
2. Janela de saída: detecção de tela, sem foco, `DisplaySettingsChanged`.
3. `Palco` com fit e EXIF. Monitores NO AR e PRÓXIMA usando o mesmo Palco.
4. Estado e comandos (GO, Pular, Voltar, BLACK, CORINGA) com as proteções.
5. Playlist: importar, arrastar, reordenar, miniaturas em segundo plano, menu de contexto.
6. Salvamento automático.
7. Passar pelos critérios de aceite.
