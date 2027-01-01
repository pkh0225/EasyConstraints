import UIKit
import EasyConstraints

/// addSubViewAutoLayout의 단일 / 여러 뷰 / 삽입 배치
final class SubviewDemoController: DemoViewController {
    private enum Mode: Int {
        case horizontal, vertical, single, insert
    }

    private var mode = Mode.horizontal
    private var isEqually = true
    private var isFront = true
    private var count = 3
    private var spacing: CGFloat = 8
    private var inset: CGFloat = 16
    private var views: [UIView] = []

    override var statusText: String {
        views.compactMap { view in
            guard let label = view as? UILabel else { return nil }
            return "\(label.text ?? ""): \(label.frame.demoText)"
        }.joined(separator: "\n")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        rebuild()

        addSegment(["가로", "세로", "단일", "insert"]) { [weak self] index in
            guard let self, let mode = Mode(rawValue: index) else { return }

            self.mode = mode
            self.rebuild()
        }
        addSlider("edgeInsets", range: 0...40, value: inset) { [weak self] value in
            self?.inset = value.rounded()
            self?.rebuild()
        }
        addSlider("itemSpacing (가로/세로)", range: 0...30, value: spacing) { [weak self] value in
            self?.spacing = value.rounded()
            self?.rebuild()
        }
        addSlider("뷰 개수 (가로/세로)", range: 1...5, value: CGFloat(count)) { [weak self] value in
            self?.count = Int(value.rounded())
            self?.rebuild()
        }
        addSwitch("equally (가로/세로)", isOn: isEqually) { [weak self] isOn in
            self?.isEqually = isOn
            self?.rebuild()
        }
        addSwitch("isFront (insert)", isOn: isFront) { [weak self] isOn in
            self?.isFront = isOn
            self?.rebuild()
        }
        addNote("equally를 끄면 첫 번째 뷰가 남는 공간을 채우고 나머지는 글자 크기를 따릅니다.")
        addNote("insert: isFront를 켜면 inserted가 기준 뷰(base) 아래에, 끄면 위에 들어갑니다.")
    }

    private func rebuild() {
        clearCanvas()
        let insets = UIEdgeInsets(top: inset, left: inset, bottom: inset, right: inset)
        switch mode {
        case .horizontal, .vertical:
            let colors: [UIColor] = [.systemBlue, .systemGreen, .systemOrange, .systemPurple, .systemRed]
            let axis: NSLayoutConstraint.Axis = mode == .horizontal ? .horizontal : .vertical
            views = colors.prefix(count).enumerated().map { index, color in
                let box = makeBox("뷰\(index + 1)", color: color)
                box.setContentHuggingPriority(index == 0 ? .defaultLow : .defaultHigh, for: axis)
                return box
            }
            canvas.addSubViewAutoLayout(
                subviews: views,
                addType: mode == .horizontal ? .horizontal : .vertical,
                equally: isEqually,
                edgeInsets: insets,
                itemSpacing: spacing
            )
        case .single:
            let box = makeBox("단일", color: .systemBlue)
            views = [box]
            canvas.addSubViewAutoLayout(box, edgeInsets: insets)
        case .insert:
            let base = makeBox("base", color: .systemBlue)
            base.added(to: canvas).ec.make()
                .centerX(canvas.centerXAnchor)
                .centerY(canvas.centerYAnchor)
                .width(120)
                .height(80)
            let inserted = makeBox("inserted", color: UIColor.systemOrange.withAlphaComponent(0.8))
            canvas.addSubViewAutoLayout(insertView: inserted, subview: base, edgeInsets: insets, isFront: isFront)
            views = canvas.subviews
        }
    }
}
