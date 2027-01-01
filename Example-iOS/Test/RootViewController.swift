//
//  RootViewController.swift
//  EasyConstraintTest
//
//  Created by 박길호(파트너) - 서비스개발담당App개발팀 on 2022/10/31.
//  Copyright © 2022 pkh. All rights reserved.
//

import UIKit

class RootViewController: UITableViewController {

    private struct Demo {
        let title: String
        let subtitle: String
        let make: () -> UIViewController?
    }

    private struct Section {
        let title: String
        let demos: [Demo]
    }

    private let sections: [Section] = [
        Section(title: "기능별 테스트", demos: [
            Demo(title: "제약 값 / 기본값", subtitle: "leading, width, centerX …, resetValue", make: { ValueDemoController() }),
            Demo(title: "make() 앵커", subtitle: "edge, center, 이웃 뷰, baseline, relation", make: { AnchorDemoController() }),
            Demo(title: "비율", subtitle: "heightRatio, widthRatio", make: { RatioDemoController() }),
            Demo(title: "Gone", subtitle: "gone, goneRemove, GoneType", make: { GoneDemoController() }),
            Demo(title: "우선순위", subtitle: "priority()", make: { PriorityDemoController() }),
            Demo(title: "서브뷰 배치", subtitle: "addSubViewAutoLayout", make: { SubviewDemoController() }),
            Demo(title: "제약 제거", subtitle: "removeConstraint, removeAllConstraints", make: { RemoveDemoController() }),
            Demo(title: "Safe Area", subtitle: "addSubViewSafeArea, addSubWindowControlGuide", make: { SafeAreaDemoController() })
        ]),
        Section(title: "기존 예제", demos: [
            Demo(title: "Constraints Test", subtitle: "Storyboard 제약 변경", make: {
                UIStoryboard(name: "Main", bundle: .main).instantiateViewController(withIdentifier: "AutoLayoutController")
            }),
            Demo(title: "makeLayout Test", subtitle: "코드 레이아웃", make: { MakeLayoutController() })
        ])
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        self.tableView.register(UITableViewCell.self, forCellReuseIdentifier: "UITableViewCell")
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sections[section].title
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].demos.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UITableViewCell", for: indexPath)
        let demo = sections[indexPath.section].demos[indexPath.row]
        var content = UIListContentConfiguration.subtitleCell()
        content.text = demo.title
        content.secondaryText = demo.subtitle
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // 전환 중 연속 탭으로 화면이 두 번 열리는 것을 막는다.
        guard navigationController?.topViewController === self else { return }

        let demo = sections[indexPath.section].demos[indexPath.row]
        guard let controller = demo.make() else { return }

        controller.title = demo.title
        self.navigationController?.pushViewController(controller, animated: true)
    }
}

func randomColor() -> UIColor {
    let red = CGFloat.random(in: 0...1)
    let green = CGFloat.random(in: 0...1)
    let blue = CGFloat.random(in: 0...1)

    return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
}
