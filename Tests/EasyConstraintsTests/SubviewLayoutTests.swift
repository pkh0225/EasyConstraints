import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("서브뷰 배치")
struct SubviewLayoutTests {
    private let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    private let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)

    private func makeViews(_ count: Int, size: CGFloat? = nil) -> [UIView] {
        (0..<count).map { _ in
            let view = UIView()
            if let size { view.ec.make().width(size).height(size) }
            return view
        }
    }

    @Test("added(to:)는 뷰를 추가하고 자신을 돌려준다")
    func added() {
        let child = UIView()
        #expect(child.added(to: parent) === child)
        #expect(child.superview === parent)
    }

    @Test("topParentViewView는 최상위 뷰다")
    func topParent() {
        let child = UIView().added(to: UIView().added(to: parent))
        #expect(child.topParentViewView === parent)
        #expect(parent.topParentViewView === parent)
    }

    @Test("한 뷰를 inset만큼 띄워 채운다")
    func single() {
        let child = UIView()
        let returned = parent.addSubViewAutoLayout(child, edgeInsets: insets)
        let expected = CGRect(x: 2, y: 1, width: 294, height: 296)

        #expect(returned === parent)
        #expect(child.frame == expected, "레이아웃 전에도 frame이 미리 반영된다")
        parent.layoutIfNeeded()
        #expect(child.frame == expected)
    }

    @Test("isFront가 true면 기준 뷰 아래, false면 위에 넣는다", arguments: [true, false])
    func insert(isFront: Bool) {
        let base = UIView().added(to: parent)
        let inserted = UIView()
        parent.addSubViewAutoLayout(insertView: inserted, subview: base, edgeInsets: insets, isFront: isFront)
        parent.layoutIfNeeded()

        #expect(parent.subviews == (isFront ? [inserted, base] : [base, inserted]))
        #expect(inserted.frame == CGRect(x: 2, y: 1, width: 294, height: 296))
    }

    @Test("가로 등분")
    func horizontalEqually() {
        let views = makeViews(3)
        parent.addSubViewAutoLayout(
            subviews: views,
            addType: .horizontal,
            equally: true,
            edgeInsets: UIEdgeInsets(top: 10, left: 20, bottom: 10, right: 20),
            itemSpacing: 10
        )
        parent.layoutIfNeeded()

        #expect(views.map(\.frame) == [
            CGRect(x: 20, y: 10, width: 80, height: 280),
            CGRect(x: 110, y: 10, width: 80, height: 280),
            CGRect(x: 200, y: 10, width: 80, height: 280)
        ])
    }

    @Test("세로 등분")
    func verticalEqually() {
        let views = makeViews(3)
        parent.addSubViewAutoLayout(
            subviews: views,
            addType: .vertical,
            equally: true,
            edgeInsets: UIEdgeInsets(top: 20, left: 10, bottom: 20, right: 10),
            itemSpacing: 10
        )
        parent.layoutIfNeeded()

        #expect(views.map(\.frame) == [
            CGRect(x: 10, y: 20, width: 280, height: 80),
            CGRect(x: 10, y: 110, width: 280, height: 80),
            CGRect(x: 10, y: 200, width: 280, height: 80)
        ])
    }

    @Test("등분하지 않으면 각 뷰의 크기로 컨테이너 크기가 정해진다", arguments: [true, false])
    func ownSize(isHorizontal: Bool) {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.addSubViewAutoLayout(
            subviews: makeViews(3, size: 50),
            addType: isHorizontal ? .horizontal : .vertical,
            equally: false,
            edgeInsets: UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5),
            itemSpacing: 10
        )
        let size = container.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)

        // 긴 쪽: 50 × 3 + 10 × 2 + 5 × 2, 짧은 쪽: 50 + 5 × 2
        #expect(size == (isHorizontal ? CGSize(width: 180, height: 60) : CGSize(width: 60, height: 180)))
    }

    @Test("뷰가 하나면 꽉 채우고, 없으면 아무것도 하지 않는다")
    func boundaryCounts() {
        let view = UIView()
        parent.addSubViewAutoLayout(subviews: [view], addType: .horizontal, equally: true)
        parent.layoutIfNeeded()
        #expect(view.frame == parent.bounds)

        let empty = UIView()
        empty.addSubViewAutoLayout(subviews: [], addType: .vertical, equally: true)
        #expect(empty.subviews.isEmpty)
        #expect(empty.constraints.isEmpty)
    }
}
