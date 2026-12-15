//
//  GroupRATreeViewCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/8.
//

import Foundation
import UIKit
import RATreeView
import TalkBase
import SnapKit
@objc public class GroupRATreeViewCell: UITableViewCell {
    @objc @IBOutlet weak public var groupImage: UIImageView!
    @objc @IBOutlet weak public var groupName: UILabel!
    @objc @IBOutlet weak public var groupInfo: UILabel!
    
    @objc(treeViewCellWith:withIdentifier:) public static func treeViewCellWith(treeVieiw: RATreeView, identifier: String) -> GroupRATreeViewCell? {
        var cell: GroupRATreeViewCell? = treeVieiw .dequeueReusableCell(withIdentifier: identifier) as? GroupRATreeViewCell
        if cell == nil {
            let frameworkBundle: Bundle = Bundle(for: Self.self)
            cell = frameworkBundle.loadNibNamed("GroupRATreeViewCell", owner: self, options: nil)?.first as? GroupRATreeViewCell
        }
        
        cell?.groupName.lineBreakMode = .byWordWrapping// | .byTruncatingTail
        cell?.groupName.numberOfLines = 1
        cell?.groupName.font = UIFont.systemFont(ofSize: 14)
        cell?.groupInfo.lineBreakMode = .byWordWrapping;
        cell?.groupInfo.numberOfLines = 1;
        cell?.groupInfo.font = UIFont.systemFont(ofSize: 12)
        cell?.groupInfo.textColor = UIColor.gray
        
        return cell
    }
    
    override public func awakeFromNib() {
        super.awakeFromNib()
        self.selectionStyle = .none
    }
    
    @objc(setCellByItem:) public func setCellByItem(item: ChatListSubItem) {
        self.groupImage.image = item.headImage
        self.groupImage.layer.masksToBounds = true
        self.groupImage.layer.cornerRadius = 20
        
        self.groupImage.snp.remakeConstraints({maker in
            maker.width.height.equalTo(40)
            maker.centerY.equalTo(self.snp.centerY)
            maker.leading.equalTo(10)
        })
        
        self.groupName.text = item.displayName
        self.groupName.snp.remakeConstraints({maker in
            maker.leading.equalTo(self.groupImage.snp.trailing).offset(10)
            maker.trailing.equalTo(5)
            maker.top.equalTo(10)
        })
        self.groupInfo.text = item.personalMsg
        self.groupInfo.snp.remakeConstraints({maker in
            maker.leading.equalTo(self.groupImage.snp.trailing).offset(10)
            maker.trailing.equalTo(5)
            maker.bottom.equalTo(-10)
        })
    }
}



