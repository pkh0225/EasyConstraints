import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("make()로 제약 생성")
struct MakeTests {
    nonisolated private static let relations: [NSLayoutConstraint.Relation] = [.equal, .greaterThanOrEqual, .lessThanOrEqual]

    @Test("translatesAutoresizingMaskIntoConstraints를 끈다")
    func disablesAutoresizingMask() {
        let view = UIView()
        _ = view.ec.make()
        #expect(view.translatesAutoresizingMaskIntoConstraints == false)
    }

    @Test("위치 앵커는 속성, constant, relation을 그대로 만든다", arguments: relations)
    func positionAnchors(relation: NSLayoutConstraint.Relation) {
        let fixture = Fixture(child: UILabel())
        let label = UILabel()
        fixture.parent.addSubview(label)
        let parent = fixture.parent
        let make = fixture.child.ec.make()
        make.leading(parent.leadingAnchor, 1, relation)
        make.trailing(parent.trailingAnchor, 2, relation)
        make.left(parent.leftAnchor, 3, relation)
        make.right(parent.rightAnchor, 4, relation)
        make.top(parent.topAnchor, 5, relation)
        make.bottom(parent.bottomAnchor, 6, relation)
        make.centerX(parent.centerXAnchor, 7, relation)
        make.centerY(parent.centerYAnchor, 8, relation)
        make.firstBaseline(label.firstBaselineAnchor, 9, relation)
        make.lastBaseline(label.lastBaselineAnchor, 10, relation)

        let expected: [NSLayoutConstraint.Attribute] = [
            .leading, .trailing, .left, .right, .top, .bottom, .centerX, .centerY, .firstBaseline, .lastBaseline
        ]
        for (index, attribute) in expected.enumerated() {
            let constraint = parent.constraints.first { $0.firstAttribute == attribute }
            #expect(constraint?.firstItem === fixture.child)
            #expect(constraint?.constant == CGFloat(index + 1))
            #expect(constraint?.relation == relation)
            #expect(constraint?.isActive == true)
        }
        #expect(parent.constraints.count == expected.count)
    }

    @Test("고정 크기 제약", arguments: relations)
    func fixedSize(relation: NSLayoutConstraint.Relation) {
        let view = UIView()
        view.ec.make().width(44, relation).height(55, relation)

        let width = view.constraints.first { $0.firstAttribute == .width }
        let height = view.constraints.first { $0.firstAttribute == .height }
        #expect(width?.constant == 44)
        #expect(width?.relation == relation)
        #expect(height?.constant == 55)
        #expect(height?.relation == relation)
    }

    @Test("다른 뷰의 크기에 multiplier를 적용한다", arguments: relations)
    func dimensionAnchors(relation: NSLayoutConstraint.Relation) {
        let fixture = Fixture()
        fixture.child.ec.make()
            .widthAnchor(fixture.parent.widthAnchor, multiplier: 0.5, relation)
            .heightAnchor(fixture.parent.heightAnchor, multiplier: 0.25, relation)

        let width = fixture.parent.constraints.first { $0.firstAttribute == .width }
        let height = fixture.parent.constraints.first { $0.firstAttribute == .height }
        #expect(width?.multiplier == 0.5)
        #expect(width?.relation == relation)
        #expect(height?.multiplier == 0.25)
        #expect(height?.relation == relation)
    }

    @Test("위치와 크기를 조합한 frame")
    func combinedFrame() {
        let fixture = Fixture()
        fixture.child.ec.make()
            .centerX(fixture.parent.centerXAnchor)
            .centerY(fixture.parent.centerYAnchor, -40)
            .widthAnchor(fixture.parent.widthAnchor, multiplier: 0.5)
            .height(20)
        fixture.layout()

        #expect(fixture.child.frame == CGRect(x: 75, y: 100, width: 150, height: 20))
    }

    @Test("edge는 대상 뷰를 꽉 채운다")
    func edge() {
        let fixture = Fixture()
        fixture.child.ec.make().edge(fixture.parent)
        fixture.layout()

        #expect(fixture.child.frame == fixture.parent.bounds)
    }

    @Test("edge의 inset은 4면 모두 안쪽으로 적용된다")
    func edgeInsets() {
        let fixture = Fixture()
        fixture.child.ec.make().edge(fixture.parent, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
        fixture.layout()

        #expect(fixture.child.frame == CGRect(x: 2, y: 1, width: 294, height: 296))
    }
}
