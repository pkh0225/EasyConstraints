import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("heightRatio / widthRatio")
struct RatioTests {
    enum Axis: String, CaseIterable, Sendable {
        case heightRatio, widthRatio

        /// 비율로 정해지는 쪽
        var resultAttribute: NSLayoutConstraint.Attribute { self == .heightRatio ? .height : .width }
    }

    /// 기준 변을 100으로 고정한 뷰를 만든다.
    private func makeFixture(_ axis: Axis, ratio: CGFloat?) -> Fixture {
        let fixture = Fixture()
        let make = fixture.child.ec.make()
            .leading(fixture.parent.leadingAnchor)
            .top(fixture.parent.topAnchor)
        switch axis {
        case .heightRatio:
            make.width(100)
            if let ratio { make.heightRatio(ratio) }
        case .widthRatio:
            make.height(100)
            if let ratio { make.widthRatio(ratio) }
        }
        return fixture
    }

    private func ratio(_ axis: Axis, _ view: UIView) -> CGFloat {
        axis == .heightRatio ? view.ec.heightRatio : view.ec.widthRatio
    }

    private func setRatio(_ axis: Axis, _ value: CGFloat, _ view: UIView) {
        switch axis {
        case .heightRatio: view.ec.heightRatio = value
        case .widthRatio: view.ec.widthRatio = value
        }
    }

    private func resultLength(_ axis: Axis, _ fixture: Fixture) -> CGFloat {
        fixture.layout()
        return axis == .heightRatio ? fixture.child.frame.height : fixture.child.frame.width
    }

    @Test("비율대로 크기를 정한다", arguments: Axis.allCases, [0.5, 1, 1.5] as [CGFloat])
    func layout(axis: Axis, value: CGFloat) {
        let fixture = makeFixture(axis, ratio: value)

        #expect(ratio(axis, fixture.child) == value)
        #expect(resultLength(axis, fixture) == 100 * value)
    }

    @Test("비율을 바꾸면 기존 제약을 교체한다", arguments: Axis.allCases)
    func replace(axis: Axis) {
        let fixture = makeFixture(axis, ratio: 1.5)
        setRatio(axis, 0.5, fixture.child)

        let ratioConstraints = fixture.child.constraints.filter { $0.secondItem === fixture.child }
        #expect(ratioConstraints.count == 1)
        #expect(resultLength(axis, fixture) == 50)
    }

    @Test("같은 비율이면 기존 제약을 재사용한다")
    func reuse() {
        let fixture = makeFixture(.heightRatio, ratio: 1.5)
        let first = fixture.child.ec.getHeightRatioConstraint()
        #expect(fixture.child.ec.applyHeightRatio(1.5) === first)

        let other = makeFixture(.widthRatio, ratio: 1.5)
        let second = other.child.ec.getWidthRatioConstraint()
        #expect(other.child.ec.applyWidthRatio(1.5) === second)
    }

    @Test("0으로 접었다가 다시 펼친다", arguments: Axis.allCases)
    func collapseAndRestore(axis: Axis) {
        let fixture = makeFixture(axis, ratio: 1.5)
        setRatio(axis, 0, fixture.child)
        #expect(ratio(axis, fixture.child) == 0)
        #expect(resultLength(axis, fixture) == 0)

        setRatio(axis, 1.5, fixture.child)
        #expect(ratio(axis, fixture.child) == 1.5)
        #expect(resultLength(axis, fixture) == 150)
    }

    @Test("고정 크기 제약이 있으면 그 제약을 0으로 접고, 비율을 주면 비율이 우선한다", arguments: Axis.allCases)
    func existingFixedSize(axis: Axis) {
        let fixture = makeFixture(axis, ratio: nil)
        switch axis {
        case .heightRatio: fixture.child.ec.make().height(40)
        case .widthRatio: fixture.child.ec.make().width(40)
        }

        setRatio(axis, 0, fixture.child)
        #expect(resultLength(axis, fixture) == 0)

        setRatio(axis, 1.5, fixture.child)
        #expect(resultLength(axis, fixture) == 150)
    }

    @Test("고정 크기 제약을 접고 펼치기를 반복해도 비율이 유지된다", arguments: Axis.allCases)
    func existingFixedSizeRepeatedly(axis: Axis) {
        let fixture = makeFixture(axis, ratio: nil)
        switch axis {
        case .heightRatio: fixture.child.ec.make().height(40)
        case .widthRatio: fixture.child.ec.make().width(40)
        }

        for _ in 0..<2 {
            setRatio(axis, 0, fixture.child)
            setRatio(axis, 0, fixture.child)
            #expect(resultLength(axis, fixture) == 0)
            setRatio(axis, 1.5, fixture.child)
            #expect(resultLength(axis, fixture) == 150)
        }
    }

    @Test("음수, NaN, 무한대는 0으로 처리한다", arguments: [-1, .nan, .infinity] as [CGFloat])
    func invalidValues(value: CGFloat) {
        for axis in Axis.allCases {
            let fixture = makeFixture(axis, ratio: 1.5)
            setRatio(axis, value, fixture.child)
            #expect(ratio(axis, fixture.child) == 0)
            #expect(resultLength(axis, fixture) == 0)
        }
    }

    @Test("relation을 지정한다", arguments: [NSLayoutConstraint.Relation.equal, .greaterThanOrEqual, .lessThanOrEqual])
    func relation(relation: NSLayoutConstraint.Relation) {
        let view = UIView()
        view.ec.make().heightRatio(1.5, relation)
        #expect(view.ec.getHeightRatioConstraint()?.relation == relation)

        let other = UIView()
        other.ec.widthRatio(1.5, relation)
        #expect(other.ec.getWidthRatioConstraint()?.relation == relation)
    }

    @Test("반대 방향으로 만든 비율 제약은 역수로 읽는다")
    func reciprocal() {
        let xibStyle = UIView()
        xibStyle.widthAnchor.constraint(equalTo: xibStyle.heightAnchor, multiplier: 0.5).isActive = true
        #expect(xibStyle.ec.heightRatio == 2)

        let other = UIView()
        other.heightAnchor.constraint(equalTo: other.widthAnchor, multiplier: 0.5).isActive = true
        #expect(other.ec.widthRatio == 2)
    }

    @Test("0을 연속으로 주거나 다시 접어도 접힌 상태를 유지한다", arguments: Axis.allCases)
    func collapseTwice(axis: Axis) {
        let fixture = makeFixture(axis, ratio: 1.5)
        for _ in 0..<2 {
            setRatio(axis, 0, fixture.child)
            setRatio(axis, 0, fixture.child)
            let active = fixture.child.constraints.filter { $0.firstAttribute == axis.resultAttribute }
            #expect(active.count == 1)
            #expect(resultLength(axis, fixture) == 0)

            setRatio(axis, 1.5, fixture.child)
            #expect(resultLength(axis, fixture) == 150)
        }
    }
}
