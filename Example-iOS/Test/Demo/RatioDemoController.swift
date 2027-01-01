import UIKit
import EasyConstraints

/// heightRatio / widthRatio
final class RatioDemoController: DemoViewController {
    private var isHeightRatio = true
    private var box = UILabel()
    private var ratioSlider: DemoSlider?
    private var baseSlider: DemoSlider?

    override var statusText: String {
        String(format: "heightRatio %.2f\nwidthRatio %.2f\n", box.ec.heightRatio, box.ec.widthRatio) + box.frame.demoText
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        rebuild()

        addSegment(["heightRatio", "widthRatio"]) { [weak self] index in
            guard let self else { return }

            self.isHeightRatio = index == 0
            self.rebuild()
            self.ratioSlider?.value = 1
            self.baseSlider?.value = 100
        }
        ratioSlider = addSlider("비율", range: 0...2, value: 1, format: "%.2f") { [weak self] value in
            self?.setRatio(value)
        }
        baseSlider = addSlider("기준 변 길이", range: 40...140, value: 100) { [weak self] value in
            guard let self else { return }

            if self.isHeightRatio {
                self.box.ec.width = value
            }
            else {
                self.box.ec.height = value
            }
        }
        addButtons([
            ("0으로 접기", { [weak self] in
                self?.setRatio(0)
                self?.ratioSlider?.value = 0
            }),
            ("1.5로 펼치기", { [weak self] in
                self?.setRatio(1.5)
                self?.ratioSlider?.value = 1.5
            })
        ])
        addNote("heightRatio는 너비를, widthRatio는 높이를 기준으로 나머지 한 변을 정합니다.")
    }

    private func setRatio(_ value: CGFloat) {
        if isHeightRatio {
            box.ec.heightRatio = value
        }
        else {
            box.ec.widthRatio = value
        }
    }

    private func rebuild() {
        clearCanvas()
        box = makeBox("ratio", color: isHeightRatio ? .systemBlue : .systemGreen)
        let make = box.added(to: canvas).ec.make()
            .leading(canvas.leadingAnchor, 20)
            .top(canvas.topAnchor, 20)
        if isHeightRatio {
            make.width(100).heightRatio(1)
        }
        else {
            make.height(100).widthRatio(1)
        }
    }
}
