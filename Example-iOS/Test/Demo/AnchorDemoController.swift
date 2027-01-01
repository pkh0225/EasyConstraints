import UIKit
import EasyConstraints

/// make()의 앵커, 크기, relation
final class AnchorDemoController: DemoViewController {
    private var boxes: [UIView] = []
    private var relationLabel: UILabel?
    private var textLength = 1

    override var statusText: String {
        boxes.enumerated().map { "\($0 + 1): \($1.frame.demoText)" }.joined(separator: "\n")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let examples: [() -> Void] = [
            { [weak self] in self?.showEdge() },
            { [weak self] in self?.showCenter() },
            { [weak self] in self?.showSibling() },
            { [weak self] in self?.showBaseline() },
            { [weak self] in self?.showRelation() }
        ]
        addSegment(["edge", "center", "이웃", "baseline", "relation"]) { [weak self] index in
            self?.reset()
            examples[index]()
        }
        addSlider("relation 글자 수", range: 1...60, value: 1) { [weak self] value in
            guard let self else { return }

            self.textLength = Int(value)
            self.updateRelationText()
        }
        addNote("""
        edge: 영역을 16씩 띄워 채웁니다.
        center: 가운데에서 위로 20, 너비는 영역의 50%입니다.
        이웃: 1번의 오른쪽(left/right)과 아래(top/bottom)에 붙입니다.
        baseline: 크기가 다른 글자의 첫 줄과 마지막 줄을 맞춥니다.
        relation: 너비 44 이상, 오른쪽 여백 20 이상을 지키며 늘어납니다.
        """)
        showEdge()
    }

    private func reset() {
        clearCanvas()
        boxes = []
        relationLabel = nil
    }

    private func addBox(_ title: String, _ color: UIColor) -> UILabel {
        let box = makeBox(title, color: color).added(to: canvas)
        boxes.append(box)
        return box
    }

    private func showEdge() {
        addBox("edge(canvas)", .systemBlue).ec.make()
            .edge(canvas, UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
    }

    private func showCenter() {
        addBox("50%", .systemBlue).ec.make()
            .centerX(canvas.centerXAnchor)
            .centerY(canvas.centerYAnchor, -20)
            .widthAnchor(canvas.widthAnchor, multiplier: 0.5)
            .heightAnchor(canvas.heightAnchor, multiplier: 0.3)
    }

    private func showSibling() {
        let first = addBox("1", .systemBlue)
        first.ec.make()
            .left(canvas.leftAnchor, 20)
            .top(canvas.topAnchor, 20)
            .width(80)
            .height(80)
        addBox("2 오른쪽", .systemGreen).ec.make()
            .left(first.rightAnchor, 10)
            .right(canvas.rightAnchor, -20)
            .top(first.topAnchor)
            .bottom(first.bottomAnchor)
        addBox("3 아래", .systemOrange).ec.make()
            .top(first.bottomAnchor, 10)
            .left(first.leftAnchor)
            .widthAnchor(first.widthAnchor)
            .height(50)
    }

    private func showBaseline() {
        let large = addBox("가Ag\n가Ag", .systemBlue)
        large.font = .systemFont(ofSize: 40)
        large.ec.make()
            .leading(canvas.leadingAnchor, 20)
            .centerY(canvas.centerYAnchor)
        addBox("first", .systemGreen).ec.make()
            .leading(large.trailingAnchor, 10)
            .firstBaseline(large.firstBaselineAnchor)
        addBox("last", .systemOrange).ec.make()
            .leading(large.trailingAnchor, 10)
            .lastBaseline(large.lastBaselineAnchor)
    }

    private func showRelation() {
        let label = addBox("", .systemBlue)
        label.ec.make()
            .leading(canvas.leadingAnchor, 20)
            .trailing(canvas.trailingAnchor, -20, .lessThanOrEqual)
            .top(canvas.topAnchor, 20)
            .width(44, .greaterThanOrEqual)
            .height(44, .greaterThanOrEqual)
        relationLabel = label
        updateRelationText()
    }

    private func updateRelationText() {
        relationLabel?.text = String(repeating: "가", count: textLength)
    }
}
