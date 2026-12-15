import UIKit
import Capacitor

// Full-screen, minimal mode: no status bar (time, signal, battery), an auto-hiding home indicator, and portrait only (no auto-rotate).
class MainViewController: CAPBridgeViewController {
    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .bottom }
    override var shouldAutorotate: Bool { false }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var preferredStatusBarUpdateAnimation: UIStatusBarAnimation { .fade }
}
