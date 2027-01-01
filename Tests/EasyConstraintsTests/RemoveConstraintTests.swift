import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("제약 제거")
struct RemoveConstraintTests {
    private func makeFixture() -> Fixture {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor, 10)
            .top(fixture.parent.topAnchor, 20)
            .width(50)
        return fixture
    }

    @Test("지정한 속성만 제거한다")
    func removeAttribute() {
        let fixture = makeFixture()
        fixture.child.removeConstraint(attribute: .leading)

        #expect(fixture.parent.constraints.map(\.firstAttribute) == [.top])
        #expect(fixture.child.constraints.count == 1)
    }

    @Test("부모가 firstItem인 제약도 제거한다")
    func removeReversedAttribute() {
        let fixture = Fixture()
        fixture.addReversed(.trailing, 10)
        fixture.child.removeConstraint(attribute: .trailing)

        #expect(fixture.parent.constraints.isEmpty)
    }

    @Test("부모의 제약만 제거하고 형제와 자신의 크기 제약은 남긴다")
    func removeSuperviewConstraints() {
        let fixture = makeFixture()
        let sibling = UIView().added(to: fixture.parent)
        sibling.ec.make().leading(fixture.parent.leadingAnchor)
        fixture.child.removeSuperViewAllConstraints()

        #expect(fixture.parent.constraints.count == 1)
        #expect(fixture.parent.constraints.first?.firstItem === sibling)
        #expect(fixture.child.constraints.count == 1)
    }

    @Test("부모와 자신의 제약을 모두 제거한다")
    func removeAll() {
        let fixture = makeFixture()
        fixture.child.removeAllConstraints()

        #expect(fixture.parent.constraints.isEmpty)
        #expect(fixture.child.constraints.isEmpty)
    }

    @Test("부모가 없어도 안전하게 자신을 돌려준다")
    func withoutSuperview() {
        let view = UIView()
        #expect(view.removeConstraint(attribute: .leading) === view)
        #expect(view.removeSuperViewAllConstraints() === view)
        #expect(view.removeAllConstraints() === view)
    }

    @Test("껐다가 다시 켠 제약도 계속 사용한다")
    func reactivated() throws {
        let fixture = makeFixture()
        let leading = try #require(fixture.child.ec.getLayoutConstraint(.leading))
        leading.isActive = false
        fixture.child.ec.leading = 25
        leading.isActive = true

        #expect(fixture.child.ec.leading == 25)
        #expect(fixture.child.ec.leadingDefault == 10)
    }

    @Test("제거 후 다시 만든 제약을 읽고 쓴다")
    func staleCache() {
        let fixture = makeFixture()
        #expect(fixture.child.ec.leading == 10)
        fixture.child.removeConstraint(attribute: .leading)
        fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 30)

        #expect(fixture.child.ec.leading == 30)
        fixture.child.ec.leading = 45
        #expect(fixture.parent.constraints.first { $0.firstAttribute == .leading }?.constant == 45)
    }
}
