import UIKit
import WebKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = Screen()
        window?.makeKeyAndVisible()
        return true
    }
}

class Screen: UIViewController, WKUIDelegate, WKNavigationDelegate {
    let web = WKWebView()
    var started = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.04, green: 0.10, blue: 0.16, alpha: 1)
        web.isOpaque = false
        web.backgroundColor = .clear
        web.uiDelegate = self
        web.navigationDelegate = self
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)
        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: g.topAnchor), web.bottomAnchor.constraint(equalTo: g.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: g.leadingAnchor), web.trailingAnchor.constraint(equalTo: g.trailingAnchor)])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if started { return }
        started = true
        if let ip = UserDefaults.standard.string(forKey: "ip") { load(ip) } else { askIP() }
    }

    func load(_ ip: String) {
        guard let url = URL(string: "http://\(ip):8765") else { return askIP() }
        web.load(URLRequest(url: url, timeoutInterval: 8))
    }

    func askIP() {
        ask("PC'nin IP adresi (ör. 192.168.1.20)", UserDefaults.standard.string(forKey: "ip")) { text in
            let ip = (text ?? "").trimmingCharacters(in: .whitespaces)
            UserDefaults.standard.set(ip, forKey: "ip")
            self.load(ip)
        }
    }

    func ask(_ message: String, _ value: String?, done: @escaping (String?) -> Void) {
        let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        a.addTextField { $0.text = value; $0.keyboardType = .numbersAndPunctuation }
        a.addAction(UIAlertAction(title: "Tamam", style: .default) { _ in done(a.textFields?.first?.text) })
        present(a, animated: true)
    }

    // PC'ye ulaşılamazsa adresi tekrar sor
    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { askIP() }

    // Sayfadaki alert() ve prompt() pencereleri
    func webView(_ w: WKWebView, runJavaScriptAlertPanelWithMessage m: String, initiatedByFrame f: WKFrameInfo, completionHandler done: @escaping () -> Void) {
        let a = UIAlertController(title: nil, message: m, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "Tamam", style: .default) { _ in done() })
        present(a, animated: true)
    }

    func webView(_ w: WKWebView, runJavaScriptTextInputPanelWithPrompt p: String, defaultText d: String?, initiatedByFrame f: WKFrameInfo, completionHandler done: @escaping (String?) -> Void) {
        ask(p, d, done: done)
    }
}
