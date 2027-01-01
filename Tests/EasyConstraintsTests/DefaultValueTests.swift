import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("기본값과 resetValue")
struct DefaultValueTests {
    @Test("값을 바꿔도 처음 값을 기억한다", arguments: Attribute.allCases)
    func keepsFirstValue(attribute: Attribute) {
        let fixture = Fixture()
        attribute.make(fixture, 12)
        attribute.assign(40, to: fixture.child.ec)
        attribute.assign(70, to: fixture.child.ec)

        #expect(attribute.defaultValue(fixture.child.ec) == 12)
    }

    @Test("resetValue는 처음 값으로 되돌린다", arguments: Attribute.allCases.filter { !$0.isEndEdge })
    func reset(attribute: Attribute) {
        let fixture = Fixture()
        attribute.make(fixture, 12)
        attribute.assign(40, to: fixture.child.ec)
        fixture.child.ec.resetValue(attribute.layoutAttribute)

        #expect(attribute.value(fixture.child.ec) == 12)
    }

    @Test("Storyboard 방향의 끝쪽 제약도 되돌린다", arguments: Attribute.allCases.filter(\.isEndEdge))
    func resetReversedEndEdge(attribute: Attribute) {
        let fixture = Fixture()
        let constraint = fixture.addReversed(attribute.layoutAttribute, 12)
        attribute.assign(40, to: fixture.child.ec)
        fixture.child.ec.resetValue(attribute.layoutAttribute)

        #expect(constraint.constant == 12)
    }

    @Test("의도된 동작: make()의 끝쪽 제약은 reset하면 setter 규칙에 따라 부호가 바뀐다", arguments: Attribute.allCases.filter(\.isEndEdge))
    func resetMadeEndEdge(attribute: Attribute) {
        let fixture = Fixture()
        attribute.make(fixture, -12)
        fixture.child.ec.resetValue(attribute.layoutAttribute)

        // 기본값 -12는 constant 그대로이고, setter는 끝쪽 값의 부호를 바꿔 적용한다.
        #expect(attribute.defaultValue(fixture.child.ec) == -12)
        #expect(attribute.value(fixture.child.ec) == 12)
    }

    @Test("제약이 교체되면 새 제약의 값이 기본값이 된다")
    func replacedConstraint() {
        let fixture = Fixture()
        fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 10)
        #expect(fixture.child.ec.leadingDefault == 10)
        fixture.child.removeConstraint(attribute: .leading)
        fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 30)
        fixture.child.ec.leading = 50

        #expect(fixture.child.ec.leadingDefault == 30)
    }

    @Test("여러 속성을 한 번에 되돌리고 나머지는 유지한다")
    func resetOnlyGivenAttributes() {
        let fixture = Fixture()
        fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 1).width(2).height(3)
        fixture.child.ec.leading(10).width(20).height(30)
        fixture.child.ec.resetValue(.leading, .width)

        #expect(fixture.child.ec.leading == 1)
        #expect(fixture.child.ec.width == 2)
        #expect(fixture.child.ec.height == 30)
    }
}
