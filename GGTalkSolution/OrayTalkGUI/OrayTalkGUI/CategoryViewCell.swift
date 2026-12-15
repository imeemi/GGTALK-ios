//
//  CategoryViewCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/8.
//

import Foundation
import UIKit
import RATreeView
import SnapKit
@objc public class CategoryViewCell: UITableViewCell {
    @objc @IBOutlet weak public var indicatorImage: UIImageView!
    @objc @IBOutlet weak public var cellTitle: UILabel!
    @objc @IBOutlet weak public var countLabl: UILabel!
    private var expanded: Bool = false
    @objc(treeViewCellWith:withIdentifier:) public static func treeViewCellWith(treeView: RATreeView, identifier: String) -> CategoryViewCell? {
        var cell: CategoryViewCell? = treeView.dequeueReusableCell(withIdentifier: identifier) as? CategoryViewCell
        if cell == nil {
            let frameworkBundle: Bundle = Bundle(for: Self.self)
            cell = frameworkBundle.loadNibNamed("CategoryViewCell", owner: self, options: nil)?.first as? CategoryViewCell
        }
        
        return cell
    }
    
    @objc(expandedChild:) public func expandedChild(expandIndicator: Bool) {
        self.expanded = expandIndicator
        if expanded {
            self.indicatorImage.image = UIImage(named: "open_btn_icon")
            self.indicatorImage.snp.remakeConstraints({maker in
                maker.height.width.equalTo(10)
                maker.left.equalTo(10)
                maker.centerY.equalTo(self.snp.centerY)
            })
            self.cellTitle.snp.remakeConstraints({maker in
                maker.centerY.equalTo(self.snp.centerY)
                maker.leading.equalTo(self.indicatorImage.snp.trailing).offset(10)
                maker.right.equalTo(self.snp.right).offset(-5)
            })
        }
        else {
            self.indicatorImage.image = UIImage(named: "shut_btn_icon")
            self.indicatorImage.snp.remakeConstraints({maker in
                maker.height.width.equalTo(10)
                maker.left.equalTo(10)
                maker.centerY.equalTo(self.snp.centerY)
            })
            self.cellTitle.snp.remakeConstraints({maker in
                maker.centerY.equalTo(self.snp.centerY)
                maker.leading.equalTo(self.indicatorImage.snp.trailing).offset(10)
                maker.right.equalTo(self.snp.right).offset(-5)
            })
        }
        self.setNeedsUpdateConstraints()
        self.updateConstraintsIfNeeded()
    }
    
    @objc(setWithTitle:withOnlineCount:withTotalCount:) public func setWithTitle(title: String, onlineCount: UInt, totalCount: UInt) {
        self.cellTitle.text = title
        self.cellTitle.font = UIFont.systemFont(ofSize: 14)
        self.indicatorImage.image = UIImage(named: "shut_btn_icon")
        self.countLabl.text = "\(totalCount)"
        self.countLabl.font = UIFont.boldSystemFont(ofSize: 13)
        self.countLabl.textColor = UIColor(displayP3Red: 203/255, green: 207/255, blue: 210/255, alpha: 1.0)
        self.expanded = false
        
        self.indicatorImage.snp.remakeConstraints({maker in
            maker.width.height.equalTo(10)
            maker.left.equalTo(10)
            maker.centerY.equalTo(self.snp.centerY)
        })
        self.countLabl.snp.remakeConstraints({maker in
            maker.centerY.equalTo(self.snp.centerY)
            maker.right.equalTo(self.snp.right).offset(-10)
            maker.width.equalTo(30)
        })
        self.cellTitle.snp.remakeConstraints({maker in
            maker.centerY.equalTo(self.snp.centerY)
            maker.leading.equalTo(self.indicatorImage.snp.trailing).offset(10)
        })
        self.setNeedsUpdateConstraints()
        self.updateConstraintsIfNeeded()
    }
    
    override public func awakeFromNib() {
        super.awakeFromNib()
        self.selectionStyle = .none
    }
}

