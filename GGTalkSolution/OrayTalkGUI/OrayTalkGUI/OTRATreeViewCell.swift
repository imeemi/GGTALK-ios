//
//  OTRATreeViewCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/1.
//

import Foundation
import UIKit
import SnapKit
import RATreeView
@objc public class OTRATreeViewCell: UITableViewCell {
    @objc @IBOutlet weak public var nameTextLabel: UILabel!
    @objc @IBOutlet weak public var headImage: UIImageView!
    @objc @IBOutlet weak public var expandIndicatorImg: UIImageView!
    @objc(treeViewCellWith:withIdentifier:) public static func treeViewCellWith(treeView: RATreeView, identifier: String) -> OTRATreeViewCell? {
        var cell: OTRATreeViewCell? = treeView.dequeueReusableCell(withIdentifier: identifier) as? OTRATreeViewCell
        if cell == nil {
            let frameworkBundle: Bundle = Bundle(for: Self.self)
            //let cc = frameworkBundle.loadNibNamed("OTRATreeViewCell", owner: self, options: nil)?.first
            cell = frameworkBundle.loadNibNamed("OTRATreeViewCell", owner: self, options: nil)?.first as? OTRATreeViewCell
        }
        
        return cell
    }
    
    override public func awakeFromNib() {
        super.awakeFromNib()
        self.selectionStyle = .none
    }
    
    override public func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    @objc(setCellInfoWithTitle:level:children:imageName:) public func setCellInfo(titleName: String, level: Int, childrenCount: Int, imagePath: String) {
        if childrenCount == 0 {
            self.expandIndicatorImg.isHidden = true
        }
        else {
            self.expandIndicatorImg.isHidden = false
        }
        self.nameTextLabel.text = titleName
        self.expandIndicatorImg.image = UIImage(named: "Plus-50")
        let left: Int = 10 + level * 10
        self.expandIndicatorImg.snp.remakeConstraints({maker in
            maker.centerY.equalTo(self)
            maker.left.equalTo(left)
            maker.height.equalTo(10)
            maker.width.equalTo(10)
        })
        
        self.headImage.image = UIImage(named: imagePath)
        self.headImage.snp.remakeConstraints({maker in
            maker.centerY.equalTo(self)
            maker.height.equalTo(20)
            maker.width.equalTo(20)
            maker.left.equalTo(self.expandIndicatorImg.snp.right).offset(10)
        })
        
        self.nameTextLabel.snp.remakeConstraints({maker in
            maker.centerY.equalTo(self)
            maker.width.equalTo(100)
            maker.left.equalTo(self.headImage.snp.right).offset(10)
        })
    }
    
}
