import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("제약 존재 여부와 검색")
struct ConstraintLookupTests {
    @Test("제약이 있는 속성만 true다", arguments: Attribute.allCases)
    func existence(attribute: Attribute) {
        let fixture = Fixture()
        attribute.make(fixture, 10)

        for other in Attribute.allCases {
            #expect(other.exists(fixture.child.ec) == (other == attribute), "\(other.rawValue)")
        }
    }

    @Test("확인한 뒤 제약을 추가하거나 제거하면 결과도 바뀐다", arguments: Attribute.allCases)
    func existenceFollowsChanges(attribute: Attribute) {
        let fixture = Fixture()
        #expect(attribute.exists(fixture.child.ec) == false)

        attribute.make(fixture, 10)
        #expect(attribute.exists(fixture.child.ec))

        fixture.child.removeAllConstraints()
        #expect(attribute.exists(fixture.child.ec) == false)
    }

    @Test("gone이 만든 임시 크기 제약은 뷰의 제약으로 보지 않는다")
    func temporarySizeConstraint() {
        let view = UIView()
        view.ec.gone(.size)

        #expect(view.ec.isWidth == false)
        #expect(view.ec.isHeight == false)
    }

    @Test("errorCheck가 false면 없는 제약은 nil이다")
    func missingConstraint() {
        let fixture = Fixture()
        #expect(fixture.child.ec.getLayoutConstraint(.leading, errorCheck: false) == nil)
    }

    @Test("같은 속성이 여러 개면 우선순위가 가장 높은 제약을 고른다")
    func highestPriority() {
        let fixture = Fixture()
        let low = fixture.child.widthAnchor.constraint(equalToConstant: 10)
        low.priority = .defaultLow
        let high = fixture.child.widthAnchor.constraint(equalToConstant: 20)
        high.priority = .defaultHigh
        NSLayoutConstraint.activate([low, high])

        #expect(fixture.child.ec.getLayoutConstraint(.width) === high)
    }

    @Test("부모가 아닌 상위 뷰에 있는 제약도 찾는다")
    func ancestorConstraint() {
        let root = UIView()
        let container = UIView()
        let other = UIView()
        let child = UIView()
        root.addSubview(container)
        root.addSubview(other)
        container.addSubview(child)
        child.ec.make().leading(other.leadingAnchor, 15)

        #expect(container.constraints.isEmpty)
        #expect(child.ec.isLeading)
        #expect(child.ec.leading == 15)
    }

    @Test("getConstraint(toTaget:)은 지정한 뷰와 연결된 제약을 고른다")
    func constraintToTarget() {
        let fixture = Fixture()
        let other = UIView()
        fixture.parent.addSubview(other)
        fixture.child.ec.make()
            .top(fixture.parent.topAnchor, 5)
            .top(other.bottomAnchor, 9)

        #expect(fixture.child.ec.getConstraint(.top, toTaget: fixture.parent)?.constant == 5)
        #expect(fixture.child.ec.getConstraint(.top, toTaget: other)?.constant == 9)
        #expect(fixture.child.ec.getConstraint(.top, toTaget: UIView()) == nil)
    }
}
