//
//  EasyConstraints+UIView.swift
//  EasyConstraints
//
//  Created by 박길호(파트너) - 서비스개발담당App개발팀 on 12/23/24.
//

import UIKit

extension UIView {
    public enum VIEW_ADD_TYPE  {
        case horizontal
        case vertical
    }

    private struct EasyConstraintsKey {
        nonisolated(unsafe) static var easyConstraints: UInt8 = 0
    }

    public var ec: EasyConstraints {
        return easyConstraints
    }

    private var easyConstraints: EasyConstraints {
        get {
            if let info = objc_getAssociatedObject(self, &EasyConstraintsKey.easyConstraints) as? EasyConstraints {
                return info
            }
            let info = EasyConstraints(view: self)
            objc_setAssociatedObject(self, &EasyConstraintsKey.easyConstraints, info, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return info
        }
        set {
            objc_setAssociatedObject(self, &EasyConstraintsKey.easyConstraints, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// self와 targetView를 잇는 leading 제약을 찾아 비활성화한 뒤,
    /// window control cornerAdaptation margins guide의 leading에 다시 연결한다.
    /// 기존 leading constant(예: 16)는 유지한다. iOS 26 미만에서는 no-op이다.
    /// - Note: 제약은 제거보다 `isActive = false`가 안전하다.
    ///   스토리보드 IBOutlet 참조가 남고, Auto Layout 표준 방식이다.
    public func setWindowControlGuide(_ targetView: UIView) {
        guard #available(iOS 26.0, *) else { return }

        let isSelfSide: (AnyObject?) -> Bool = { item in
            if item === self { return true }
            if let guide = item as? UILayoutGuide, guide.owningView === self { return true }
            return false
        }

        let isTargetLeadingConstraint: (NSLayoutConstraint) -> Bool = { constraint in
            let firstIsTargetLeading = constraint.firstItem === targetView
                && (constraint.firstAttribute == .leading || constraint.firstAttribute == .left)
                && isSelfSide(constraint.secondItem)
            let secondIsTargetLeading = constraint.secondItem === targetView
                && (constraint.secondAttribute == .leading || constraint.secondAttribute == .left)
                && isSelfSide(constraint.firstItem)
            return firstIsTargetLeading || secondIsTargetLeading
        }

        let leadingConstraints = constraints.filter(isTargetLeadingConstraint)
        // target.leading = other.leading + constant 형태를 기준으로 constant 보존
        let preservedConstant: CGFloat = {
            guard let constraint = leadingConstraints.first else { return 0 }
            if constraint.firstItem === targetView {
                return constraint.constant
            }
            return -constraint.constant
        }()

        leadingConstraints.forEach { $0.isActive = false }

        let contentGuide = layoutGuide(for: .safeArea(cornerAdaptation: .horizontal))
        targetView.leadingAnchor.constraint(
            equalTo: contentGuide.leadingAnchor,
            constant: preservedConstant
        ).isActive = true
    }

    /// 윈도우 컨트롤을 피하도록 subview를 추가한다.
    /// - rectEdge에 left/right가 있으면 `.horizontal` (옆으로 밀림)
    /// - top/bottom만 있으면 `.vertical` (아래로 밀림)
    @available(iOS 26.0, *)
    public func addSubWindowControlGuide(_ subview: UIView, rectEdge: UIRectEdge = .left, edgeInsets: UIEdgeInsets = .zero) {
        self.addSubview(subview)
        subview.translatesAutoresizingMaskIntoConstraints = false

        let usesHorizontal = rectEdge.contains(.left) || rectEdge.contains(.right)
        let contentGuide = self.layoutGuide(
            for: .safeArea(cornerAdaptation: usesHorizontal ? .horizontal : .vertical)
        )

        NSLayoutConstraint.activate([
            subview.topAnchor.constraint(equalTo: rectEdge.contains(.top) ? contentGuide.topAnchor : self.topAnchor, constant: edgeInsets.top),
            subview.leadingAnchor.constraint(equalTo: rectEdge.contains(.left) ? contentGuide.leadingAnchor : self.leadingAnchor, constant: edgeInsets.left),
            subview.bottomAnchor.constraint(equalTo: rectEdge.contains(.bottom) ? contentGuide.bottomAnchor : self.bottomAnchor, constant: -edgeInsets.bottom),
            subview.trailingAnchor.constraint(equalTo: rectEdge.contains(.right) ? contentGuide.trailingAnchor : self.trailingAnchor, constant: -edgeInsets.right)
        ])
    }

    @discardableResult
    public func addSubViewAutoLayout(_ subview: UIView, edgeInsets: UIEdgeInsets = .zero) -> Self {
        self.addSubview(subview)
        return self.setSubViewAutoLayout(subview, edgeInsets: edgeInsets)
    }

    @discardableResult
    public func addSubViewAutoLayout(insertView: UIView, subview: UIView, edgeInsets: UIEdgeInsets = .zero, isFront: Bool) -> Self {
        if isFront {
            self.insertSubview(insertView, belowSubview: subview)
        }
        else {
            self.insertSubview(insertView, aboveSubview: subview)
        }
        return self.setSubViewAutoLayout(insertView, edgeInsets: edgeInsets)
    }

    @discardableResult
    private func setSubViewAutoLayout(_ subview: UIView, edgeInsets: UIEdgeInsets) -> Self {
        subview.translatesAutoresizingMaskIntoConstraints = false

        // 제약이 확정할 프레임을 미리 반영한다.
        // 레이아웃 패스 전에 subview가 self.width를 읽어도 xib 기본값이 아닌 실제 크기를 보게 된다.
        let targetFrame = self.bounds.inset(by: edgeInsets)
        if !targetFrame.isEmpty {
            subview.frame = targetFrame
        }
        
        let views: Dictionary = ["subview": subview]
        let edgeInsetsDic: Dictionary = [
            "top": (edgeInsets.top),
            "left": (edgeInsets.left),
            "bottom": (edgeInsets.bottom),
            "right": (edgeInsets.right)
        ]

        self.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "H:|-(left)-[subview]-(right)-|",
                                                           options: NSLayoutConstraint.FormatOptions(rawValue: 0),
                                                           metrics: edgeInsetsDic,
                                                           views: views))

        self.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|-(top)-[subview]-(bottom)-|",
                                                           options: NSLayoutConstraint.FormatOptions(rawValue: 0),
                                                           metrics: edgeInsetsDic,
                                                           views: views))
        return self
    }

    @discardableResult
    public func addSubViewAutoLayout(subviews: [UIView],
                                     addType: VIEW_ADD_TYPE,
                                     equally: Bool,
                                     edgeInsets: UIEdgeInsets = .zero,
                                     itemSpacing: CGFloat = 0.0) -> Self {
        guard !subviews.isEmpty else { return self }

        subviews.forEach {
            self.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        if addType == .horizontal {
            if equally {
                for i in 1..<subviews.count {
                    NSLayoutConstraint.activate([
                        subviews[i].widthAnchor.constraint(equalTo: subviews.first!.widthAnchor)])
                }
            }

            NSLayoutConstraint.activate([
                subviews[0].topAnchor.constraint(equalTo: self.topAnchor, constant: edgeInsets.top),
                subviews[0].leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: edgeInsets.left),
                subviews[0].bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -edgeInsets.bottom),
            ])

            for i in 1..<subviews.count {
                NSLayoutConstraint.activate([
                    subviews[i].leadingAnchor.constraint(equalTo: subviews[i-1].trailingAnchor, constant: itemSpacing),
                    subviews[i].topAnchor.constraint(equalTo: self.topAnchor, constant: edgeInsets.top),
                    subviews[i].bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -edgeInsets.bottom)
                ])
            }

            NSLayoutConstraint.activate([
                subviews.last!.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -edgeInsets.right)
            ])
        }
        else {
            if equally {
                for i in 1..<subviews.count {
                    NSLayoutConstraint.activate([
                        subviews[i].heightAnchor.constraint(equalTo: subviews.first!.heightAnchor)])
                }
            }

            NSLayoutConstraint.activate([
                subviews[0].topAnchor.constraint(equalTo: self.topAnchor, constant: edgeInsets.top),
                subviews[0].leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: edgeInsets.left),
                subviews[0].trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -edgeInsets.right),
            ])

            for i in 1..<subviews.count {
                NSLayoutConstraint.activate([
                    subviews[i].topAnchor.constraint(equalTo: subviews[i-1].bottomAnchor, constant: itemSpacing),
                    subviews[i].leadingAnchor.constraint(equalTo: self.leadingAnchor, constant: edgeInsets.left),
                    subviews[i].trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -edgeInsets.right)
                ])
            }

            NSLayoutConstraint.activate([
                subviews.last!.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -edgeInsets.bottom)
            ])
        }
        return self
    }

    @discardableResult
    public func removeSuperViewAllConstraints() -> Self {
        guard let superview: UIView = self.superview else { return self }

        for c: NSLayoutConstraint in superview.constraints {
            if c.firstItem === self || c.secondItem === self {
                superview.removeConstraint(c)
            }
        }
        return self
    }

    @discardableResult
    public func removeConstraint(attribute: NSLayoutConstraint.Attribute) -> Self {
        guard let superview: UIView = self.superview else { return self }

        for c: NSLayoutConstraint in superview.constraints {
            if c.firstItem === self && c.firstAttribute == attribute {
                superview.removeConstraint(c)
            }
            else if c.secondItem === self && c.secondAttribute == attribute {
                superview.removeConstraint(c)
            }
        }
        return self
    }

    @discardableResult
    public func removeAllConstraints() -> Self {
        self.removeSuperViewAllConstraints()
        self.removeConstraints(self.constraints)
        return self
    }

    @discardableResult
    public func addSubViewSafeArea(subView: UIView, insets: UIEdgeInsets = .zero, safeBottom: Bool = true) -> Self {
        subView.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(subView)

        if safeBottom {
            NSLayoutConstraint.activate([
                self.safeLeftAnchor.constraint(equalTo: subView.leftAnchor, constant: -insets.left),
                self.safeRightAnchor.constraint(equalTo: subView.rightAnchor, constant: insets.right),
                self.safeTopAnchor.constraint(equalTo: subView.topAnchor, constant: -insets.top),
                self.safeBottomAnchor.constraint(equalTo: subView.bottomAnchor, constant: insets.bottom)
            ])
        }
        else {
            NSLayoutConstraint.activate([
                self.safeLeftAnchor.constraint(equalTo: subView.leftAnchor, constant: -insets.left),
                self.safeRightAnchor.constraint(equalTo: subView.rightAnchor, constant: insets.right),
                self.safeTopAnchor.constraint(equalTo: subView.topAnchor, constant: -insets.top),
                self.bottomAnchor.constraint(equalTo: subView.bottomAnchor, constant: insets.bottom)
            ])
        }
        return self
    }
}

extension UIView {
    public var topParentViewView: UIView {
        guard let superview: UIView = superview else {
            return  self
        }
        return superview.topParentViewView
    }

    @discardableResult
    public func added(to superView: UIView) -> Self {
        superView.addSubview(self)
        return self
    }
}

// MARK: - UIView Extension SafeArea
extension UIView {
    public var safeTopAnchor: NSLayoutYAxisAnchor {
        return self.safeAreaLayoutGuide.topAnchor
    }

    public var safeLeftAnchor: NSLayoutXAxisAnchor {
        return self.safeAreaLayoutGuide.leftAnchor
    }

    public var safeLeadingAnchor: NSLayoutXAxisAnchor {
        return self.safeAreaLayoutGuide.leadingAnchor
    }

    public var safeRightAnchor: NSLayoutXAxisAnchor {
        return self.safeAreaLayoutGuide.rightAnchor
    }

    public var safeTrailingAnchor: NSLayoutXAxisAnchor {
        return self.safeAreaLayoutGuide.trailingAnchor
    }

    public var safeBottomAnchor: NSLayoutYAxisAnchor {
        return self.safeAreaLayoutGuide.bottomAnchor
    }
}
