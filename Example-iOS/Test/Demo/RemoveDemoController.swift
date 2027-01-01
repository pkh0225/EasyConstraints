import UIKit
import EasyConstraints

/// 제약 제거 함수 비교
final class RemoveDemoController: DemoViewController {
    private var box = UILabel()

    override var statusText: String {
        let linked = canvas.constraints.filter { $0.firstItem === box || $0.secondItem === box }
        // 글자 크기 때문에 시스템이 만드는 제약은 제외한다.
        let own = box.constraints.filter { type(of: $0) === NSLayoutConstraint.self }
        return """
        부모에 있는 제약 \(linked.count)개
        자신에게 있는 제약 \(own.count)개
        \(box.frame.demoText)
        """
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        rebuild()

        addButtons([
            ("leading 제거", { [weak self] in self?.box.removeConstraint(attribute: .leading) }),
            ("top 제거", { [weak self] in self?.box.removeConstraint(attribute: .top) })
        ])
        addButtons([
            ("부모 제약 제거", { [weak self] in self?.box.removeSuperViewAllConstraints() }),
            ("모든 제약 제거", { [weak self] in self?.box.removeAllConstraints() })
        ])
        addButtons([("처음 상태로", { [weak self] in self?.rebuild() })])
        addNote("""
        위치 제약을 제거하면 상자가 왼쪽 위로 이동합니다. \
        모든 제약을 제거하면 글자 크기 제약까지 없어져 상자가 사라집니다.
        """)
    }

    private func rebuild() {
        clearCanvas()
        box = makeBox("box", color: .systemPurple)
        box.added(to: canvas).ec.make()
            .leading(canvas.leadingAnchor, 60)
            .top(canvas.topAnchor, 60)
            .width(120)
            .height(80)
    }
}
