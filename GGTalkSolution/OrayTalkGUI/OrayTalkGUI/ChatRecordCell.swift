//
//  ChatRecordCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/14.
//

import Foundation
import UIKit
import SnapKit
import TalkBase
import RATreeView
@objc public protocol ChatRecordCellDelegate {
    @objc(chatRecordHeadImageTouchedWithSpeakUser:) optional func chatRecordHeadImageTouchedWithSpeakUser(speaker: IOrayTalkUser)
    @objc(snapchatTouchedWithSpeakUser:) optional func snapchatTouchedWithSpeakUser(model: UIChatRecordModel)
}
@objc public class ChatRecordCell: UITableViewCell {
    
    
    @objc weak public var delegate: ChatRecordCellDelegate?
    private var _imgUnitHeadImage: UIButton?
    private var _imgBubble: UIImageView?
    private var _labelTitle: UILabel?
    private var _textContent: UILabel?
    private var _indicatorView: UIActivityIndicatorView?
    private var _sendErrorButton: UIButton?
    private var _touchPoint: CGPoint = CGPoint()
    private var _dataModel: AnyObject?
    private var _bgView: UIView?
    private var _bigImageView: UIImageView?
    private var _chatRecordLabelSize: CGSize = CGSize()
    private var _systemMessage: UILabel?
    private var _timeLabel: UILabel?
    private var _bigImageViewHeightConstraint: ConstraintMakerEditable?
    private var _bigImageViewWidhtContraint: ConstraintMakerEditable?
    private var chatRecordLabelSize: CGSize = CGSize()
    public var currentUser: IOrayTalkUser?
    @objc public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        self.initComponents()
    }
    
    private func initComponents() {
        _imgUnitHeadImage = UIButton(type: .custom)
        _imgBubble = UIImageView()
        _labelTitle = UILabel()
        _textContent = UILabel()
        _systemMessage = UILabel()
        _timeLabel = UILabel()
        _textContent?.isUserInteractionEnabled = true
        _textContent?.lineBreakMode = .byWordWrapping
        _textContent?.numberOfLines = 0
        _systemMessage?.numberOfLines = 0
        _systemMessage?.lineBreakMode = .byWordWrapping
        let tapGesture: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(textContentTouched(_ :)))
        _textContent?.addGestureRecognizer(tapGesture)
        _imgBubble?.contentMode = .scaleToFill
        self.contentView.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1.0)
        self.selectionStyle = .none
        self.contentView.addSubview(_imgUnitHeadImage!)
        self.contentView.addSubview(_textContent!)
        self.contentView.addSubview(_timeLabel!)
        self.contentView.addSubview(_imgBubble!)
        self.contentView.addSubview(_labelTitle!)
        self.contentView.addSubview(_systemMessage!)
    }
    @objc(initWithCurrentUser:WithStyle:reuseIdentifier:) public convenience init(currentUser:IOrayTalkUser, style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        self.init(style: style, reuseIdentifier: reuseIdentifier)
        self.currentUser = currentUser
        self.initComponents()
        
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    @objc func textContentTouched(_ sender: UITapGestureRecognizer) {
        _touchPoint = sender.location(in: UIApplication.shared.keyWindow?.subviews.last)
        let label: UILabel = sender.view as! UILabel
        label.attributedText?.enumerateAttribute(.attachment, in: NSRange(location: 0, length: label.attributedText!.length), options: .longestEffectiveRangeNotRequired, using: {value, range, stop in
            if value != nil && type(of: value!) == OrayTextAttachment.self {
                
            }
            else if value != nil && type(of: value!) == NSTextAttachment.self {
                let attch: NSTextAttachment! = (value as! NSTextAttachment)
                self.showZoomOutImg(rawImage: attch.image!)
            }
        })
        
       
        
    }
    @objc func dismissBGView(_ tap: UITapGestureRecognizer) {
        _bigImageView?.snp.updateConstraints({maker in
            maker.top.equalTo(self._touchPoint.y)
            maker.left.equalTo(self._touchPoint.x)
            maker.width.height.equalTo(0)
        })
        
        UIView.animate(withDuration: 0.5, animations: {
            UIApplication.shared.keyWindow?.subviews.last?.layoutIfNeeded()
        }, completion: { (finish: Bool) in
            if finish {
                self._bgView?.removeFromSuperview()
                self._bgView = nil
            }
        })
    }
    
    func showZoomOutImg(rawImage: UIImage) {
        _bgView = UIView()
        let parentVieiw: UIView = UIApplication.shared.keyWindow!.subviews.last!
        _bgView?.backgroundColor = UIColor(white: 0, alpha: 0.5)
        _bgView?.isUserInteractionEnabled = true
      
        let dismissTap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissBGView(_:)))
        _bgView?.addGestureRecognizer(dismissTap)
        parentVieiw.addSubview(_bgView!)
        parentVieiw.bringSubviewToFront(_bgView!)
     
        let imageShowingSize: CGSize = rawImage.calculateCompressSize(defineWidth: UIScreen.main.bounds.size.width)
        _bigImageView = UIImageView()
        _bigImageView?.image = rawImage
        
        _bgView?.addSubview(_bigImageView!)
        _bigImageView!.snp.remakeConstraints({maker in
            maker.top.left.right.bottom.equalToSuperview()
        })
        _bgView?.layoutIfNeeded()
        
        _bigImageView?.snp.remakeConstraints({maker in
            maker.top.equalTo(_touchPoint.y)
            maker.left.equalTo(_touchPoint.x)
            maker.width.height.equalToSuperview()
        })
        _bigImageView?.layoutIfNeeded()
        
        UIView.animate(withDuration: 0.5, animations: {
            self._bgView?.snp.remakeConstraints({maker in
                maker.top.left.right.bottom.equalToSuperview()
            })
            
            self._bigImageView?.snp.remakeConstraints({maker in
                maker.top.equalTo((UIScreen.main.bounds.size.height - imageShowingSize.height) / 2)
                maker.left.equalTo(self._bgView!)
                self._bigImageViewWidhtContraint = maker.width.equalTo(imageShowingSize.width)
                self._bigImageViewHeightConstraint = maker.height.equalTo(imageShowingSize.height)
                UIApplication.shared.keyWindow!.subviews.last?.layoutIfNeeded()
            })
        })
    }
    
  
    
    func isMeByUnit(unit: IOrayTalkUnit) -> Bool {
        return unit.ID == currentUser?.ID
    }
    
    @objc func headImageButtonTouched(_ sender: UIButton) {
        let model: UIChatRecordModel = _dataModel as! UIChatRecordModel
        self.delegate?.chatRecordHeadImageTouchedWithSpeakUser?(speaker: model.speaker!)
    }
    
    func setChatRecord() {
        if type(of: _dataModel!) == UIChatRecordModel.self {
            let model: UIChatRecordModel = _dataModel as! UIChatRecordModel
            _imgUnitHeadImage?.setImage(GlobalResourceManager.getHeadImageByUnit(unit: model.speaker!), for: .normal)
            if model.destUser!.isUser {
                _imgUnitHeadImage?.addTarget(self, action: #selector(headImageButtonTouched(_:)), for: .touchUpInside)
            }
            
            if model.destUser!.isUser {
                _labelTitle?.text = model.speaker!.name
            }
            else {
                _labelTitle?.text = "\(model.speaker!.name)(\(model.speaker!.ID))"
            }
            var string: NSAttributedString = model.chatBoxContent!.getAttributedText()!
            let isMe: Bool = self.isMeByUnit(unit: model.speaker!)
            if !model.isClick && model.isSnapchat && !isMe {
                let text: String = "[悄悄话]"
                let convertedAttributedText: NSMutableAttributedString = NSMutableAttributedString(string: text)
                convertedAttributedText.addAttribute(.font, value: UIFont.systemFont(ofSize: 15), range: NSRange(location: 0, length: text.count))
                convertedAttributedText.addAttribute(.foregroundColor, value: UIColor.black, range: NSRange(location: 0, length: text.count))
                string = convertedAttributedText
                _timeLabel?.isHidden = true
            }
            _textContent?.attributedText = string
            
            return
        }
        
        if _dataModel is String {
            _systemMessage?.text = _dataModel as? String
            
            return
        }
    }
    
    @objc(setRecordDataModel:) public func setRecordDataModel(model: AnyObject) {
        _dataModel = model
        self.setChatRecord()
        
        if type(of: _dataModel!) == UIChatRecordModel.self {
            _imgUnitHeadImage?.isHidden = false
            _imgBubble?.isHidden = false
            _systemMessage?.isHidden = true
            _textContent?.isHidden = false
            _timeLabel?.isHidden = true
            let model: UIChatRecordModel = _dataModel as! UIChatRecordModel
            let isMe: Bool = self.isMeByUnit(unit: model.speaker!)
            if isMe {
                _labelTitle?.isHidden = true
                _imgUnitHeadImage?.snp.remakeConstraints({maker in
                    maker.right.equalTo(self.contentView).offset(-15)
                    maker.top.equalTo(10).priority(500)
                    maker.width.height.equalTo(40)
                })
                _imgUnitHeadImage?.layer.cornerRadius = 20
                _imgUnitHeadImage?.layer.masksToBounds = true
                let preferredMaxWidth: CGFloat = UIScreen.main.bounds.size.width - (40 + 15 + 22.5) * 2
                _textContent?.numberOfLines = 0
                _textContent?.preferredMaxLayoutWidth = preferredMaxWidth
                _textContent?.snp.remakeConstraints({maker in
                    maker.top.equalTo(_imgUnitHeadImage!.snp.top).offset(12.5)
                    maker.right.equalTo(_imgUnitHeadImage!.snp.left).offset(-22.5)
                    maker.width.greaterThanOrEqualTo(26)
                    maker.width.lessThanOrEqualTo(preferredMaxWidth)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-21.5)
                })
                _textContent?.setContentHuggingPriority(.required, for: .horizontal)
                _textContent?.textColor = UIColor.white
                
                
                var bkImage: UIImage? = nil
                if model.isSnapchat {
                    bkImage = UIImage(named: "bubble_blue-1")
                }
                else {
                    bkImage = UIImage(named: "bubble_blue.9")
                }
                let edge: UIEdgeInsets = UIEdgeInsets(top: 13.0, left: 14.5, bottom: 11.5, right: 14.5)
                bkImage = bkImage?.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                _imgBubble?.image = bkImage
                _imgBubble?.snp.remakeConstraints({maker in
                    maker.left.equalTo(_textContent!.snp.left).offset(-14.5)
                    maker.top.equalTo(_textContent!.snp.top).offset(-13)
                    maker.bottom.equalTo(_textContent!.snp.bottom).offset(11.5)
                    maker.right.equalTo(_textContent!.snp.right).offset(14.5)
                })
                    
                if model.sendStatus == .SENDING {
                    if !model.echoFlag {
                        if _indicatorView == nil {
                            _indicatorView = UIActivityIndicatorView(style: .gray)
                        }
                        self.contentView.addSubview(_indicatorView!)
                        _indicatorView?.snp.remakeConstraints({maker in
                            maker.width.height.equalTo(10)
                            maker.right.equalTo(_imgBubble!.snp.left).offset(-10)
                            maker.centerY.equalTo(_imgBubble!.snp.centerY)
                        })
                        _indicatorView?.startAnimating()
                    }
                }
                else if model.sendStatus == .SENDSUCCESS {
                    if _indicatorView != nil {
                        _indicatorView?.stopAnimating()
                        _indicatorView?.removeFromSuperview()
                    }
                }
                else if model.sendStatus == .SENDFAILED {
                    if _indicatorView != nil {
                        _indicatorView?.stopAnimating()
                        _indicatorView?.removeFromSuperview()
                    }
                    _sendErrorButton = UIButton(type: .custom)
                    _sendErrorButton?.setTitle("!", for: .normal)
                    _sendErrorButton?.titleLabel?.font = UIFont.systemFont(ofSize: 10)
                    _sendErrorButton?.setTitleColor(.black, for: .normal)
                    self.contentView.addSubview(_sendErrorButton!)
                    _sendErrorButton?.backgroundColor = .red
                    _sendErrorButton?.snp.remakeConstraints({maker in
                        maker.width.height.equalTo(12)
                        maker.right.equalTo(_imgBubble!.snp.left).offset(-10)
                        maker.centerY.equalTo(_imgBubble!.snp.centerY)
                    })
                    _sendErrorButton?.layer.cornerRadius = 6
                    _sendErrorButton?.layer.masksToBounds = true
                }
                self.contentView.bringSubviewToFront(_textContent!)
            }
            else {
                _imgUnitHeadImage?.snp.remakeConstraints({maker in
                    maker.top.equalTo(self.contentView).offset(10).priority(500)
                    maker.left.equalTo(self.contentView).offset(15)
                    maker.width.height.equalTo(40)
                })
                _imgUnitHeadImage?.layer.cornerRadius = 20
                _imgUnitHeadImage?.layer.masksToBounds = true
                if model.destUser!.isUser {
                    _labelTitle?.isHidden = true
                }
                else {
                    _labelTitle?.isHidden = false
                    _labelTitle?.font = UIFont.systemFont(ofSize: 10)
                    _labelTitle?.textColor = .gray
                    _labelTitle?.snp.remakeConstraints({maker in
                        maker.top.equalTo(_imgUnitHeadImage!)
                        maker.left.equalTo(_imgUnitHeadImage!.snp.right).offset(8)
                        maker.width.equalTo(300)
                        maker.height.equalTo(10)
                    })
                }
                    
                let preferredMaxWidth: CGFloat = UIScreen.main.bounds.size.width - (40 + 15 + 22.5) * 2
                _textContent?.numberOfLines = 0
                _textContent?.preferredMaxLayoutWidth = preferredMaxWidth
                _textContent?.textColor = .black
                _textContent?.snp.remakeConstraints({maker in
                    if model.destUser!.isUser {
                        maker.top.equalTo(_imgUnitHeadImage!.snp.top).offset(12.5)
                    }
                    else {
                        maker.top.equalTo(_labelTitle!.snp.bottom).offset(22.5)
                    }
                    maker.left.equalTo(_imgUnitHeadImage!.snp.right).offset(22.5)
                    maker.width.greaterThanOrEqualTo(26)
                    maker.width.lessThanOrEqualTo(preferredMaxWidth)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-21.5)
                })
                _textContent?.setContentHuggingPriority(.required, for: .horizontal)
                var bkImage: UIImage = UIImage(named: "bubble_white")!
                let edge: UIEdgeInsets = UIEdgeInsets(top: 13, left: 14.5, bottom: 11.5, right: 14.5)
                bkImage = bkImage.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                _imgBubble?.image = bkImage
                _imgBubble?.snp.remakeConstraints({maker in
                    maker.left.equalTo(_textContent!.snp.left).offset(-14.5)
                    maker.top.equalTo(_textContent!.snp.top).offset(-13)
                    maker .bottom.equalTo(_textContent!.snp.bottom).offset(11.5)
                    maker.right.equalTo(_textContent!.snp.right).offset(14.5)
                })
                self.contentView.bringSubviewToFront(_textContent!)
                if model.isSnapchat {
                    _textContent?.isUserInteractionEnabled = true
                    let labelTapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(textContentTouchUpInside(_:)))
                    _textContent?.addGestureRecognizer(labelTapGestureRecognizer)
                    _timeLabel?.isHidden = false
                    if !model.isClick {
                        _timeLabel?.isHidden = true
                    }
                    _timeLabel?.text = "\(model.snapchatTime)"
                    _timeLabel?.textColor = .red
                    _timeLabel?.snp.remakeConstraints({maker in
                        maker.left.equalTo(_textContent!.snp.right).offset(14.5)
                        maker.height.equalTo(15)
                        maker.width.equalTo(30)
                        maker.top.equalTo(_textContent!.snp.top).offset(-20)
                    })
                }
            }
        }
        else if _dataModel is String {
            _labelTitle?.isHidden = true
            _imgUnitHeadImage?.isHidden = true
            _imgBubble?.isHidden = true
            _textContent?.isHidden = true
            _systemMessage?.isHidden = false
            _systemMessage?.font = UIFont.systemFont(ofSize: 12)
            _systemMessage?.textColor = .gray
            _systemMessage?.textAlignment = .center
            _systemMessage?.snp.remakeConstraints({maker in
                maker.centerX.equalTo(self.contentView)
               // maker.width.equalTo(self.contentView)
               // maker.height.equalTo(12)
                maker.top.equalTo(self.contentView.snp.top).offset(10)
                maker.bottom.equalTo(self.contentView.snp.bottom).offset(-10)
            })
        }
    }

    @objc func textContentTouchUpInside(_ recognizer: UITapGestureRecognizer) {
        let model: UIChatRecordModel = _dataModel as! UIChatRecordModel
        self.delegate?.snapchatTouchedWithSpeakUser?(model: model)
    }
    
}
