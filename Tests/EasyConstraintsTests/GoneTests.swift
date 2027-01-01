import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("gone / goneRemove")
struct GoneTests {
    /// 모든 속성에 서로 다른 값이 있는 뷰. trailing / bottom은 Storyboard와 같은 방향이다.
    private func makeFixture() -> Fixture {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor, 10)
            .top(fixture.parent.topAnchor, 20)
            .width(50)
            .height(60)
        // 크기 제약과 충돌하지 않도록 우선순위를 낮춘다.
        fixture.parent.constraints(reversed: .trailing, 30, to: fixture.child)
        fixture.parent.constraints(reversed: .bottom, 40, to: fixture.child)
        return fixture
    }

    private static let initialValues: [(GoneType, Attribute, CGFloat)] = [
        (.leading, .leading, 10), (.top, .top, 20), (.trailing, .trailing, 30),
        (.bottom, .bottom, 40), (.width, .width, 50), (.height, .height, 60)
    ]

    @Test("선택한 속성만 0이 되고, 복원하면 원래 값이 된다", arguments: [
        GoneType.leading, .trailing, .top, .bottom, .width, .height,
        .size, .padding, .all,
        .widthLeading, .widthTrailing, .widthPadding,
        .heightTop, .heightBottom, .heightPadding
    ])
    func goneType(type: GoneType) {
        let fixture = makeFixture()
        let ec = fixture.child.ec

        ec.gone(type)
        #expect(fixture.child.isHidden)
        for (option, attribute, value) in Self.initialValues {
            #expect(attribute.value(ec) == (type.contains(option) ? 0 : value), "\(attribute.rawValue)")
        }

        ec.goneRemove(type)
        #expect(fixture.child.isHidden == false)
        for (_, attribute, value) in Self.initialValues {
            #expect(attribute.value(ec) == value, "\(attribute.rawValue)")
        }
    }

    @Test("조합 타입의 구성")
    func presets() {
        #expect(GoneType.size == [.width, .height])
        #expect(GoneType.padding == [.leading, .trailing, .top, .bottom])
        #expect(GoneType.all == [.leading, .trailing, .top, .bottom, .width, .height])
        #expect(GoneType.widthPadding == [.width, .leading, .trailing])
        #expect(GoneType.heightPadding == [.height, .top, .bottom])
    }

    @Test("gone 프로퍼티는 전체를 접고 펼친다")
    func goneProperty() {
        let fixture = makeFixture()
        fixture.child.ec.gone = true
        #expect(fixture.child.ec.width == 0)
        #expect(fixture.child.ec.leading == 0)

        fixture.child.ec.gone = false
        #expect(fixture.child.ec.width == 50)
        #expect(fixture.child.ec.leading == 10)
    }

    @Test("goneWidth / goneHeight는 한쪽 크기만 바꾼다")
    func goneSizeProperties() {
        let fixture = makeFixture()
        let ec = fixture.child.ec

        ec.goneWidth = true
        #expect(ec.width == 0)
        #expect(ec.height == 60)
        ec.goneWidth = false
        #expect(ec.width == 50)

        ec.goneHeight = true
        #expect(ec.height == 0)
        #expect(ec.width == 50)
        ec.goneHeight = false
        #expect(ec.height == 60)
    }

    @Test("gone을 연속으로 호출해도 원래 값을 잃지 않는다")
    func goneTwice() {
        let fixture = makeFixture()
        fixture.child.ec.gone = true
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false

        for (_, attribute, value) in Self.initialValues {
            #expect(attribute.value(fixture.child.ec) == value, "\(attribute.rawValue)")
        }
    }

    @Test("gone 직전에 바꾼 값으로 복원한다")
    func restoresLatestValue() {
        let fixture = makeFixture()
        fixture.child.ec.width = 80
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false

        #expect(fixture.child.ec.width == 80)
    }

    @Test("빈 타입은 아무것도 바꾸지 않는다")
    func emptyType() {
        let fixture = makeFixture()
        fixture.child.ec.gone([])

        #expect(fixture.child.isHidden == false)
        #expect(fixture.child.ec.width == 50)
    }

    @Test("크기 제약이 없는 뷰는 임시 제약으로 접고, 복원할 때 제거한다")
    func intrinsicSize() {
        let label = UILabel()
        label.text = "EasyConstraints"
        let fixture = Fixture(child: label)
        label.ec.make().leading(fixture.parent.leadingAnchor).top(fixture.parent.topAnchor)
        fixture.layout()
        let original = label.frame.size
        #expect(original.width > 0)

        label.ec.gone = true
        fixture.layout()
        #expect(label.frame.size == .zero)

        label.ec.gone = false
        fixture.layout()
        #expect(label.frame.size == original)
        #expect(label.ec.goneInfo.widthEmptyConstraint == nil)
        #expect(label.ec.goneInfo.heightEmptyConstraint == nil)
    }

    @Test("접으면 아래에 연결된 뷰가 올라온다")
    func siblingMovesUp() {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor)
            .top(fixture.parent.topAnchor, 20)
            .width(50)
            .height(60)
        let below = UIView()
        fixture.parent.addSubview(below)
        below.ec.make()
            .leading(fixture.parent.leadingAnchor)
            .top(fixture.child.bottomAnchor)
            .width(50)
            .height(10)
        fixture.layout()
        #expect(below.frame.minY == 80)

        fixture.child.ec.gone = true
        fixture.layout()
        #expect(below.frame.minY == 0)

        fixture.child.ec.gone = false
        fixture.layout()
        #expect(below.frame.minY == 80)
    }

    @Test("make()의 trailing / bottom도 원래 위치로 복원한다")
    func madeEndEdges() {
        let fixture = Fixture()
        fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor, 10)
            .trailing(fixture.parent.trailingAnchor, -10)
            .top(fixture.parent.topAnchor, 10)
            .bottom(fixture.parent.bottomAnchor, -10)
        fixture.child.ec.gone(.padding)
        fixture.child.ec.goneRemove(.padding)
        fixture.layout()

        #expect(fixture.child.frame == CGRect(x: 10, y: 10, width: 280, height: 280))
    }

    @Test("값을 0으로 바꾼 뒤 접으면 0으로 복원한다", arguments: [
        Attribute.leading, .trailing, .top, .bottom, .width, .height
    ])
    func restoresZero(attribute: Attribute) {
        let fixture = makeFixture()
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false
        attribute.assign(0, to: fixture.child.ec)
        fixture.child.ec.gone = true
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false

        #expect(attribute.value(fixture.child.ec) == 0)
    }

    @Test("펼치기를 연속으로 호출해도 복원한 값을 유지한다")
    func removeTwice() {
        let fixture = makeFixture()
        fixture.child.ec.width = 80
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false
        fixture.child.ec.gone = false

        #expect(fixture.child.ec.width == 80)
    }

    @Test("크기 제약이 없는 뷰를 여러 번 접은 뒤 추가한 크기 제약을 사용한다")
    func addSizeAfterGone() {
        let fixture = Fixture()
        fixture.child.ec.gone = true
        fixture.child.ec.gone = true
        fixture.child.ec.gone = false
        #expect(fixture.child.constraints.isEmpty)

        fixture.child.ec.make().width(50)
        #expect(fixture.child.ec.widthDefault == 50)
        fixture.child.ec.gone = true
        #expect(fixture.child.ec.width == 0)
        fixture.child.ec.gone = false
        #expect(fixture.child.ec.width == 50)
    }
}

private extension UIView {
    func constraints(reversed attribute: NSLayoutConstraint.Attribute, _ constant: CGFloat, to child: UIView) {
        let constraint = NSLayoutConstraint(
            item: self,
            attribute: attribute,
            relatedBy: .equal,
            toItem: child,
            attribute: attribute,
            multiplier: 1,
            constant: constant
        )
        constraint.priority = .defaultLow
        constraint.isActive = true
    }
}
