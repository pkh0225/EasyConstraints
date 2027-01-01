import UIKit
@testable import EasyConstraints

/// 300×300 부모와 자식 뷰 한 쌍. `ec`는 뷰를 약하게 참조하므로 테스트 동안 둘 다 잡고 있는다.
@MainActor
final class Fixture {
    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let child: UIView

    convenience init() {
        self.init(child: UIView())
    }

    init(child: UIView) {
        self.child = child
        parent.addSubview(child)
        child.translatesAutoresizingMaskIntoConstraints = false
    }

    func layout() {
        parent.setNeedsLayout()
        parent.layoutIfNeeded()
    }

    /// Interface Builder가 trailing / bottom에 만드는 방향: `parent.attribute = child.attribute + constant`
    @discardableResult
    func addReversed(_ attribute: NSLayoutConstraint.Attribute, _ constant: CGFloat) -> NSLayoutConstraint {
        let constraint = NSLayoutConstraint(
            item: parent,
            attribute: attribute,
            relatedBy: .equal,
            toItem: child,
            attribute: attribute,
            multiplier: 1,
            constant: constant
        )
        constraint.isActive = true
        return constraint
    }
}

/// `ec`가 지원하는 속성을 테스트 인자로 쓰기 위한 목록
enum Attribute: String, CaseIterable, Sendable {
    case left, right, leading, trailing, top, bottom, width, height, centerX, centerY

    /// 값이 커질수록 안쪽으로 들어가도록 setter가 부호를 바꾸는 속성
    var isEndEdge: Bool { self == .right || self == .trailing || self == .bottom }

    var isSize: Bool { self == .width || self == .height }

    var layoutAttribute: NSLayoutConstraint.Attribute {
        switch self {
        case .left: return .left
        case .right: return .right
        case .leading: return .leading
        case .trailing: return .trailing
        case .top: return .top
        case .bottom: return .bottom
        case .width: return .width
        case .height: return .height
        case .centerX: return .centerX
        case .centerY: return .centerY
        }
    }
}

@MainActor
extension Attribute {
    /// `make()`로 부모의 같은 속성에 연결한다. 크기 속성은 상수 제약을 만든다.
    func make(_ fixture: Fixture, _ constant: CGFloat) {
        let parent = fixture.parent
        let make = fixture.child.ec.make()
        switch self {
        case .left: make.left(parent.leftAnchor, constant)
        case .right: make.right(parent.rightAnchor, constant)
        case .leading: make.leading(parent.leadingAnchor, constant)
        case .trailing: make.trailing(parent.trailingAnchor, constant)
        case .top: make.top(parent.topAnchor, constant)
        case .bottom: make.bottom(parent.bottomAnchor, constant)
        case .width: make.width(constant)
        case .height: make.height(constant)
        case .centerX: make.centerX(parent.centerXAnchor, constant)
        case .centerY: make.centerY(parent.centerYAnchor, constant)
        }
    }

    func value(_ ec: EasyConstraints) -> CGFloat {
        switch self {
        case .left: return ec.left
        case .right: return ec.right
        case .leading: return ec.leading
        case .trailing: return ec.trailing
        case .top: return ec.top
        case .bottom: return ec.bottom
        case .width: return ec.width
        case .height: return ec.height
        case .centerX: return ec.centerX
        case .centerY: return ec.centerY
        }
    }

    func assign(_ value: CGFloat, to ec: EasyConstraints) {
        switch self {
        case .left: ec.left = value
        case .right: ec.right = value
        case .leading: ec.leading = value
        case .trailing: ec.trailing = value
        case .top: ec.top = value
        case .bottom: ec.bottom = value
        case .width: ec.width = value
        case .height: ec.height = value
        case .centerX: ec.centerX = value
        case .centerY: ec.centerY = value
        }
    }

    func callSetter(_ value: CGFloat, on ec: EasyConstraints) -> EasyConstraints {
        switch self {
        case .left: return ec.left(value)
        case .right: return ec.right(value)
        case .leading: return ec.leading(value)
        case .trailing: return ec.trailing(value)
        case .top: return ec.top(value)
        case .bottom: return ec.bottom(value)
        case .width: return ec.width(value)
        case .height: return ec.height(value)
        case .centerX: return ec.centerX(value)
        case .centerY: return ec.centerY(value)
        }
    }

    func defaultValue(_ ec: EasyConstraints) -> CGFloat {
        switch self {
        case .left: return ec.leftDefault
        case .right: return ec.rightDefault
        case .leading: return ec.leadingDefault
        case .trailing: return ec.trailingDefault
        case .top: return ec.topDefault
        case .bottom: return ec.bottomDefault
        case .width: return ec.widthDefault
        case .height: return ec.heightDefault
        case .centerX: return ec.centerXDefault
        case .centerY: return ec.centerYDefault
        }
    }

    func exists(_ ec: EasyConstraints) -> Bool {
        switch self {
        case .left: return ec.isLeft
        case .right: return ec.isRight
        case .leading: return ec.isLeading
        case .trailing: return ec.isTrailing
        case .top: return ec.isTop
        case .bottom: return ec.isBottom
        case .width: return ec.isWidth
        case .height: return ec.isHeight
        case .centerX: return ec.isCenterX
        case .centerY: return ec.isCenterY
        }
    }

    func setPriority(_ priority: UILayoutPriority, on ec: EasyConstraints) {
        let target = ec.priority()
        switch self {
        case .left: target.left(priority)
        case .right: target.right(priority)
        case .leading: target.leading(priority)
        case .trailing: target.trailing(priority)
        case .top: target.top(priority)
        case .bottom: target.bottom(priority)
        case .width: target.width(priority)
        case .height: target.height(priority)
        case .centerX: target.centerX(priority)
        case .centerY: target.centerY(priority)
        }
    }
}
