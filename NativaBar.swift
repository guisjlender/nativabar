// Rádio Nativa Norte Gaúcho 94.3 FM na barra de menu.
// Clique no ícone: abre o painel (play/stop, volume, ouvintes, clima).
import AppKit
import AVFoundation
import ServiceManagement
import SwiftUI

// Stream da própria rádio (AzuraCast da YoungTech), o mesmo que o RadiosNet usa.
let streamURL = URL(string: "https://cast2.youngtech.radio.br/listen/nativacarazinho/radio")!
let nowPlayingURL = URL(string: "https://cast2.youngtech.radio.br/api/nowplaying/nativacarazinho")!
let weatherURL = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=-28.28&longitude=-52.79&current=temperature_2m,weather_code,wind_speed_10m&timezone=America%2FSao_Paulo")!

let verde = Color(red: 0.07, green: 0.14, blue: 0.10)
let cartao = Color(red: 0.055, green: 0.114, blue: 0.082)
let amarelo = Color(red: 0.95, green: 0.76, blue: 0.19)
let creme = Color(red: 0.95, green: 0.92, blue: 0.85)
let suave = Color(red: 0.75, green: 0.82, blue: 0.77)

final class Radio: ObservableObject {
    let player = AVPlayer()
    @Published var playing = false
    @Published var startedAt = Date()
    @Published var volume: Double {
        didSet { player.volume = Float(volume); UserDefaults.standard.set(volume, forKey: "volume") }
    }
    @Published var listeners: Int?
    @Published var weather: (temp: Double, code: Int, wind: Double)?
    @Published var openAtLogin = SMAppService.mainApp.status == .enabled
    var onChange: () -> Void = {}

    init() {
        volume = UserDefaults.standard.object(forKey: "volume") as? Double ?? 0.7
        player.volume = Float(volume)
        // Stream ao vivo cai às vezes: se estiver tocando, reconecta.
        for name in [AVPlayerItem.failedToPlayToEndTimeNotification, AVPlayerItem.playbackStalledNotification] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    guard let self, self.playing else { return }
                    self.player.replaceCurrentItem(with: AVPlayerItem(url: streamURL))
                    self.player.play()
                }
            }
        }
    }

    func toggle() {
        if playing {
            player.replaceCurrentItem(with: nil)
        } else {
            // Item novo a cada play: volta ao "ao vivo" em vez de retomar do buffer antigo.
            player.replaceCurrentItem(with: AVPlayerItem(url: streamURL))
            player.play()
            startedAt = Date()
        }
        playing.toggle()
        onChange()
    }

    func setOpenAtLogin(_ on: Bool) {
        do { try on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister() } catch { NSLog("login item: \(error)") }
        openAtLogin = SMAppService.mainApp.status == .enabled
    }

    func refresh() {
        Task {
            // Ouvintes: soma dos pontos de montagem (o total da estação vem zerado nessa API).
            if let (data, _) = try? await URLSession.shared.data(from: nowPlayingURL),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let mounts = (json["station"] as? [String: Any])?["mounts"] as? [[String: Any]] {
                let total = mounts.compactMap { ($0["listeners"] as? [String: Any])?["current"] as? Int }.reduce(0, +)
                await MainActor.run { listeners = total }
            }
            if let (data, _) = try? await URLSession.shared.data(from: weatherURL),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let c = json["current"] as? [String: Any],
               let t = c["temperature_2m"] as? Double, let code = c["weather_code"] as? Int, let w = c["wind_speed_10m"] as? Double {
                await MainActor.run { weather = (t, code, w) }
            }
        }
    }
}

// Códigos WMO da Open-Meteo, agrupados.
func descreveTempo(_ code: Int) -> String {
    switch code {
    case 0: return "céu limpo"
    case 1...3: return "parcialmente nublado"
    case 45, 48: return "neblina"
    case 51...57: return "garoa"
    case 61...67: return "chuva"
    case 71...77: return "neve"
    case 80...82: return "pancadas de chuva"
    case 95...99: return "trovoada"
    default: return "—"
    }
}

struct Cartao: View {
    let titulo: String, valor: String, detalhe: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(titulo.uppercased()).font(.system(size: 10, weight: .medium)).tracking(0.6).foregroundStyle(suave)
            Text(valor).font(.system(size: 20, weight: .semibold)).foregroundStyle(creme).lineLimit(1).minimumScaleFactor(0.7)
            Text(detalhe).font(.system(size: 11)).foregroundStyle(suave).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(cartao, in: RoundedRectangle(cornerRadius: 10))
    }
}

struct Painel: View {
    @ObservedObject var radio: Radio

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable().frame(width: 60, height: 60)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Nativa Norte Gaúcho").font(.system(size: 18, weight: .semibold, design: .serif)).foregroundStyle(creme)
                    Text("94.3 FM · Carazinho / RS").font(.system(size: 12)).foregroundStyle(suave)
                    Text("Orgulho de Nossas Raízes!").font(.system(size: 11)).italic().foregroundStyle(amarelo)
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 14) {
                HStack(spacing: 6) {
                    if radio.playing {
                        Image(systemName: "waveform").foregroundStyle(amarelo)
                            .symbolEffect(.variableColor.iterative, isActive: true)
                        Text("AO VIVO").font(.system(size: 11, weight: .semibold)).tracking(0.8).foregroundStyle(amarelo)
                        Text("· ouvindo há").font(.system(size: 11)).foregroundStyle(suave)
                        Text(radio.startedAt, style: .timer).font(.system(size: 11).monospacedDigit()).foregroundStyle(suave)
                    } else {
                        Text("PARADA").font(.system(size: 11, weight: .semibold)).tracking(0.8).foregroundStyle(suave)
                    }
                }
                .frame(height: 18)

                Button(action: radio.toggle) {
                    Image(systemName: radio.playing ? "stop.fill" : "play.fill")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(verde)
                        .frame(width: 72, height: 72)
                        .background(amarelo, in: Circle())
                        .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.space, modifiers: [])
                .accessibilityLabel(radio.playing ? "Parar a rádio" : "Tocar a rádio")

                HStack(spacing: 10) {
                    Image(systemName: "speaker.fill").foregroundStyle(suave)
                    Slider(value: $radio.volume, in: 0...1).tint(amarelo).accessibilityLabel("Volume")
                    Image(systemName: "speaker.wave.3.fill").foregroundStyle(suave)
                    Text("\(Int(radio.volume * 100))%").font(.system(size: 11).monospacedDigit()).foregroundStyle(suave)
                        .frame(width: 34, alignment: .trailing)
                }
            }
            .padding(.vertical, 20).padding(.horizontal, 16)
            .background(cartao, in: RoundedRectangle(cornerRadius: 12))

            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                GridRow {
                    Cartao(titulo: "Ouvintes agora", valor: radio.listeners.map(String.init) ?? "…", detalhe: "no stream da rádio")
                    Cartao(titulo: "Carazinho agora",
                           valor: radio.weather.map { String(format: "%.1f°", $0.temp).replacingOccurrences(of: ".", with: ",") } ?? "…",
                           detalhe: radio.weather.map { "\(descreveTempo($0.code)) · vento \(Int($0.wind.rounded())) km/h" } ?? "carregando")
                }
                GridRow {
                    // shortcut: qualidade fixa (lida do cabeçalho do stream em dez/2026); ler o icy-br se a rádio mudar.
                    Cartao(titulo: "Qualidade", valor: "AAC 32 kbps", detalhe: "mono · 22 kHz")
                    Cartao(titulo: "Estilo", valor: "Gauchesca", detalhe: "e sertanejo")
                }
            }

            Divider().overlay(Color(red: 0.14, green: 0.25, blue: 0.18))

            HStack {
                Toggle("Abrir junto com o Mac", isOn: Binding(get: { radio.openAtLogin }, set: radio.setOpenAtLogin))
                    .toggleStyle(.checkbox).tint(amarelo).foregroundStyle(creme).font(.system(size: 12))
                Spacer()
                Button("Sair") { NSApp.terminate(nil) }.controlSize(.regular)
            }
        }
        .padding(20)
        .frame(width: 340)
        .background(verde)
        .environment(\.colorScheme, .dark)
    }
}

final class App: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    let popover = NSPopover()
    let radio = Radio()

    func applicationDidFinishLaunching(_ n: Notification) {
        popover.behavior = .transient
        popover.appearance = NSAppearance(named: .darkAqua)
        popover.delegate = self
        item.button?.target = self
        item.button?.action = #selector(clicked)
        radio.onChange = { [weak self] in self?.refreshIcon() }
        refreshIcon()
    }

    @objc func clicked() {
        if popover.isShown { popover.performClose(nil); return }
        radio.refresh()
        // App sem Dock não fica ativo sozinho: sem isso o 1º clique no painel só ativa o app e o botão não responde.
        NSApp.activate()
        // Painel criado a cada abertura e descartado ao fechar: fechado, o SwiftUI não anima nem gasta CPU.
        let host = NSHostingController(rootView: Painel(radio: radio))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize // medido antes de abrir: sem isso ele cresce para cima e sai da tela
        popover.show(relativeTo: item.button!.bounds, of: item.button!, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_ n: Notification) {
        popover.contentViewController = nil
    }

    func refreshIcon() {
        let name = radio.playing ? "cuia-tocando" : "cuia-parada"
        let image = Bundle.main.url(forResource: name, withExtension: "svg").flatMap(NSImage.init(contentsOf:))
            ?? NSImage(systemSymbolName: radio.playing ? "stop.fill" : "play.fill", accessibilityDescription: nil)!
        image.size = NSSize(width: 18, height: 18)
        image.isTemplate = true // o macOS pinta no claro/escuro
        image.accessibilityDescription = radio.playing ? "Nativa tocando" : "Nativa parada"
        item.button?.image = image
        item.button?.toolTip = "Nativa Norte Gaúcho 94.3 — " + (radio.playing ? "tocando" : "parada")
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.accessory) // sem ícone no Dock
app.run()
