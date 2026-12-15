//
//  UserInfoCellForGroup.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/1.
//

import Foundation
import UIKit
import TalkBase
import SnapKit
@objc public protocol UserInfoCellForGroupDelegate {
    @objc(cellToCheckedStatusChanged:status:) optional func cellToCheckedStatusChanged(userId: String, status: Bool)
}

@objc public class UserInfoCellForGroup: UITableViewCell {
    private var userInfo: IOrayTalkUser?
    private var checkedStatus: Bool = false
    private var headImg: UIImageView?
    private var nameLabel: UILabel?
    private var accountLabel: UILabel?
    @objc public var checkBox: UIButton?
    @objc public var showCheckBox: Bool = false
    @objc public weak var delegate: UserInfoCellForGroupDelegate?
    
    @objc public func disableCheckBox() {
        self.checkBox?.isEnabled = false
    }
    
    @objc public func enableCheckBox() {
        self.checkBox?.isEnabled = true
    }
    @objc(setUser:isSelected:) public func setUserId(user: IOrayTalkUser, selected: Bool) {
        self.checkedStatus = selected
        userInfo = user
        if self.checkBox == nil {
            self.checkBox = UIButton()
        }
        
        self.contentView.addSubview(self.checkBox!)
        self.checkBox!.snp.remakeConstraints({maker in
            maker.left.equalTo(self.contentView.snp.left).offset(5)
            if self.showCheckBox {
                maker.height.width.equalTo(20)
            }
            else {
                maker.height.width.equalTo(0)
            }
            maker.centerY.equalTo(self.contentView)
        })
        if selected {
            self.checkBox?.setBackgroundImage(UIImage(named: "checkbox_checked"), for: .normal)
        }
        else {
            self.checkBox?.setBackgroundImage(UIImage(named: "checkbox_unchecked"), for: .normal)
        }
        self.checkBox?.addTarget(self, action: #selector(checkboxTouched(_:)), for: .touchUpInside)
        
        if headImg == nil {
            headImg = UIImageView()
        }
        headImg?.image = GlobalResourceManager.getHeadImageByUnit(unit: self.userInfo!)
        headImg?.layer.cornerRadius = 20
        headImg?.layer.masksToBounds = true
        self.contentView.addSubview(headImg!)
        self.headImg!.snp.remakeConstraints({maker in
            if self.showCheckBox {
                maker.left.equalTo(checkBox!.snp.right).offset(10)
            }
            else {
                maker.left.equalTo(self.contentView.snp.left).offset(5)
            }
            maker.height.width.equalTo(40)
            maker.centerY.equalTo(self.contentView)
        })
        if nameLabel == nil {
            nameLabel = UILabel()
        }
        nameLabel?.text = userInfo?.name
        nameLabel?.textColor = UIColor.gray
        nameLabel?.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(nameLabel!)
        nameLabel!.snp.remakeConstraints({maker in
            maker.left.equalTo(headImg!.snp.right).offset(10)
            maker.height.equalTo(20)
            maker.right.equalTo(self.contentView.snp.right)
            maker.top.equalTo(self.contentView).offset(5)
        })
        if accountLabel == nil {
            accountLabel = UILabel()
        }
        accountLabel?.text = userInfo?.ID
        accountLabel?.textColor = UIColor.gray
        accountLabel?.font = UIFont.systemFont(ofSize: 13)
        self.contentView.addSubview(accountLabel!)
        accountLabel!.snp.remakeConstraints({maker in
            maker.left.equalTo(nameLabel!)
            maker.height.equalTo(20)
            maker.top.equalTo(nameLabel!.snp.bottom).offset(5)
            maker.right.equalTo(self.contentView.snp.right)
        })
    }
    
    @objc private func checkboxTouched(_ sender: UIButton) {
        self.checkedStatus = !self.checkedStatus
        if checkedStatus {
            self.checkBox?.setBackgroundImage(UIImage(named: "checkbox_checked"), for: .normal)
        }
        else {
            self.checkBox?.setBackgroundImage(UIImage(named: "checkbox_unchecked"), for: .normal)
        }
        self.delegate?.cellToCheckedStatusChanged?(userId: userInfo!.ID, status: checkedStatus)
    }
    
    @objc(dequeueFromTableView:identifier:) public static func dequeueFromTableView(tableView: UITableView, identifier: String) -> UserInfoCellForGroup? {
        var cell: UserInfoCellForGroup? = tableView.dequeueReusableCell(withIdentifier: identifier) as? UserInfoCellForGroup
        
        if cell == nil {
            cell = UserInfoCellForGroup(style: .default, reuseIdentifier: identifier)
            cell!.checkedStatus = false
        }
        return cell
    }
}


