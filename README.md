# Playback OLGA

<!-- aviso-ia -->
> **Feito com IA.** O código deste repositório foi escrito pelo **Claude Code** (inteligência artificial da Anthropic), a partir das especificações, dos testes e da revisão do autor. Leia antes de usar, como faria com qualquer código.

Programa para Windows que projeta imagens, vídeos e janelas ao vivo em cerimônias (abertura de festival, premiação), operado como uma mesa de corte: a lista do show fica na tela principal e o público vê só a saída no projetor (segunda tela).

## O que faz

- **Monitores PRÓXIMA e NO AR** na janela de controle. O NO AR mostra exatamente o que o público vê. **GO** põe a próxima no ar; **BLACK** e **CORINGA** cobrem a saída na hora. Transição por corte ou fade (0,5 s, 1 s, 2 s).
- **Vídeo** tocado pelo libmpv: play/pause, voltar ao início, barra de tempo e GO automático no fim. Por item, dá para ficar no último quadro, ir para preto ou repetir, e ajustar o volume. Legenda `.srt` ao lado do vídeo entra sozinha.
- **Vídeo que o Windows não abre** (ProRes, por exemplo) é convertido sozinho para MP4 H.264 pelo ffmpeg ao importar. O original não é alterado.
- **Enquadramento por item**: girar, encaixar, preencher, esticar, zoom (também digitado) e posição, num editor que não mexe no projetor até o OK.
- **Janela ao vivo**: uma janela do Windows (navegador, PowerPoint...) aparece na saída pela composição do Windows, sem captura e sem atraso. Ela também pode ser levada para o projetor e operada pelos monitores.
- **Show como arquivo** (`.olgashow`), com caminhos relativos: levando a pasta do show para outro PC, os arquivos são achados. Se algum faltar, o programa procura numa pasta pelo nome e tamanho.
- **Painel de áudio**: VU por canal, saída de áudio e mudo, formato (kHz/bits), tom de teste por canal e retorno no fone.
- **Modo sessão próprio** enquanto está aberto: sem suspensão, sem proteção de tela, sons do sistema mudos, mouse preso na tela principal e tela estendida imposta. Ao recolher, tudo volta como estava.
- **Colunas de detalhes** na lista (tipo, datas, tamanho, duração, resolução, taxas de bits, quadros por segundo) e **temas** de cores.
- Funciona sozinho ou junto dos [Alternadores OLGA](https://github.com/olgasuite/olga-alternadores): se a Barra OLGA estiver instalada, o ícone aparece nela.

## Arquivos

| Arquivo | O que é |
|---|---|
| `Playback.ps1` | o programa (PowerShell + WPF, com C# compilado na hora) |
| `PlaybackAudio.cs` | VU, saída de áudio, tom de teste, retorno e modo sessão |
| `Playback.vbs` | abre o programa sem janela do PowerShell |
| `monta_audio.ps1`, `criar_tarefa_uac.ps1` | apoio do instalador |
| `OlgaPlayback.iss` | instalador (Inno Setup) |
| `ESPEC_Playback_OLGA_Etapa1.md` | especificação da primeira etapa |

O `ffmpeg.exe` e a `libmpv-2.dll` não estão no repositório. Para montar o instalador, coloque na pasta um ffmpeg e uma libmpv-2 para Windows 64 bits.

Histórico de versões: no cabeçalho do `Playback.ps1`.
