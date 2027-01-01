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
        let make: () -> UIViewController
    }

    private let demos: [Demo] = [
        Demo(title: "제약 값 / 기본값", subtitle: "leading, width, centerX …, resetValue", make: { ValueDemoController() }),
        Demo(title: "make() 앵커", subtitle: "edge, center, 이웃 뷰, baseline, relation", make: { AnchorDemoController() }),
        Demo(title: "비율", subtitle: "heightRatio, widthRatio", make: { RatioDemoController() }),
        Demo(title: "Gone", subtitle: "gone, goneRemove, GoneType", make: { GoneDemoController() }),
        Demo(title: "우선순위", subtitle: "priority()", make: { PriorityDemoController() }),
        Demo(title: "서브뷰 배치", subtitle: "addSubViewAutoLayout", make: { SubviewDemoController() }),
        Demo(title: "제약 제거", subtitle: "removeConstraint, removeAllConstraints", make: { RemoveDemoController() }),
        Demo(title: "Safe Area", subtitle: "addSubViewSafeArea, addSubWindowControlGuide", make: { SafeAreaDemoController() })
    ]

    override func viewDidLoad() {
        super.viewDidLoad()

        self.tableView.register(UITableViewCell.self, forCellReuseIdentifier: "UITableViewCell")
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return demos.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UITableViewCell", for: indexPath)
        let demo = demos[indexPath.row]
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

        let demo = demos[indexPath.row]
        let controller = demo.make()
        controller.title = demo.title
        self.navigationController?.pushViewController(controller, animated: true)
    }
}
