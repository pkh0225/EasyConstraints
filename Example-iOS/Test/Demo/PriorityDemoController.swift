import UIKit
import EasyConstraints

/// 충돌하는 두 제약의 우선순위 비교
final class PriorityDemoController: DemoViewController {
    private let box = UILabel()
    private var widthSlider: DemoSlider?
    private var trailingSlider: DemoSlider?

    override var statusText: String {
        let width = box.ec.getLayoutConstraint(.width)?.priority.rawValue ?? 0
        let trailing = box.ec.getLayoutConstraint(.trailing)?.priority.rawValue ?? 0
        let winner: String
        if width == trailing {
            winner = "같음 (결과가 정해지지 않음)"
        }
        else {
            winner = width > trailing ? "width 120" : "trailing 20"
        }
        return String(format: "width 우선순위 %.0f\ntrailing 우선순위 %.0f\n", width, trailing)
            + "적용되는 제약: \(winner)\n\(box.frame.demoText)"
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        box.text = "width 120\nvs\ntrailing 20"
        box.numberOfLines = 0
        box.textAlignment = .center
        box.textColor = .white
        box.backgroundColor = .systemBlue

        // 둘 다 required인 순간이 생기지 않도록 width의 우선순위를 먼저 낮춘다.
        box.added(to: canvas).ec.make()
            .leading(canvas.leadingAnchor, 20)
            .centerY(canvas.centerYAnchor)
            .height(100)
            .width(120)
        box.ec.priority().width(.defaultHigh)
        box.ec.make().trailing(canvas.trailingAnchor, -20)
        box.ec.priority().trailing(UILayoutPriority(500))

        widthSlider = addSlider("width 우선순위", range: 1...999, value: 750) { [weak self] value in
            self?.box.ec.priority().width(UILayoutPriority(Float(value.rounded())))
        }
        trailingSlider = addSlider("trailing 우선순위", range: 1...999, value: 500) { [weak self] value in
            self?.box.ec.priority().trailing(UILayoutPriority(Float(value.rounded())))
        }
        addButtons([
            ("width 우선", { [weak self] in self?.setPriority(width: 750, trailing: 250) }),
            ("trailing 우선", { [weak self] in self?.setPriority(width: 250, trailing: 750) })
        ])
        addNote("너비 120과 오른쪽 여백 20은 동시에 만족할 수 없어 우선순위가 높은 쪽이 적용됩니다.")
    }

    private func setPriority(width: Float, trailing: Float) {
        box.ec.priority()
            .width(UILayoutPriority(width))
            .trailing(UILayoutPriority(trailing))
        widthSlider?.value = CGFloat(width)
        trailingSlider?.value = CGFloat(trailing)
    }
}
