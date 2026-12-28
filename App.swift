import UIKit
import WebKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    var window: UIWindow?
    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }

        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = Screen()
        window?.makeKeyAndVisible()
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}

class Screen: UIViewController, WKUIDelegate, WKNavigationDelegate, WKScriptMessageHandler {
    let web = WKWebView()
    var started = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.04, green: 0.06, blue: 0.09, alpha: 1)
        web.configuration.userContentController.add(self, name: "notify")
        web.isOpaque = false
        web.backgroundColor = .clear
        web.uiDelegate = self
        web.navigationDelegate = self
        web.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(web)

        let btn = UIButton(type: .system)
        btn.setTitle("IP", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        btn.layer.cornerRadius = 8
        btn.titleLabel?.font = .boldSystemFont(ofSize: 13)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.addTarget(self, action: #selector(askIP), for: .touchUpInside)
        view.addSubview(btn)

        let g = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            web.topAnchor.constraint(equalTo: g.topAnchor), web.bottomAnchor.constraint(equalTo: g.bottomAnchor),
            web.leadingAnchor.constraint(equalTo: g.leadingAnchor), web.trailingAnchor.constraint(equalTo: g.trailingAnchor),
            btn.topAnchor.constraint(equalTo: g.topAnchor, constant: 8), btn.trailingAnchor.constraint(equalTo: g.trailingAnchor, constant: -12),
            btn.widthAnchor.constraint(equalToConstant: 40), btn.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        if message.name == "notify", let dict = message.body as? [String: String] {
            let content = UNMutableNotificationContent()
            content.title = dict["title"] ?? "LoL Kumanda"
            content.body = dict["body"] ?? ""
            content.sound = .default
            let req = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
            UNUserNotificationCenter.current().add(req)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if started { return }
        started = true
        if let ip = UserDefaults.standard.string(forKey: "ip"), !ip.isEmpty { load(ip) } else { askIP() }
    }

    func load(_ raw: String) {
        let target = raw.contains(":") ? raw : "\(raw):9876"
        guard let url = URL(string: "http://\(target)") else { return askIP() }
        web.load(URLRequest(url: url, timeoutInterval: 8))
    }

    @objc func askIP() {
        ask("PC'nin IP adresi (ör. 192.168.1.3)", UserDefaults.standard.string(forKey: "ip")) { text in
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

    func webView(_ w: WKWebView, didFailProvisionalNavigation n: WKNavigation!, withError e: Error) { askIP() }
}
