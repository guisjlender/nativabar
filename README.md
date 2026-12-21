<p align="center">
  <img src="docs/icone.png" width="128" alt="Ícone do NativaBar: uma cuia de chimarrão que vira rádio">
</p>

<h1 align="center">NativaBar</h1>

<p align="center">
  A <b>Rádio Nativa Norte Gaúcho 94.3 FM</b> (Carazinho/RS) na barra de menu do Mac.<br>
  Um clique e o chimarrão já tem trilha sonora. 🧉
</p>

<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-1C2A21">
  <img alt="Apple Silicon e Intel" src="https://img.shields.io/badge/Apple%20Silicon%20%2B%20Intel-universal-1C2A21">
  <img alt="Swift" src="https://img.shields.io/badge/Swift-SwiftUI-F2C230">
  <img alt="Licença MIT" src="https://img.shields.io/badge/licen%C3%A7a-MIT-C8362E">
</p>

<p align="center">
  <img src="docs/painel.png" width="380" alt="Painel do NativaBar aberto: botão de play, volume, ouvintes agora, clima em Carazinho, qualidade e estilo">
</p>

## Por que existe

Para quem só escuta **uma** rádio, abrir um app cheio de anúncios, listas e menus é demais.
O NativaBar faz uma coisa só: toca a Nativa. Fica quietinho na barra de menu, sem ícone no Dock, e abre um painel simples quando você clica.

## O que tem

| | |
|---|---|
| ▶️ **Play / stop** | Botão grande, ou a barra de espaço com o painel aberto. Sempre volta ao **ao vivo**, sem tocar áudio velho do buffer. |
| 🔊 **Volume** | Independente do volume do Mac, e o app lembra o último nível. |
| 👂 **Ouvintes agora** | Quantas pessoas estão no stream da rádio neste momento. |
| ☀️ **Clima em Carazinho** | Temperatura, condição e vento na cidade da rádio. |
| 🔁 **Reconexão automática** | Se a internet piscar, o stream volta sozinho. |
| 🚀 **Abrir junto com o Mac** | Uma caixinha no painel. |

### Ícone da barra de menu

Um ícone vetorial *template*, no padrão da Apple: o macOS pinta sozinho no modo claro e no escuro.

| Parada | Tocando |
|:---:|:---:|
| <picture><source media="(prefers-color-scheme: dark)" srcset="docs/barra-parada-escura.svg"><img src="docs/barra-parada-clara.svg" width="54" alt="Cuia com bomba: rádio parada"></picture> | <picture><source media="(prefers-color-scheme: dark)" srcset="docs/barra-tocando-escura.svg"><img src="docs/barra-tocando-clara.svg" width="54" alt="Cuia com ondas de rádio: tocando"></picture> |

## Instalar

Precisa do **macOS 14 (Sonoma) ou mais novo**. Funciona em Mac com Apple Silicon e com Intel.

### Jeito rápido (Terminal)

```bash
curl -fsSL https://raw.githubusercontent.com/guisjlender/nativabar/main/install.sh | bash
```

O script baixa a última versão, coloca em `/Applications` e abre o app. Procure a cuia na barra de menu.

### Jeito manual

1. Baixe o **`NativaBar.zip`** na página de [Releases](https://github.com/guisjlender/nativabar/releases/latest).
2. Abra o zip e arraste o **NativaBar** para a pasta **Aplicativos**.
3. Na primeira vez, o macOS vai avisar que não conseguiu verificar o desenvolvedor (o app não é notarizado pela Apple, que exige conta paga).
   Clique em **Concluído**, vá em **Ajustes do Sistema → Privacidade e Segurança** e clique em **Abrir Mesmo Assim** no aviso do NativaBar.

> Se você usa o macOS 14, também funciona clicar com o botão direito no app → **Abrir**.

### Desinstalar

Feche pelo botão **Sair** do painel e apague o `NativaBar.app` da pasta Aplicativos.

## Compilar você mesmo

Só precisa das ferramentas de linha de comando do Xcode (`xcode-select --install`). Nada de projeto Xcode: é um arquivo Swift só.

```bash
git clone https://github.com/guisjlender/nativabar.git
cd nativabar
./build.sh            # gera build/NativaBar.app (universal) e build/NativaBar.zip
./build.sh instalar   # gera e instala em /Applications
```

## Como funciona

- **O stream** é o da própria rádio, num servidor [AzuraCast](https://www.azuracast.com/) da YoungTech:
  `https://cast2.youngtech.radio.br/listen/nativacarazinho/radio` (AAC, 32 kbps). Abre em qualquer player, como VLC ou Safari.
- **Ouvintes agora** vem da API pública desse servidor (`/api/nowplaying/nativacarazinho`).
- **Clima** vem da [Open-Meteo](https://open-meteo.com/), que é gratuita e não pede chave.
- O servidor não informa o nome da música que está tocando, por isso o painel não mostra "tocando agora".

Tudo é feito com o que já vem no macOS: `AVPlayer` para o áudio, `NSStatusItem` + `NSPopover` + SwiftUI para a interface, e `SMAppService` para abrir junto com o Mac.
Nenhuma dependência, nenhum rastreamento: o app só conversa com o servidor do stream e com a Open-Meteo.

## Se a rádio mudar de endereço

Troque a URL em `streamURL`, no topo do [`NativaBar.swift`](NativaBar.swift), e rode `./build.sh instalar`.

## Aviso

Projeto pessoal, feito por um ouvinte. **Não é oficial** nem tem ligação com a Rádio Nativa Norte Gaúcho.
O áudio e a marca são da rádio; o app só toca o stream público dela.

O ícone foi gerado com o [Higgsfield](https://higgsfield.ai/); o ícone da barra de menu foi desenhado à mão em SVG.

## Licença

[MIT](LICENSE)
