import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("제약 값 읽기 / 쓰기")
struct ConstraintValueTests {
    @Test("make()로 만든 제약의 constant를 읽는다", arguments: Attribute.allCases)
    func read(attribute: Attribute) {
        let fixture = Fixture()
        attribute.make(fixture, 12)

        #expect(attribute.value(fixture.child.ec) == 12)
    }

    @Test("쓰기: 끝쪽 속성은 안쪽 여백이 되도록 부호를 바꾼다", arguments: Attribute.allCases)
    func write(attribute: Attribute) throws {
        let fixture = Fixture()
        attribute.make(fixture, 0)
        attribute.assign(24, to: fixture.child.ec)

        let constraint = try #require(fixture.child.ec.getLayoutConstraint(attribute.layoutAttribute))
        #expect(constraint.constant == (attribute.isEndEdge ? -24 : 24))
    }

    @Test("쓰기: 부모가 firstItem인 제약은 반대 부호를 쓴다", arguments: Attribute.allCases.filter { !$0.isSize })
    func writeReversed(attribute: Attribute) {
        let fixture = Fixture()
        let constraint = fixture.addReversed(attribute.layoutAttribute, 0)
        attribute.assign(24, to: fixture.child.ec)

        #expect(constraint.constant == (attribute.isEndEdge ? 24 : -24))
    }

    @Test("함수형 setter는 대입과 같고 자기 자신을 돌려준다", arguments: Attribute.allCases)
    func functionSetter(attribute: Attribute) throws {
        let fixture = Fixture()
        attribute.make(fixture, 0)
        let returned = attribute.callSetter(24, on: fixture.child.ec)

        let constraint = try #require(fixture.child.ec.getLayoutConstraint(attribute.layoutAttribute))
        #expect(returned === fixture.child.ec)
        #expect(constraint.constant == (attribute.isEndEdge ? -24 : 24))
    }

    @Test("체이닝으로 바꾼 값이 frame에 반영된다")
    func chainingUpdatesFrame() {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor)
            .top(fixture.parent.topAnchor)
            .width(10)
            .height(10)
        fixture.child.ec.leading(20).top(30).width(40).height(50)
        fixture.layout()

        #expect(fixture.child.frame == CGRect(x: 20, y: 30, width: 40, height: 50))
    }

    @Test("형제 뷰 사이의 간격은 양쪽에서 읽고 쓸 수 있다")
    func siblingSpacing() {
        let fixture = Fixture()
        let below = UIView()
        fixture.parent.addSubview(below)
        below.ec.make().top(fixture.child.bottomAnchor, 8)

        #expect(below.ec.top == 8)
        #expect(fixture.child.ec.bottom == 8)

        fixture.child.ec.bottom = 30
        #expect(below.ec.top == 30)
    }

    @Test("같은 뷰의 ec는 항상 같은 인스턴스다")
    func sameInstance() {
        let view = UIView()
        #expect(view.ec === view.ec)
    }

    @Test("ec를 사용해도 뷰가 메모리에서 해제된다")
    func viewIsReleased() {
        weak var released: UIView?
        autoreleasepool {
            let fixture = Fixture()
            fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 10).width(20)
            fixture.child.ec.gone = true
            fixture.child.ec.heightRatio = 1
            released = fixture.child
        }
        #expect(released == nil)
    }
}
