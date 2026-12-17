import Lottie
import UIKit

@objc class ManejadorDeAnimaciones: NSObject {
    private var animationView: LottieAnimationView?

    @objc public func setLoadAnimation(ViewAnimationLoading: UIView, animationName: String) {

        animationView = LottieAnimationView(name: animationName) // Inicializa animationView

        if let animationView = animationView { // Se valida que animationView no sea nula.

            animationView.contentMode = .scaleAspectFit
            animationView.loopMode = .loop
            animationView.frame = ViewAnimationLoading.bounds;
            animationView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            ViewAnimationLoading.addSubview(animationView)
            animationView.play()
        }
    }
}
