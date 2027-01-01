import UIKit
import EasyConstraints

/// 제약 값 읽기 / 쓰기, 기본값, resetValue
final class ValueDemoController: DemoViewController {
    private enum Mode: Int {
        case start, end, center
    }

    private var mode = Mode.start
    private var box = UILabel()
    private var sliders: [DemoSlider] = []

    override var statusText: String {
        let ec = box.ec
        let position: String
        switch mode {
        case .start:
            position = "leading \(ec.leading) (기본 \(ec.leadingDefault))\ntop \(ec.top) (기본 \(ec.topDefault))"
        case .end:
            position = "trailing \(ec.trailing) (기본 \(ec.trailingDefault))\nbottom \(ec.bottom) (기본 \(ec.bottomDefault))"
        case .center:
            position = "centerX \(ec.centerX) (기본 \(ec.centerXDefault))\ncenterY \(ec.centerY) (기본 \(ec.centerYDefault))"
        }
        return """
        \(position)
        width \(ec.width) (기본 \(ec.widthDefault))
        height \(ec.height) (기본 \(ec.heightDefault))
        isLeading \(ec.isLeading)  isTrailing \(ec.isTrailing)  isCenterX \(ec.isCenterX)
        \(box.frame.demoText)
        """
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        rebuild()

        addSegment(["leading/top", "trailing/bottom", "center"]) { [weak self] index in
            guard let self, let mode = Mode(rawValue: index) else { return }

            self.mode = mode
            self.rebuild()
            self.syncSliders()
        }
        sliders = [
            addSlider("가로 위치", range: 0...120, value: 20) { [weak self] value in
                guard let self else { return }

                switch self.mode {
                case .start: self.box.ec.leading = value
                case .end: self.box.ec.trailing = value
                case .center: self.box.ec.centerX = value
                }
            },
            addSlider("세로 위치", range: 0...120, value: 20) { [weak self] value in
                guard let self else { return }

                switch self.mode {
                case .start: self.box.ec.top = value
                case .end: self.box.ec.bottom = value
                case .center: self.box.ec.centerY = value
                }
            },
            addSlider("width", range: 20...200, value: 100) { [weak self] value in
                self?.box.ec.width = value
            },
            addSlider("height", range: 20...200, value: 80) { [weak self] value in
                self?.box.ec.height = value
            }
        ]
        addButtons([
            ("체이닝으로 변경", { [weak self] in
                guard let self else { return }

                switch self.mode {
                case .start: self.box.ec.leading(60).top(40).width(140).height(60)
                case .end: self.box.ec.trailing(60).bottom(40).width(140).height(60)
                case .center: self.box.ec.centerX(60).centerY(40).width(140).height(60)
                }
                self.syncSliders()
            }),
            ("resetValue", { [weak self] in
                guard let self else { return }

                switch self.mode {
                case .start: self.box.ec.resetValue(.leading, .top, .width, .height)
                case .end: self.box.ec.resetValue(.trailing, .bottom, .width, .height)
                case .center: self.box.ec.resetValue(.centerX, .centerY, .width, .height)
                }
                self.syncSliders()
            })
        ])
        addNote("의도된 동작: make()로 만든 trailing/bottom은 기본값이 음수라 resetValue를 누르면 setter가 부호를 바꿔 상자가 영역 밖으로 나갑니다.")
    }

    private func rebuild() {
        clearCanvas()
        box = makeBox("box", color: .systemBlue)
        let make = box.added(to: canvas).ec.make().width(100).height(80)
        switch mode {
        case .start: make.leading(canvas.leadingAnchor, 20).top(canvas.topAnchor, 20)
        case .end: make.trailing(canvas.trailingAnchor, -20).bottom(canvas.bottomAnchor, -20)
        case .center: make.centerX(canvas.centerXAnchor).centerY(canvas.centerYAnchor)
        }
    }

    private func syncSliders() {
        let ec = box.ec
        let values: [CGFloat]
        switch mode {
        case .start: values = [ec.leading, ec.top, ec.width, ec.height]
        case .end: values = [abs(ec.trailing), abs(ec.bottom), ec.width, ec.height]
        case .center: values = [ec.centerX, ec.centerY, ec.width, ec.height]
        }
        zip(sliders, values).forEach { $0.value = $1 }
    }
}
