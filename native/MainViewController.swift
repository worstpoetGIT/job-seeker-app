import UIKit
import SwiftUI
import Capacitor

// The web UI runs inside Capacitor's view controller. Native behaviour: no status bar, no bounce, no pinch zoom, black everywhere, portrait only.
class MainViewController: CAPBridgeViewController {
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }
    override var shouldAutorotate: Bool { false }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        webView?.isOpaque = false
        webView?.backgroundColor = .black
        webView?.scrollView.backgroundColor = .black
        webView?.scrollView.bounces = false
        webView?.scrollView.contentInsetAdjustmentBehavior = .never
        webView?.scrollView.pinchGestureRecognizer?.isEnabled = false
        webView?.allowsLinkPreview = false
    }
}

// SwiftUI shell: the app starts here and hosts the Capacitor view controller full screen.
struct CapacitorHost: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> MainViewController { MainViewController() }
    func updateUIViewController(_ uiViewController: MainViewController, context: Context) {}
}

struct HideOverlays: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) { content.persistentSystemOverlays(.hidden) } else { content }
    }
}

@main
struct JobSeekerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            CapacitorHost()
                .ignoresSafeArea()
                .background(Color.black.ignoresSafeArea())
                .statusBarHidden(true)
                .preferredColorScheme(.dark)
                .modifier(HideOverlays())
        }
    }
}
