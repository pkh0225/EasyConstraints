import UIKit
import EasyConstraints

/// Safe Area와 윈도우 컨트롤 guide.
/// canvas 안에 자식 화면을 넣고 `additionalSafeAreaInsets`로 Safe Area를 조절한다.
final class SafeAreaDemoController: DemoViewController {
    private enum Mode: Int {
        case safeArea, anchors, windowControl
    }

    private let screen = UIViewController()
    private var content = UILabel()
    private var mode = Mode.safeArea
    private var safeBottom = true
    private var inset: CGFloat = 0

    override var statusText: String {
        let insets = screen.view.safeAreaInsets
        return String(
            format: "safeAreaInsets\ntop %.0f  left %.0f  bottom %.0f  right %.0f\n",
            insets.top, insets.left, insets.bottom, insets.right
        ) + content.frame.demoText
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addChild(screen)
        canvas.addSubViewAutoLayout(screen.view)
        screen.didMove(toParent: self)
        screen.view.backgroundColor = .systemYellow
        setSafeArea(30)
        rebuild()

        addSegment(["Safe Area", "앵커", "윈도우 컨트롤"]) { [weak self] index in
            guard let self, let mode = Mode(rawValue: index) else { return }

            self.mode = mode
            self.rebuild()
        }
        addSlider("Safe Area 크기", range: 0...60, value: 30) { [weak self] value in
            self?.setSafeArea(value.rounded())
        }
        addSlider("insets", range: 0...40, value: 0) { [weak self] value in
            self?.inset = value.rounded()
            self?.rebuild()
        }
        addSwitch("safeBottom (Safe Area)", isOn: safeBottom) { [weak self] isOn in
            self?.safeBottom = isOn
            self?.rebuild()
        }
        addNote("""
        노란색이 화면 전체, 파란색이 배치한 뷰입니다.
        앵커: safeTopAnchor와 safeLeadingAnchor에 작은 뷰를 붙입니다.
        윈도우 컨트롤: iOS 26 이상에서 addSubWindowControlGuide로 배치합니다. \
        창 모드의 iPad에서 창 버튼을 피하는지 확인할 수 있습니다.
        """)
    }

    private func setSafeArea(_ value: CGFloat) {
        screen.additionalSafeAreaInsets = UIEdgeInsets(top: value, left: value, bottom: value, right: value)
        screen.view.setNeedsLayout()
    }

    private func rebuild() {
        content.removeFromSuperview()
        content = makeBox("content", color: .systemBlue)
        let insets = UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset)
        switch mode {
        case .safeArea:
            screen.view.addSubViewSafeArea(subView: content, insets: insets, safeBottom: safeBottom)
        case .anchors:
            content.added(to: screen.view).ec.make()
                .top(screen.view.safeTopAnchor, inset)
                .leading(screen.view.safeLeadingAnchor, inset)
                .width(100)
                .height(60)
        case .windowControl:
            if #available(iOS 26.0, *) {
                screen.view.addSubWindowControlGuide(content, rectEdge: .all, edgeInsets: insets)
            }
            else {
                content.text = "iOS 26 이상에서 지원합니다"
                screen.view.addSubViewSafeArea(subView: content, insets: insets)
            }
        }
    }
}
