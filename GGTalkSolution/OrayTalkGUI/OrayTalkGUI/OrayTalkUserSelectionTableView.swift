//
//  OrayTalkUserSelectionTableView.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/22.
//

import Foundation
import UIKit
import TalkBase
import SnapKit
@objc public protocol OrayTalkUserSelectionTableViewDelegate {
    @objc(userSelectedWithCount:) optional func userSelectedWithCount(userCount: UInt)
}
@objc public protocol OrayTalkUserSelectionTableViewCellDelegate {
    @objc(selectButtonTouchedForUser:selectFlag:)optional func selectButtonTouchedForUser(userId: String, selected: Bool)
}

@objc public class OrayTalkUserSelectionTableViewCell: UITableViewCell {
    @objc public private(set) var selectedUsersList: Array<String>?
    @objc public var delegate: OrayTalkUserSelectionTableViewCellDelegate?
    private var headImage: UIImageView = UIImageView()
    private var userNameLabel: UILabel = UILabel()
    private var selectButton: UIButton = UIButton(type: .custom)
    private var selectedStatus: Bool = false
    private var userOfCell: IOrayTalkUser?
    
    
    @objc(initWithStyle:reuseIdentifier:)public override init(style: CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.contentView.addSubview(headImage)
        headImage.layer.cornerRadius = 20
        headImage.layer.masksToBounds = true
        userNameLabel.textColor = .black
        userNameLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(userNameLabel)
        selectButton.addTarget(self, action: #selector(selectButtonTouched(_ :)), for: .touchUpInside)
        self.contentView.addSubview(selectButton)
        selectedStatus = false
    }
    @objc func selectButtonTouched(_ sender: UIButton) {
        selectedStatus = !selectedStatus
        if selectedStatus {
            selectButton.setBackgroundImage(UIImage(named: "frame_btn_selection"), for: .normal)
        }
        else {
            selectButton.setBackgroundImage(UIImage(named: "frame_btn"), for: .normal)
        }
        DispatchQueue.global(qos: .default).async {
            self.delegate?.selectButtonTouchedForUser?(userId: self.userOfCell!.ID, selected: self.selectedStatus)
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    @objc(setUser:selected:) public func setUser(user: IOrayTalkUser, selectedFlag: Bool) {
        userOfCell = user
        selectedStatus = selectedFlag
        headImage.image = GlobalResourceManager.getHeadImageByUser(user: userOfCell!)
        headImage.snp.remakeConstraints({maker in
            maker.left.equalTo(self.contentView.snp.left).offset(15)
            maker.height.width.equalTo(40)
            maker.centerY.equalTo(self.contentView.snp.centerY)
        })
        
        userNameLabel.text = userOfCell!.displayName
        userNameLabel.snp.remakeConstraints({maker in
            maker.left.equalTo(headImage.snp.right).offset(10)
            maker.centerY.equalTo(self.contentView.snp.centerY)
            maker.height.equalTo(15)
        })
        userNameLabel.preferredMaxLayoutWidth = 200
        if self.selectedStatus {
            selectButton.setBackgroundImage(UIImage(named: "frame_btn_selection"), for: .normal)
        } else {
            selectButton.setBackgroundImage(UIImage(named: "frame_btn"), for: .normal)
        }
        selectButton.snp.remakeConstraints({maker in
            maker.right.equalTo(self.contentView.snp.right).offset(-15)
            maker.centerY.equalTo(self.contentView.snp.centerY)
            maker.width.height.equalTo(24)
        })
    }
}

@objc public class OrayTalkUserSelectionTableView: UITableView, UITableViewDelegate, UITableViewDataSource, OrayTalkUserSelectionTableViewCellDelegate {
    
    @objc public private(set) var selectedUsersList: Array<String> = Array()
    private var sourceUserList: Array<String> = Array()
    @objc weak public var selectionTableViewDelegate: OrayTalkUserSelectionTableViewDelegate?
    private var localCache: BaseGlobalCache<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>?
    
    @objc public init(){
        super.init(frame: CGRect(), style: .plain)
        self.delegate = self
        self.dataSource = self
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.delegate = self
        self.dataSource = self
    }
    override public init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        self.delegate = self
        self.dataSource = self
    }
    
    @objc(initWithSourceUsers:withOrigionSelectedUsers:clientCache:) public func initWithSourceUsers(sourceUsers: Array<String>, originalSelectedUsers:Array<String>?, clientCache: BaseGlobalCache<NSObject & IOrayTalkUser, NSObject & IOrayTalkGroup, NSObject & IOrayTalkOrgItem>) {
        self.localCache = clientCache
        self.sourceUserList.append(contentsOf: sourceUsers)
        if originalSelectedUsers != nil {
            self.selectedUsersList.append(contentsOf: originalSelectedUsers!)
        }
        self.tableFooterView = UIView()
        self.separatorInset = UIEdgeInsets(top: 0, left: 65, bottom: 0, right: 0)
        self.allowsSelection = false
        self.reloadData()
    }
    
    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50.0
    }
    
    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.sourceUserList.count
    }
    
    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let OrayTalkUserSelectionTableViewCellIdentifier: String = "OrayTalkUserSelectionTableViewCellIdentifier"
        var cell: OrayTalkUserSelectionTableViewCell? = self.dequeueReusableCell(withIdentifier: OrayTalkUserSelectionTableViewCellIdentifier) as? OrayTalkUserSelectionTableViewCell
        if cell == nil {
            cell = OrayTalkUserSelectionTableViewCell(style: .default, reuseIdentifier: OrayTalkUserSelectionTableViewCellIdentifier)
            cell?.delegate = self
        }
        
        let userId: String = sourceUserList[indexPath.row]
        let selectedStatus: Bool = selectedUsersList.contains(where: {it in
            return it == userId
        })
        
        cell!.setUser(user: localCache!.getUserByID(userId), selectedFlag: selectedStatus)
        
        return cell!
    }
    
    @objc(selectButtonTouchedForUser:selectFlag:) public func selectButtonTouchedForUser(userId: String, selected: Bool) {
        if selected {
            self.selectedUsersList.append(userId)
        }
        else {
            self.selectedUsersList.removeAll(where: {it in
                return userId == it
            })
        }
        self.selectionTableViewDelegate?.userSelectedWithCount?(userCount: UInt(self.selectedUsersList.count))
    }
}
