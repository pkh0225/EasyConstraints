//
//  EasyConstrains+Gone.swift
//  EasyConstraints
//
//  Created by 박길호(파트너) - 서비스개발담당App개발팀 on 12/23/24.
//

import UIKit

public struct GoneType: OptionSet, @unchecked Sendable {
    public let rawValue: Int

    nonisolated public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    public static let leading = GoneType(rawValue: 1 << 0)
    public static let trailing = GoneType(rawValue: 1 << 1)
    public static let top = GoneType(rawValue: 1 << 2)
    public static let bottom = GoneType(rawValue: 1 << 3)
    public static let width = GoneType(rawValue: 1 << 4)
    public static let height = GoneType(rawValue: 1 << 5)

    public static let size: GoneType = [.width, .height]

    public static let widthLeading: GoneType = [.width, .leading]
    public static let widthTrailing: GoneType = [.width, .trailing]
    public static let widthPadding: GoneType = [.width, .leading, .trailing]

    public static let heightTop: GoneType = [.height, .top]
    public static let heightBottom: GoneType = [.height, .bottom]
    public static let heightPadding: GoneType = [.height, .top, .bottom]

    public static let padding: GoneType = [.leading, .trailing, .top, .bottom]
    public static let all: GoneType = [.leading, .trailing, .top, .bottom, .width, .height]
}

extension EasyConstraints {
    class GoneInfo {
        var widthEmptyConstraint: NSLayoutConstraint?
        var heightEmptyConstraint: NSLayoutConstraint?
        var widthGoneValue: CGFloat?
        var heightGoneValue: CGFloat?
        var topGoneValue: CGFloat?
        var leadingGoneValue: CGFloat?
        var bottomGoneValue: CGFloat?
        var trailingGoneValue: CGFloat?
        /// 현재 접혀 있는 속성. 이미 접힌 상태의 0과 원래 값 0을 구분한다.
        var collapsed: GoneType = []
    }

    // MARK: - GONE
    public var gone: Bool {
        get {
            fatalError("You cannot read from this object.")
        }
        set {
            if newValue {
               gone()
            }
            else {
                goneRemove()
            }
        }
    }

    /// only widht gone
    public var goneWidth: Bool {
        get {
            fatalError("You cannot read from this object.")
        }
        set {
            if newValue {
                gone(.width)
            }
            else {
                goneRemove(.width)
            }
        }
    }

    /// only height gone
    public var goneHeight: Bool {
        get {
            fatalError("You cannot read from this object.")
        }
        set {
            if newValue {
                gone(.height)
            }
            else {
                goneRemove(.height)
            }
        }
    }

    /// gone
    ///
    ///  - leading = GoneType(rawValue: 1 << 0)
    ///  - trailing = GoneType(rawValue: 1 << 1)
    ///  - top = GoneType(rawValue: 1 << 2)
    ///  - bottom = GoneType(rawValue: 1 << 3)
    ///  - width = GoneType(rawValue: 1 << 4)
    ///  - height = GoneType(rawValue: 1 << 5)
    ///
    ///  - Note:  안드로이드 gone과 유사
    ///
    /// - Example:
    /// ```swift
    ///  size: GoneType = [.width, .height]
    ///
    ///  widthLeading: GoneType = [.width, .leading]
    ///  widthTrailing: GoneType = [.width, .trailing]
    ///  widthPadding: GoneType = [.width, .leading, .trailing]
    ///
    ///  heightTop: GoneType = [.height, .top]
    ///  heightBottom: GoneType = [.height, .bottom]
    ///  heightPadding: GoneType = [.height, .top, .bottom]
    ///
    ///  padding: GoneType = [.leading, .trailing, .top, .bottom]
    ///  all: GoneType = [.leading, .trailing, .top, .bottom, .width, .height]
    /// ```
    ///
    /// - Parameter type: GoneType
    public func gone(_ type: GoneType = .all) {
        guard let view = self.view else { return }
        guard type.isEmpty == false else { return }
        view.isHidden = true

        if type.contains(.width) {
            if isWidth {
                collapse(.width, .width, \.widthGoneValue)
            }
            else {
                if let c = self.goneInfo.widthEmptyConstraint {
                    if  c.constant != 0 {
                        self.goneInfo.widthGoneValue = c.constant
                    }
                    else if view.frame.size.width != 0 {
                        self.goneInfo.widthGoneValue = view.frame.size.width
                    }
                    c.constant = 0
                }
                else {
                    let constraint = NSLayoutConstraint(
                        item: view,
                        attribute: .width,
                        relatedBy: .equal,
                        toItem: nil,
                        attribute: .width,
                        multiplier: 1,
                        constant: 0
                    )
                    view.addConstraint(constraint)
                    self.goneInfo.widthEmptyConstraint = constraint
                    if view.frame.size.width != 0 {
                        self.goneInfo.widthGoneValue = view.frame.size.width
                    }
                }
            }
        }
        if type.contains(.height) {
            if isHeight {
                collapse(.height, .height, \.heightGoneValue)
            }
            else {
                if let c = self.goneInfo.heightEmptyConstraint {
                    if c.constant != 0 {
                        self.goneInfo.heightGoneValue = c.constant
                    }
                    else if view.frame.size.height != 0 {
                        self.goneInfo.heightGoneValue = view.frame.size.height
                    }
                    c.constant = 0
                }
                else {
                    let constraint = NSLayoutConstraint(
                        item: view,
                        attribute: .height,
                        relatedBy: .equal,
                        toItem: nil,
                        attribute: .height,
                        multiplier: 1,
                        constant: 0
                    )
                    view.addConstraint(constraint)
                    self.goneInfo.heightEmptyConstraint = constraint
                    if view.frame.size.height != 0 {
                        self.goneInfo.heightGoneValue = view.frame.size.height
                    }
                }
            }
        }
        if type.contains(.leading) {
            if isLeading {
                collapse(.leading, .leading, \.leadingGoneValue)
            }
        }
        if type.contains(.trailing) {
            if isTrailing {
                collapse(.trailing, .trailing, \.trailingGoneValue)
            }
        }
        if type.contains(.top) {
            if isTop {
                collapse(.top, .top, \.topGoneValue)
            }
        }
        if type.contains(.bottom) {
            if isBottom {
                collapse(.bottom, .bottom, \.bottomGoneValue)
            }
        }

        view.setNeedsLayout()
    }

    public func goneRemove(_ type: GoneType = .all) {
        guard let view = self.view else { return }
        view.isHidden = false

        if type.contains(.width) {
            if let c: NSLayoutConstraint = self.goneInfo.widthEmptyConstraint {
                view.removeConstraint(c)
                self.goneInfo.widthEmptyConstraint = nil
                if let value = self.goneInfo.widthGoneValue {
                    view.frame.size.width = value
                }
            }
            else if isWidth {
                restore(.width, .width, \.widthGoneValue, default: widthDefault)
            }
        }
        if type.contains(.height) {
            if let c: NSLayoutConstraint = self.goneInfo.heightEmptyConstraint {
                view.removeConstraint(c)
                self.goneInfo.heightEmptyConstraint = nil
                if let value = self.goneInfo.heightGoneValue {
                    view.frame.size.height = value
                }
            }
            else if isHeight {
                restore(.height, .height, \.heightGoneValue, default: heightDefault)
            }
        }
        if type.contains(.leading) {
            if isLeading {
                restore(.leading, .leading, \.leadingGoneValue, default: leadingDefault)
            }
        }
        if type.contains(.trailing) {
            if isTrailing {
                restore(.trailing, .trailing, \.trailingGoneValue, default: trailingDefault)
            }
        }
        if type.contains(.top) {
            if isTop {
                restore(.top, .top, \.topGoneValue, default: topDefault)
            }
        }
        if type.contains(.bottom) {
            if isBottom {
                restore(.bottom, .bottom, \.bottomGoneValue, default: bottomDefault)
            }
        }

        view.setNeedsLayout()
    }

    /// constant를 저장하고 0으로 만든다.
    private func collapse(
        _ type: GoneType,
        _ attribute: NSLayoutConstraint.Attribute,
        _ savedValue: ReferenceWritableKeyPath<GoneInfo, CGFloat?>
    ) {
        guard let constant = getLayoutConstraint(attribute)?.constant else { return }
        // 연속으로 gone을 호출했을 때 접힌 값 0으로 덮어쓰지 않는다.
        if constant != 0 || !goneInfo.collapsed.contains(type) {
            goneInfo[keyPath: savedValue] = constant
        }
        goneInfo.collapsed.insert(type)
        setConstraint(attribute, 0)
    }

    /// 저장한 constant로 되돌린다. setter는 부호를 바꿀 수 있어 constant를 직접 설정한다.
    private func restore(
        _ type: GoneType,
        _ attribute: NSLayoutConstraint.Attribute,
        _ savedValue: ReferenceWritableKeyPath<GoneInfo, CGFloat?>,
        default defaultValue: CGFloat
    ) {
        goneInfo.collapsed.remove(type)
        setConstraint(attribute, goneInfo[keyPath: savedValue] ?? defaultValue)
    }
}
