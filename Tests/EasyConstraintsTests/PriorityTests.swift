import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("priority()")
struct PriorityTests {
    @Test("속성별 우선순위를 바꾼다", arguments: Attribute.allCases)
    func changePriority(attribute: Attribute) throws {
        let fixture = Fixture()
        attribute.make(fixture, 10)
        attribute.setPriority(.defaultLow, on: fixture.child.ec)

        let constraint = try #require(fixture.child.ec.getLayoutConstraint(attribute.layoutAttribute))
        #expect(constraint.priority == .defaultLow)
        #expect(constraint.constant == 10)
    }

    @Test("체이닝으로 속성마다 다른 우선순위를 준다")
    func chaining() {
        let fixture = Fixture()
        fixture.child.ec.make().width(10).height(20)
        fixture.child.ec.priority().width(.defaultHigh).height(.defaultLow)

        #expect(fixture.child.ec.getLayoutConstraint(.width)?.priority == .defaultHigh)
        #expect(fixture.child.ec.getLayoutConstraint(.height)?.priority == .defaultLow)
    }

    @Test("충돌하는 제약 중 우선순위가 높은 쪽이 적용된다")
    func affectsLayout() {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor)
            .top(fixture.parent.topAnchor)
            .height(10)
            .width(100)
            .trailing(fixture.parent.trailingAnchor)
        fixture.child.ec.priority().trailing(UILayoutPriority(500)).width(.defaultHigh)
        fixture.layout()
        #expect(fixture.child.frame.width == 100)

        fixture.child.ec.priority().width(.defaultLow)
        fixture.layout()
        #expect(fixture.child.frame.width == 300)
    }

    @Test("베이스라인 우선순위")
    func baseline() {
        let fixture = Fixture(child: UILabel())
        let label = UILabel()
        fixture.parent.addSubview(label)
        fixture.child.ec.make()
            .firstBaseline(label.firstBaselineAnchor)
            .lastBaseline(label.lastBaselineAnchor)
        fixture.child.ec.priority().firstBaseline(.defaultLow).lastBaseline(.defaultLow)

        #expect(fixture.parent.constraints.count == 2)
        #expect(fixture.parent.constraints.allSatisfy { $0.priority == .defaultLow })
    }
}
