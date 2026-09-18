//
//  MakeLayoutController.swift
//  EasyConstraintTest
//
//  Created by 박길호(파트너) - 서비스개발담당App개발팀 on 11/4/24.
//  Copyright © 2024 pkh. All rights reserved.
//

import UIKit
import EasyConstraints

class MakeLayoutController: UIViewController {
    lazy var safeView: UIView = {
        let v = UIView()
        v.backgroundColor = .lightGray
        return v
    }()

    lazy var bodyView: DeinitTestView = {
        let v = DeinitTestView()
        v.backgroundColor = .gray

        return v
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .white
        addNavigationButtons()

        self.view.addSubViewSafeArea(subView: safeView)
        self.safeView.addSubViewAutoLayout(bodyView, edgeInsets: UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10))


        testEqually()
//        testNonEqually()
    }

    func addNavigationButtons() {
        if #available (iOS 13.0, *) {
            // 이미지 버튼 추가
            let image = UIImage(systemName: "equal.circle") // SF Symbols 이미지
            let firstButton = UIBarButtonItem(image: image,
                                              style: .plain,
                                              target: self,
                                              action: #selector(firstButtonTapped(_:)))

            // 두 번째 이미지 버튼
            let image2 = UIImage(systemName: "automatic.brakesignal")
            let secondButton = UIBarButtonItem(image: image2,
                                               style: .plain,
                                               target: self,
                                               action: #selector(secondButtonTapped(_:)))

            // 비율(heightRatio / widthRatio) 샘플
            let image3 = UIImage(systemName: "aspectratio")
            let thirdButton = UIBarButtonItem(image: image3,
                                              style: .plain,
                                              target: self,
                                              action: #selector(thirdButtonTapped(_:)))

            // 버튼 배열 추가
            self.navigationItem.rightBarButtonItems = [firstButton, secondButton, thirdButton]
        }

    }

    @objc func firstButtonTapped(_ sender: UIBarButtonItem) {
        bodyView.subviews.forEach { $0.removeFromSuperview() }
        testEqually()
    }

    @objc func secondButtonTapped(_ sender: UIBarButtonItem) {
        bodyView.subviews.forEach { $0.removeFromSuperview() }
        testAutoSize()
    }

    @objc func thirdButtonTapped(_ sender: UIBarButtonItem) {
        bodyView.subviews.forEach { $0.removeFromSuperview() }
        testRatio()
    }

    func testEqually() {
        var hViews: [UIView] = []
        for _ in 0..<5 {
            let horizontal = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            horizontal.backgroundColor = #colorLiteral(red: 0, green: 0.6771108508, blue: 0.3271353841, alpha: 1)
            horizontal.layer.borderColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1).cgColor
            horizontal.layer.borderWidth = 3
            hViews.append(horizontal)

            var hSubViews: [UIView] = []
            for _ in 0..<5 {
                let view = UIView(frame: CGRect(x: 20, y: 20, width: 50, height: 50))
                view.backgroundColor = randomColor()
                view.layer.borderColor = #colorLiteral(red: 0.5725490451, green: 0, blue: 0.2313725501, alpha: 1).cgColor
                view.layer.borderWidth = 1
                view.layer.cornerRadius = 10
                view.layer.masksToBounds = true
                view.translatesAutoresizingMaskIntoConstraints = false
                hSubViews.append(view)
            }
            horizontal.addSubViewAutoLayout(
                subviews: hSubViews,
                addType: .horizontal,
                equally: true,
                edgeInsets: UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10),
                itemSpacing: 5
            )

        }

        bodyView.addSubViewAutoLayout(
            subviews: hViews,
            addType: .vertical,
            equally: true,
            edgeInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            itemSpacing: 20
        )
    }

    func testAutoSize() {
        let autoSizeView = UIView()
        autoSizeView.translatesAutoresizingMaskIntoConstraints = false
        autoSizeView.backgroundColor = .red
        autoSizeView.added(to: bodyView)
            .ec.make()
            .leading(bodyView.leadingAnchor, 10)
            .top(bodyView.topAnchor, 10)
//            .trailing(bodyView.trailingAnchor, -10)
//            .width(100)
//            .height(100)

        var hViews: [UIView] = []
        for _ in 0..<5 {
            let horizontal = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            horizontal.backgroundColor = #colorLiteral(red: 0, green: 0.6771108508, blue: 0.3271353841, alpha: 1)
            horizontal.layer.borderColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1).cgColor
            horizontal.layer.borderWidth = 3
            hViews.append(horizontal)

            var hSubViews: [UIView] = []
            for _ in 0..<5 {
                let view = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
                view.backgroundColor = randomColor()
                view.layer.borderColor = #colorLiteral(red: 0.5725490451, green: 0, blue: 0.2313725501, alpha: 1).cgColor
                view.layer.borderWidth = 1
                view.layer.cornerRadius = 10
                view.layer.masksToBounds = true

                view.ec.make()
                    .width(view.frame.width)
                    .height(view.frame.height)

                hSubViews.append(view)
            }

            horizontal.addSubViewAutoLayout(
                subviews: hSubViews,
                addType: .horizontal,
                equally: false,
                edgeInsets: UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10),
                itemSpacing: 5
            )

        }


        autoSizeView.addSubViewAutoLayout(
            subviews: hViews,
            addType: .vertical,
            equally: false,
            edgeInsets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20),
            itemSpacing: 20
        )

        let sizeCheckerView = UIView(frame: CGRect(x: 10, y: 500, width: 50, height: 50))
        sizeCheckerView.backgroundColor = .green
        sizeCheckerView.isUserInteractionEnabled = true // 사용자 인터랙션 활성화

        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        sizeCheckerView.addGestureRecognizer(panGesture)
        self.bodyView.addSubview(sizeCheckerView)
    }

    /// heightRatio / widthRatio 샘플
    /// - heightRatio: height = width × m (예: 100×150 → 1.5)
    /// - widthRatio: width = height × m
    /// - 버튼으로 비율 변경 / 0(접기) 테스트
    func testRatio() {
        let titleLabel = UILabel()
        titleLabel.text = "heightRatio / widthRatio"
        titleLabel.font = .boldSystemFont(ofSize: 16)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // height = width × 1.5 (100 : 150)
        let heightRatioView = UIView()
        heightRatioView.backgroundColor = #colorLiteral(red: 0.2392156869, green: 0.6745098233, blue: 0.9686274529, alpha: 1)
        heightRatioView.layer.cornerRadius = 8
        heightRatioView.translatesAutoresizingMaskIntoConstraints = false

        let heightRatioLabel = UILabel()
        heightRatioLabel.text = "heightRatio\n1.5"
        heightRatioLabel.numberOfLines = 2
        heightRatioLabel.textAlignment = .center
        heightRatioLabel.textColor = .white
        heightRatioLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        heightRatioView.addSubview(heightRatioLabel)
        heightRatioLabel.ec.make()
            .centerX(heightRatioView.centerXAnchor)
            .centerY(heightRatioView.centerYAnchor)

        // width = height × (100/150)
        let widthRatioView = UIView()
        widthRatioView.backgroundColor = #colorLiteral(red: 0.4666666687, green: 0.7647058964, blue: 0.2666666806, alpha: 1)
        widthRatioView.layer.cornerRadius = 8
        widthRatioView.translatesAutoresizingMaskIntoConstraints = false

        let widthRatioLabel = UILabel()
        widthRatioLabel.text = "widthRatio\n100/150"
        widthRatioLabel.numberOfLines = 2
        widthRatioLabel.textAlignment = .center
        widthRatioLabel.textColor = .white
        widthRatioLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        widthRatioView.addSubview(widthRatioLabel)
        widthRatioLabel.ec.make()
            .centerX(widthRatioView.centerXAnchor)
            .centerY(widthRatioView.centerYAnchor)

        let buttonStack = UIStackView()
        buttonStack.axis = .horizontal
        buttonStack.spacing = 8
        buttonStack.distribution = .fillEqually
        buttonStack.translatesAutoresizingMaskIntoConstraints = false

        let changeButton = UIButton(type: .system)
        changeButton.setTitle("비율 변경", for: .normal)
        changeButton.backgroundColor = .systemGray5
        changeButton.layer.cornerRadius = 8
        changeButton.addAction(UIAction { [weak heightRatioView, weak widthRatioView, weak heightRatioLabel, weak widthRatioLabel] _ in
            guard let heightRatioView, let widthRatioView else { return }
            // 1.5 ↔ 0.5 토글
            let nextHeightRatio: CGFloat = abs(heightRatioView.ec.heightRatio - 1.5) < 0.01 ? 0.5 : 1.5
            heightRatioView.ec.heightRatio = nextHeightRatio
            heightRatioLabel?.text = "heightRatio\n\(nextHeightRatio)"

            let nextWidthRatio: CGFloat = abs(widthRatioView.ec.widthRatio - (100.0 / 150.0)) < 0.01
                ? (150.0 / 100.0)
                : (100.0 / 150.0)
            widthRatioView.ec.widthRatio = nextWidthRatio
            widthRatioLabel?.text = String(format: "widthRatio\n%.2f", nextWidthRatio)

            UIView.animate(withDuration: 0.25) {
                self.bodyView.layoutIfNeeded()
            }
        }, for: .touchUpInside)

        let zeroButton = UIButton(type: .system)
        zeroButton.setTitle("0으로 접기", for: .normal)
        zeroButton.backgroundColor = .systemGray5
        zeroButton.layer.cornerRadius = 8
        zeroButton.addAction(UIAction { [weak heightRatioView, weak widthRatioView, weak heightRatioLabel, weak widthRatioLabel] _ in
            guard let heightRatioView, let widthRatioView else { return }
            heightRatioView.ec.heightRatio = 0
            widthRatioView.ec.widthRatio = 0
            heightRatioLabel?.text = "heightRatio\n0"
            widthRatioLabel?.text = "widthRatio\n0"
            UIView.animate(withDuration: 0.25) {
                self.bodyView.layoutIfNeeded()
            }
        }, for: .touchUpInside)

        let restoreButton = UIButton(type: .system)
        restoreButton.setTitle("복원", for: .normal)
        restoreButton.backgroundColor = .systemGray5
        restoreButton.layer.cornerRadius = 8
        restoreButton.addAction(UIAction { [weak heightRatioView, weak widthRatioView, weak heightRatioLabel, weak widthRatioLabel] _ in
            guard let heightRatioView, let widthRatioView else { return }
            heightRatioView.ec.heightRatio = 1.5
            widthRatioView.ec.widthRatio = 100.0 / 150.0
            heightRatioLabel?.text = "heightRatio\n1.5"
            widthRatioLabel?.text = "widthRatio\n100/150"
            UIView.animate(withDuration: 0.25) {
                self.bodyView.layoutIfNeeded()
            }
        }, for: .touchUpInside)

        buttonStack.addArrangedSubview(changeButton)
        buttonStack.addArrangedSubview(zeroButton)
        buttonStack.addArrangedSubview(restoreButton)

        bodyView.addSubview(titleLabel)
        bodyView.addSubview(heightRatioView)
        bodyView.addSubview(widthRatioView)
        bodyView.addSubview(buttonStack)

        titleLabel.ec.make()
            .top(bodyView.topAnchor, 16)
            .leading(bodyView.leadingAnchor, 16)
            .trailing(bodyView.trailingAnchor, -16)

        // 너비 고정 후 heightRatio로 높이 결정
        heightRatioView.ec.make()
            .top(titleLabel.bottomAnchor, 24)
            .leading(bodyView.leadingAnchor, 16)
            .width(120)
            .heightRatio(1.5)

        // 높이 고정 후 widthRatio로 너비 결정
        widthRatioView.ec.make()
            .top(heightRatioView.bottomAnchor, 24)
            .leading(bodyView.leadingAnchor, 16)
            .height(120)
            .widthRatio(100.0 / 150.0)

        buttonStack.ec.make()
            .top(widthRatioView.bottomAnchor, 24)
            .leading(bodyView.leadingAnchor, 16)
            .trailing(bodyView.trailingAnchor, -16)
            .height(44)
    }

    // UIPanGestureRecognizer 이벤트 핸들러
    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let draggedView = gesture.view else { return }

        // 드래그된 위치 계산
        let translation = gesture.translation(in: self.view)

        // 뷰의 중심점을 이동
        draggedView.center = CGPoint(
            x: draggedView.center.x + translation.x,
            y: draggedView.center.y + translation.y
        )

        // 제스처의 translation을 초기화 (누적 이동을 방지)
        gesture.setTranslation(.zero, in: self.view)
    }
}

class DeinitTestView: UIView {
    deinit {
        print("\(String(describing: type(of: self))) \(#function)")
    }
}
