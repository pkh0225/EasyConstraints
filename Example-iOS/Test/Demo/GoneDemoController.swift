import UIKit
import EasyConstraints

/// GoneType별 접기 / 펼치기
final class GoneDemoController: DemoViewController {
    private static let types: [(name: String, type: GoneType)] = [
        ("all", .all), ("size", .size), ("padding", .padding),
        ("width", .width), ("height", .height), ("leading", .leading), ("top", .top),
        ("widthLeading", .widthLeading), ("widthTrailing", .widthTrailing), ("widthPadding", .widthPadding),
        ("heightTop", .heightTop), ("heightBottom", .heightBottom), ("heightPadding", .heightPadding)
    ]

    private var selected = GoneDemoController.types[0]
    private var hasFixedSize = true
    private var target = UILabel()
    private var right = UILabel()
    private var below = UILabel()
    private let typeButton = UIButton(configuration: .gray())

    override var statusText: String {
        """
        isHidden \(target.isHidden)
        대상   \(target.frame.demoText)
        오른쪽 \(right.frame.demoText)
        아래   \(below.frame.demoText)
        """
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        rebuild()

        setupTypeButton()
        addControl(typeButton)
        addButtons([
            ("gone", { [weak self] in
                guard let self else { return }

                self.target.ec.gone(self.selected.type)
            }),
            ("goneRemove", { [weak self] in
                guard let self else { return }

                self.target.ec.goneRemove(self.selected.type)
            })
        ])
        addButtons([
            ("gone = true", { [weak self] in self?.target.ec.gone = true }),
            ("gone = false", { [weak self] in self?.target.ec.gone = false })
        ])
        addButtons([
            ("goneWidth", { [weak self] in self?.target.ec.goneWidth = true }),
            ("goneHeight", { [weak self] in self?.target.ec.goneHeight = true })
        ])
        addSwitch("크기 제약 사용 (끄면 글자 크기를 따름)", isOn: true) { [weak self] isOn in
            self?.hasFixedSize = isOn
            self?.rebuild()
        }
        addButtons([("처음 상태로", { [weak self] in self?.rebuild() })])
        addNote("""
        접힌 공간만큼 오른쪽과 아래 상자가 따라옵니다.
        여러 타입을 섞어 눌렀다면 '처음 상태로'를 누르세요.
        """)
    }

    private func setupTypeButton() {
        let actions = Self.types.map { item in
            UIAction(title: item.name, state: item.name == selected.name ? .on : .off) { [weak self] _ in
                self?.selected = item
                self?.setupTypeButton()
            }
        }
        typeButton.configuration?.title = "GoneType: .\(selected.name)"
        typeButton.menu = UIMenu(children: actions)
        typeButton.showsMenuAsPrimaryAction = true
    }

    private func rebuild() {
        clearCanvas()
        target = makeBox("대상", color: .systemRed)
        right = makeBox("오른쪽", color: .systemGreen)
        below = makeBox("아래", color: .systemOrange)
        [target, right, below].forEach { canvas.addSubview($0) }

        let make = target.ec.make()
            .leading(canvas.leadingAnchor, 30)
            .top(canvas.topAnchor, 30)
        if hasFixedSize {
            make.width(100).height(80)
        }
        right.ec.make()
            .leading(target.trailingAnchor, 10)
            .top(canvas.topAnchor, 30)
            .width(80)
            .height(60)
        below.ec.make()
            .leading(canvas.leadingAnchor, 30)
            .top(target.bottomAnchor, 10)
            .width(100)
            .height(40)
    }
}
