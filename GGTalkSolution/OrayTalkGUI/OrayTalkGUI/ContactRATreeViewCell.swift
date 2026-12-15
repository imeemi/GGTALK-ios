//
//  ContactRATreeViewCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/13.
//

import Foundation
import UIKit
import SnapKit
import TalkBase
import RATreeView
@objc public protocol OrayTalkRATreeViewCellDelegate {
    @objc optional func headImageOnTouchedWithItem(it: ChatListSubItem?)
}
@objc public class ContactRATreeViewCell: UITableViewCell {
    @objc @IBOutlet weak public var unitName: UILabel!
    @objc @IBOutlet weak public var headerImageButton: UIButton!
    @objc @IBOutlet weak public var unitComments: UILabel!
    @objc public var itemValue: ChatListSubItem?
    @objc public weak var delegate: OrayTalkRATreeViewCellDelegate?
    
    @objc public static var currentUser: IOrayTalkUser?
    
    @objc(treeViewCellWith:withIdentifier:) public static func treeViewCellWith(treeView: RATreeView, identifier: String) -> ContactRATreeViewCell?{
        var cell: ContactRATreeViewCell? = treeView.dequeueReusableCell(withIdentifier: identifier) as? ContactRATreeViewCell
        if cell == nil {
            
            let frameworkBundle: Bundle = Bundle(for: Self.self)
            cell = frameworkBundle.loadNibNamed("ContactRATreeViewCell", owner: self, options: nil)?.first as? ContactRATreeViewCell
        }
        cell?.unitName.lineBreakMode = .byWordWrapping
        cell?.unitName.numberOfLines = 1
        cell?.unitName.font = UIFont.systemFont(ofSize: 14)
        
        cell?.unitComments.lineBreakMode = .byWordWrapping
        cell?.unitComments.numberOfLines = 1
        cell?.unitComments.font = UIFont.systemFont(ofSize: 12)
        cell?.unitComments.textColor = .gray
        return cell
    }
    
    override public func awakeFromNib() {
        super.awakeFromNib()
        self.selectionStyle = .none
    }
    
    @objc func headerImageButtonTouched(_ sender: UIButton) {
        DispatchQueue.global(qos: .default).async {
            self.delegate?.headImageOnTouchedWithItem?(it: self.itemValue)
        }
    }
    
    @objc(setCellByUser:) public func setCellByUser(user: IOrayTalkUser) {
        self.headerImageButton.setBackgroundImage(GlobalResourceManager.getHeadImageByUser(user: user), for: .normal)
        self.headerImageButton.layer.masksToBounds = true
        self.headerImageButton.layer.cornerRadius = 20
        self.headerImageButton.snp.remakeConstraints({maker in
            maker.width.height.equalTo(40)
            maker.centerY.equalTo(self.snp.centerY)
            maker.leading.equalTo(20)
        })
        self.unitName.text = user.displayName
        
        self.unitName.snp.remakeConstraints({maker in
            maker.leading.equalTo(self.headerImageButton.snp.trailing).offset(10)
            maker.trailing.equalTo(5)
            maker.top.equalTo(10)
        })
        self.unitComments.text = user.signature
        self.unitComments.snp.remakeConstraints({maker in
            maker.leading.equalTo(self.headerImageButton.snp.trailing).offset(10)
            maker.trailing.equalTo(5)
            maker.bottom.equalTo(-10)
        })
    }
    
    @objc(setCellByItem:) public func setCellByItem(item: ChatListSubItem) {
        itemValue = item
        self.headerImageButton.setBackgroundImage(item.headImage, for: .normal)
        self.headerImageButton.layer.masksToBounds = true
        self.headerImageButton.layer.cornerRadius = 20
        self.headerImageButton.addTarget(self, action: #selector(headerImageButtonTouched(_:)), for: .touchUpInside)
        self.headerImageButton.snp.remakeConstraints({maker in
            maker.width.height.equalTo(40)
            maker.centerY.equalTo(self.snp.centerY)
            maker.leading.equalTo(25)
        })
        if item.ID == ContactRATreeViewCell.currentUser!.ID {
            self.unitName.text = "文件传输助手"
            self.unitName.snp.remakeConstraints({maker in
                maker.leading.equalTo(self.headerImageButton.snp.trailing).offset(10)
                maker.trailing.equalTo(5)
                maker.centerY.equalToSuperview()
            })
        }
        else {
            self.unitName.text = item.displayName
            self.unitName.snp.remakeConstraints({maker in
                maker.leading.equalTo(self.headerImageButton.snp.trailing).offset(10)
                maker.trailing.equalTo(5)
                maker.top.equalTo(10)
            })
        }
       
        if item.ID == ContactRATreeViewCell.currentUser!.ID {
            self.unitComments.text = ""
            
        }
        else {
            self.unitComments.text = item.personalMsg
            self.unitComments.snp.remakeConstraints({maker in
                maker.leading.equalTo(self.headerImageButton.snp.trailing).offset(10)
                maker.trailing.equalTo(5)
                maker.bottom.equalTo(-10)
            })
        }
        
    }
}

