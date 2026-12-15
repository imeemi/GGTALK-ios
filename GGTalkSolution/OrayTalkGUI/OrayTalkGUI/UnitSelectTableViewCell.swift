//
//  UnitSelectTableViewCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/22.
//

import Foundation
import UIKit
import TalkBase
@objc public protocol UnitSelectTableViewCellDelegate {
    @objc(selectChangedToValue:withModel:) func selectChangedToValue(selectValue: Bool, unitModel: IOrayTalkUnit)
}

@objc public class UnitSelectTableViewCell: UITableViewCell {
    @objc public private(set) var unitModel: IOrayTalkUnit?
    
    @objc public weak var delegate: UnitSelectTableViewCellDelegate?
    private var headImageView: UIImageView?
    private var unitName: UILabel?
    private var selectedButton: UIButton?
    private var selectStatus: Bool = false
    
    @objc(setModel:canSelect:)public func setModel(model: IOrayTalkUnit, selectFlag: Bool) {
        selectStatus = false
        unitModel = model
        selectedButton = UIButton(type: .custom)
        self.contentView.addSubview(self.selectedButton!)
        self.selectedButton!.addTarget(self, action: #selector(selectedButtonTouched(_:)), for: .touchUpInside)
        self.selectedButton!.setBackgroundImage(UIImage(named: "checkbox_unchecked"), for: .normal)
        self.selectedButton!.snp.remakeConstraints({maker in
            maker.left.equalTo(self.contentView.snp.left).offset(5)
            if selectFlag {
                maker.width.height.equalTo(20)
            } else {
                maker.width.height.equalTo(0)
            }
            maker.centerY.equalTo(self.contentView.snp.centerY)
        })
        self.headImageView = UIImageView()
        let headImage: UIImage? = GlobalResourceManager.getHeadImageByUnit(unit: unitModel!)
        headImageView?.image = headImage
        self.contentView.addSubview(headImageView!)
        
        self.headImageView!.snp.remakeConstraints({maker in
            maker.width.height.equalTo(50)
            maker.left.equalTo(selectedButton!.snp.right).offset(selectFlag ? 10 : 0)
            maker.centerY.equalTo(self.contentView.snp.centerY)
        })
        headImageView?.layer.cornerRadius = 25
        headImageView?.layer.masksToBounds = true
        
        unitName = UILabel()
        self.contentView.addSubview(unitName!)
        unitName?.text = unitModel?.name
        unitName?.font = UIFont.systemFont(ofSize: 14)
        unitName?.numberOfLines = 1
        unitName!.snp.remakeConstraints({maker in
            maker.left.equalTo(headImageView!.snp.right).offset(5)
            maker.right.equalTo(self.contentView.snp.right).offset(-5)
            maker.height.equalTo(14)
            maker.centerY.equalTo(self.contentView.snp.centerY)
        })
    }
    
    @objc func selectedButtonTouched(_ sender: UIButton) {
        self.selectStatus = !self.selectStatus
        if selectStatus {
            self.selectedButton!.setBackgroundImage(UIImage(named: "checkbox_checked"), for: .normal)
        } else {
            self.selectedButton!.setBackgroundImage(UIImage(named: "checkbox_unchecked"), for: .normal)
        }
        self.delegate?.selectChangedToValue(selectValue: selectStatus, unitModel: unitModel!)
    }
}
