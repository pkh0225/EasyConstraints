import UIKit
import EasyConstraints

/// 기능별 데모 화면의 공통 틀.
/// 위에는 결과를 보여 주는 `canvas`, 아래에는 현재 값과 조작 컨트롤이 있다.
class DemoViewController: UIViewController {
    let canvas = UIView()
    private let statusLabel = UILabel()
    private let controls = UIStackView()

    /// 화면에 표시할 현재 상태. 하위 클래스에서 재정의한다.
    var statusText: String { "" }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateStatus()
    }

    private func setupLayout() {
        canvas.backgroundColor = .secondarySystemBackground
        canvas.layer.borderColor = UIColor.systemGray.cgColor
        canvas.layer.borderWidth = 1
        canvas.clipsToBounds = true

        statusLabel.numberOfLines = 0
        statusLabel.font = UIFontMetrics(forTextStyle: .footnote)
            .scaledFont(for: .monospacedSystemFont(ofSize: 13, weight: .regular))
        statusLabel.adjustsFontForContentSizeCategory = true
        statusLabel.accessibilityIdentifier = "status"

        controls.axis = .vertical
        controls.spacing = 12

        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .onDrag
        canvas.added(to: view).ec.make()
            .top(view.safeTopAnchor, 12)
            .leading(view.safeLeadingAnchor, 16)
            .trailing(view.safeTrailingAnchor, -16)
            .heightAnchor(view.safeAreaLayoutGuide.heightAnchor, multiplier: 0.4)
        scrollView.added(to: view).ec.make()
            .top(canvas.bottomAnchor, 12)
            .leading(view.safeLeadingAnchor)
            .trailing(view.safeTrailingAnchor)
            .bottom(view.bottomAnchor)

        let content = UIStackView(arrangedSubviews: [statusLabel, controls])
        content.axis = .vertical
        content.spacing = 16
        content.added(to: scrollView).ec.make()
            .top(scrollView.contentLayoutGuide.topAnchor)
            .bottom(scrollView.contentLayoutGuide.bottomAnchor, -24)
            .leading(scrollView.frameLayoutGuide.leadingAnchor, 16)
            .trailing(scrollView.frameLayoutGuide.trailingAnchor, -16)
    }

    // MARK: - 상태 갱신

    /// 제약을 바꾼 뒤 호출하면 애니메이션으로 레이아웃하고 상태 문구를 갱신한다.
    func applyChanges(animated: Bool = true) {
        canvas.setNeedsLayout()
        if animated {
            UIView.animate(withDuration: 0.25) { [weak self] in
                self?.canvas.layoutIfNeeded()
            }
        }
        else {
            canvas.layoutIfNeeded()
        }
        updateStatus()
    }

    private func updateStatus() {
        let text = statusText
        guard statusLabel.text != text else { return }
        statusLabel.text = text
    }

    func clearCanvas() {
        canvas.subviews.forEach { $0.removeFromSuperview() }
    }

    // MARK: - 컨트롤

    func makeBox(_ title: String, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = title
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.backgroundColor = color
        return label
    }

    @discardableResult
    func addSlider(
        _ title: String,
        range: ClosedRange<Float>,
        value: CGFloat,
        format: String = "%.0f",
        onChange: @escaping (CGFloat) -> Void
    ) -> DemoSlider {
        let slider = DemoSlider(title: title, range: range, value: value, format: format)
        slider.onChange = { [weak self] value in
            onChange(value)
            self?.applyChanges(animated: false)
        }
        controls.addArrangedSubview(slider)
        return slider
    }

    @discardableResult
    func addSegment(_ titles: [String], onChange: @escaping (Int) -> Void) -> UISegmentedControl {
        let segment = UISegmentedControl(items: titles)
        segment.selectedSegmentIndex = 0
        segment.addAction(UIAction { [weak self, weak segment] _ in
            guard let segment else { return }

            onChange(segment.selectedSegmentIndex)
            self?.applyChanges()
        }, for: .valueChanged)
        controls.addArrangedSubview(segment)
        return segment
    }

    @discardableResult
    func addSwitch(_ title: String, isOn: Bool, onChange: @escaping (Bool) -> Void) -> UISwitch {
        let label = UILabel()
        label.text = title
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        let toggle = UISwitch()
        toggle.isOn = isOn
        toggle.accessibilityLabel = title
        toggle.addAction(UIAction { [weak self, weak toggle] _ in
            guard let toggle else { return }

            onChange(toggle.isOn)
            self?.applyChanges()
        }, for: .valueChanged)
        let row = UIStackView(arrangedSubviews: [label, toggle])
        row.alignment = .center
        row.spacing = 8
        controls.addArrangedSubview(row)
        return toggle
    }

    func addButtons(_ buttons: [(title: String, action: () -> Void)]) {
        let row = UIStackView()
        row.spacing = 8
        row.distribution = .fillEqually
        for item in buttons {
            var configuration = UIButton.Configuration.tinted()
            configuration.title = item.title
            configuration.titleAlignment = .center
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 6, bottom: 8, trailing: 6)
            let action = item.action
            let button = UIButton(configuration: configuration, primaryAction: UIAction { [weak self] _ in
                action()
                self?.applyChanges()
            })
            row.addArrangedSubview(button)
        }
        controls.addArrangedSubview(row)
    }

    func addControl(_ control: UIView) {
        controls.addArrangedSubview(control)
    }

    func addNote(_ text: String) {
        let label = UILabel()
        label.text = text
        label.textColor = .secondaryLabel
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        controls.addArrangedSubview(label)
    }
}

/// 제목과 현재 값을 함께 보여 주는 슬라이더
final class DemoSlider: UIStackView {
    var onChange: ((CGFloat) -> Void)?

    private let title: String
    private let format: String
    private let label = UILabel()
    private let slider = UISlider()

    var value: CGFloat {
        get { CGFloat(slider.value) }
        set {
            slider.value = Float(newValue)
            updateLabel()
        }
    }

    init(title: String, range: ClosedRange<Float>, value: CGFloat, format: String) {
        self.title = title
        self.format = format
        super.init(frame: .zero)
        axis = .vertical
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        slider.minimumValue = range.lowerBound
        slider.maximumValue = range.upperBound
        slider.accessibilityLabel = title
        addArrangedSubview(label)
        addArrangedSubview(slider)
        self.value = value
        slider.addAction(UIAction { [weak self] _ in
            guard let self else { return }

            self.updateLabel()
            self.onChange?(self.value)
        }, for: .valueChanged)
    }

    required init(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateLabel() {
        label.text = "\(title): \(String(format: format, value))"
    }
}

extension CGRect {
    /// 상태 문구에 쓰는 짧은 표현
    var demoText: String {
        String(format: "x %.0f  y %.0f  w %.0f  h %.0f", minX, minY, width, height)
    }
}
