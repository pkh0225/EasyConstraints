import Testing
import UIKit
@testable import EasyConstraints

@MainActor
@Suite("Safe Area와 윈도우 컨트롤")
struct SafeAreaTests {
    private let insets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)

    /// Safe Area inset이 실제로 생기도록 윈도우에 올린 화면
    private func makeScreen() -> (window: UIWindow, view: UIView) {
        let controller = UIViewController()
        controller.additionalSafeAreaInsets = UIEdgeInsets(top: 50, left: 10, bottom: 30, right: 20)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 600))
        window.rootViewController = controller
        window.isHidden = false
        window.layoutIfNeeded()
        return (window, controller.view)
    }

    @Test("safe…Anchor는 safeAreaLayoutGuide의 앵커다")
    func anchors() {
        let view = UIView()
        let guide = view.safeAreaLayoutGuide
        #expect(view.safeTopAnchor == guide.topAnchor)
        #expect(view.safeBottomAnchor == guide.bottomAnchor)
        #expect(view.safeLeftAnchor == guide.leftAnchor)
        #expect(view.safeRightAnchor == guide.rightAnchor)
        #expect(view.safeLeadingAnchor == guide.leadingAnchor)
        #expect(view.safeTrailingAnchor == guide.trailingAnchor)
    }

    @Test("Safe Area 안쪽에 inset을 더해 배치한다", arguments: [true, false])
    func addSubview(safeBottom: Bool) {
        let screen = makeScreen()
        let child = UIView()
        screen.view.addSubViewSafeArea(subView: child, insets: insets, safeBottom: safeBottom)
        screen.view.layoutIfNeeded()

        let safeFrame = screen.view.safeAreaLayoutGuide.layoutFrame
        let bottom = safeBottom ? safeFrame.maxY : screen.view.bounds.maxY
        #expect(safeFrame.maxY < screen.view.bounds.maxY)
        #expect(child.frame.minX == safeFrame.minX + insets.left)
        #expect(child.frame.minY == safeFrame.minY + insets.top)
        #expect(child.frame.maxX == safeFrame.maxX - insets.right)
        #expect(child.frame.maxY == bottom - insets.bottom)
    }

    @Test("setWindowControlGuide는 leading 값을 유지한 채 guide로 옮긴다")
    func windowControlGuide() throws {
        guard #available(iOS 26.0, *) else { return }
        let fixture = Fixture()
        fixture.child.ec.make().leading(fixture.parent.leadingAnchor, 16).top(fixture.parent.topAnchor)
        let original = try #require(fixture.parent.constraints.first { $0.firstAttribute == .leading })
        fixture.parent.setWindowControlGuide(fixture.child)

        let replaced = fixture.parent.constraints.filter {
            $0.firstItem === fixture.child && $0.firstAttribute == .leading
        }
        #expect(original.isActive == false)
        #expect(replaced.count == 1)
        #expect(replaced.first?.constant == 16)
        #expect(replaced.first?.secondItem is UILayoutGuide)
    }

    @Test("addSubWindowControlGuide는 지정한 방향만 guide에 연결한다", arguments: [
        UIRectEdge.left, .right, .top, .bottom, .all
    ])
    func addSubWindowControlGuide(edge: UIRectEdge) {
        guard #available(iOS 26.0, *) else { return }
        let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        let child = UIView()
        parent.addSubWindowControlGuide(child, rectEdge: edge, edgeInsets: insets)

        let expected: [(NSLayoutConstraint.Attribute, UIRectEdge, CGFloat)] = [
            (.top, .top, 1), (.leading, .left, 2), (.bottom, .bottom, -3), (.trailing, .right, -4)
        ]
        #expect(child.translatesAutoresizingMaskIntoConstraints == false)
        for (attribute, side, constant) in expected {
            let constraint = parent.constraints.first { $0.firstItem === child && $0.firstAttribute == attribute }
            #expect(constraint?.constant == constant)
            #expect((constraint?.secondItem is UILayoutGuide) == edge.contains(side))
        }
    }
}
