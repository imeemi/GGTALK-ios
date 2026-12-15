//
//  FileTransferRecordCell.swift
//  GGTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/23.
//

import Foundation
import UIKit
import TalkBase
import OMCSFramework
import SnapKit
@objc public protocol FileTransferRecordCellDelegate {
    @objc(acceptFileRequestTouched:withProjectId:fileName:) optional func acceptFileRequestTouched(sender: AnyObject, projectId: String, fileName: String)
    @objc(fileViewLongPressEventWithSender:inCell:gesture:withModel:) optional func fileViewLongPressEventWithSender(view: UIView, cell: UITableViewCell, longPressGesture: UILongPressGestureRecognizer, model: UIFileTransferRecordModel)
}

@objc public protocol AudioMessageRecordCellDelegate {
    @objc(chatRecordHeadImageTouchedWithSpeakUser:) func chatRecordHeadImageTouchedWithSpeakUser(speaker: IOrayUser)
    @objc(audioMessageButtonTouched:audioMessageAnimationButton:) func audioMessageButtonTouched(audioMessage: AudioMessage, senderButton: AudioMessageAnimationButton)
}

@objc public class AudioMessageRecordCell: UITableViewCell {
    
    @objc weak public var delegate: AudioMessageRecordCellDelegate?
    private var imgUnitHeadImage: UIButton = UIButton(type: .custom)
    private var imgBubble: UIImageView = UIImageView()
    private var secondsLabel: UILabel = UILabel()
    private static var _localCache: BaseGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    public static var localCache: BaseGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>? {
        set {
            _localCache = newValue
        }
        get {
            return _localCache
        }
    }
   
    
    override public init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        
        self.contentView.addSubview(imgUnitHeadImage)
        self.contentView.addSubview(imgBubble)
        self.contentView.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1)
        self.selectionStyle = .none
        imgUnitHeadImage.addTarget(self, action: #selector(headImageButtonTouched(_:)), for: .touchUpInside)
        secondsLabel.font = UIFont.systemFont(ofSize: 10)
        secondsLabel.textColor = UIColor(displayP3Red: 128/255.0, green: 128/255.0, blue: 128/255.0, alpha: 1)
        self.contentView.addSubview(secondsLabel)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    private func getNewButton() -> AudioMessageAnimationButton {
        let audioMessageButton: AudioMessageAnimationButton = AudioMessageAnimationButton(type: .custom)
        audioMessageButton.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1)
        audioMessageButton.layer.cornerRadius = 5
        audioMessageButton.layer.masksToBounds = true
        self.contentView.addSubview(audioMessageButton)
        audioMessageButton.addTarget(self, action: #selector(audioMessageButtonTouched(_:)), for: .touchUpInside)
        return audioMessageButton
    }
    
    @objc func audioMessageButtonTouched(_ sender: AudioMessageAnimationButton) {
        self.delegate?.audioMessageButtonTouched(audioMessage: model!.audioMessage!, senderButton: sender)
    }
    @objc func headImageButtonTouched(_ sender: UIButton) {
        self.delegate?.chatRecordHeadImageTouchedWithSpeakUser(speaker: model!.speaker!)
    }
    
    private func calculateSeconds() -> String {
        if model!.audioMessage!.spanInMSecs > 0 && model!.audioMessage!.spanInMSecs < 1000 {
            return "1\""
        }
        else if model!.audioMessage!.spanInMSecs > 60000 {
            let second: Int = Int(model!.audioMessage!.spanInMSecs / 1000) % 60
            let minutes: Int = Int(model!.audioMessage!.spanInMSecs / 1000) / 60
            return String(format: "%u'%u\"", minutes, second)
        }
        else {
            return String(format: "%u\"", model!.audioMessage!.spanInMSecs % 1000 > 0 ? model!.audioMessage!.spanInMSecs / 1000 + 1 : model!.audioMessage!.spanInMSecs / 1000)
        }
    }
    private var _model: UIAudioMessageRecordModel?
    @objc public var model: UIAudioMessageRecordModel? {
        set {
            _model = newValue
            let audioMessageButton:AudioMessageAnimationButton = self.getNewButton()
            if _model!.speaker!.ID == AudioMessageRecordCell.localCache!.currentUser.ID {
                imgUnitHeadImage.snp.remakeConstraints({maker in
                    maker.right.equalTo(self.contentView).offset(-15)
                    maker.top.equalTo(10).priority(500)
                    maker.width.height.equalTo(40)
                })
                imgUnitHeadImage.layer.cornerRadius = 20
                imgUnitHeadImage.layer.masksToBounds = true
                imgUnitHeadImage.setImage(GlobalResourceManager.getHeadImageByUnit(unit: model!.speaker!), for: .normal)
                audioMessageButton.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.top).offset(12.5)
                    maker.right.equalTo(imgUnitHeadImage.snp.left).offset(-22.5)
                    maker.width.equalTo(60)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-21.5)
                })
                audioMessageButton.setImage(UIImage(named: "voice_left_full"), for: .normal)
                audioMessageButton.backgroundColor = UIColor(displayP3Red: 76/255.0, green: 126/255.0, blue: 246/255.0, alpha: 1)
            
                audioMessageButton.animationImageArray = [UIImage(named:"voice_left_01")!, UIImage(named: "voice_left_02")!, UIImage(named: "voice_left_03")!]
                var bkImage: UIImage? = UIImage(named: "bubble_blue")
                let edge: UIEdgeInsets = UIEdgeInsets(top: 13, left: 14.5, bottom: 11.5, right: 14.5)
                bkImage = bkImage?.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                imgBubble.image = bkImage
                imgBubble.snp.remakeConstraints({maker in
                    maker.left.equalTo(audioMessageButton.snp.left).offset(-14.5)
                    maker.top.equalTo(audioMessageButton.snp.top).offset(-13)
                    maker.bottom.equalTo(audioMessageButton.snp.bottom).offset(11.5)
                    maker.right.equalTo(audioMessageButton.snp.right).offset(14.5)
                })
                self.contentView.bringSubviewToFront(audioMessageButton)
                secondsLabel.text = self.calculateSeconds()
                secondsLabel.preferredMaxLayoutWidth = 30
                secondsLabel.snp.remakeConstraints({maker in
                    maker.right.equalTo(imgBubble.snp.left).offset(-5)
                    maker.top.equalTo(imgBubble.snp.top).offset(5)
                    maker.height.equalTo(10)
                })
            }
            else {
                imgUnitHeadImage.snp.remakeConstraints({maker in
                    maker.top.equalTo(self.contentView).offset(10).priority(500)
                    maker.left.equalTo(self.contentView).offset(15)
                    maker.width.height.equalTo(40)
                })
                imgUnitHeadImage.layer.cornerRadius = 20
                imgUnitHeadImage.layer.masksToBounds = true
                imgUnitHeadImage.setImage(GlobalResourceManager.getHeadImageByUnit(unit: model!.speaker!), for: .normal)
                audioMessageButton.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.top).offset(12.5)
                    maker.left.equalTo(imgUnitHeadImage.snp.right).offset(22.5)
                    maker.width.equalTo(60)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-21.5)
                })
                audioMessageButton.setImage(UIImage(named: "voice_01"), for: .normal)
                audioMessageButton.backgroundColor = UIColor(displayP3Red: 1, green: 1, blue: 1, alpha: 1)
                audioMessageButton.animationImageArray = [UIImage(named: "voice_01")!, UIImage(named: "voice_02")!, UIImage(named: "voice_03")!]
                var bkImage: UIImage? = UIImage(named: "bubble_white")
                let edge: UIEdgeInsets = UIEdgeInsets(top: 13, left: 14.5, bottom: 11.5, right: 14.5)
                bkImage = bkImage?.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                imgBubble.image = bkImage
                imgBubble.snp.remakeConstraints({maker in
                    maker.left.equalTo(audioMessageButton.snp.left).offset(-14.5)
                    maker.top.equalTo(audioMessageButton.snp.top).offset(-13)
                    maker.bottom.equalTo(audioMessageButton.snp.bottom).offset(11.5)
                    maker.right.equalTo(audioMessageButton.snp.right).offset(14.5)
                })
                self.contentView.bringSubviewToFront(audioMessageButton)
                secondsLabel.text = self.calculateSeconds()
                secondsLabel.preferredMaxLayoutWidth = 30
                secondsLabel.snp.remakeConstraints({maker in
                    maker.left.equalTo(imgBubble.snp.right).offset(5)
                    maker.top.equalTo(imgBubble.snp.top).offset(5)
                    maker.height.equalTo(10)
                })
            }
        }
        get {
            return _model
        }
    }
}

@objc public class FileTransferRecordCell : UITableViewCell {
    private var model: UIFileTransferRecordModel?
    private var imgUnitHeadImage: UIImageView = UIImageView()
    private var imgBubble: UIImageView = UIImageView()
    private var labelTitle: UILabel = UILabel()
    private var fileView: UIView?
    private var fileRecieveFlg: UILabel?
    private var acceptFileRequestTap: UITapGestureRecognizer?
    private var longPressGesture: UILongPressGestureRecognizer?
    private let lock: NSLock = NSLock()
    private var fileSize: UILabel?
    private static var localCache: BaseGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>?
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    @objc(initWithUIModel:reuse:localCache:) public init(model: UIFileTransferRecordModel, reuseIdentifier: String, localCache: BaseGlobalCache<NSObject & IOrayUser, NSObject & IOrayGroup, NSObject & IOrayOrgItem>) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        if FileTransferRecordCell.localCache == nil {
            FileTransferRecordCell.localCache = localCache
        }
        
        self.contentView.backgroundColor = UIColor(displayP3Red: 235/255.0, green: 235/255.0, blue: 235/255.0, alpha: 1)
        self.model = model
        self.setupUI()
    }
    private func setChatRecord() {
        if self.model != nil {
            imgUnitHeadImage.image = GlobalResourceManager.getHeadImageByUnit(unit: model!.speaker!)
            if self.model!.destUnit!.isUser {
                labelTitle.text = self.model!.speaker!.name
            }
            else {
                
            }
        }
    }
    private func isMeByUnit(_ unit: IOrayUnit) -> Bool {
        return unit.ID == FileTransferRecordCell.localCache!.currentUser.ID
    }
    @objc public func removeGestureRecognizerFromFileView() {
        if self.acceptFileRequestTap != nil {
            fileView!.removeGestureRecognizer(self.acceptFileRequestTap!)
            fileView?.isUserInteractionEnabled = false
        }
    }
    @objc public func addGestureRecognizerForLongPressToFileView() {
        if self.longPressGesture == nil {
            fileView!.isUserInteractionEnabled = true
            self.longPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(longPressTap(_:)))
            fileView!.addGestureRecognizer(self.longPressGesture!)
        }
    }
    @objc func longPressTap(_ sender: UILongPressGestureRecognizer) {
        if sender.state == .began {
            self.delegate?.fileViewLongPressEventWithSender?(view: sender.view!, cell: self, longPressGesture: sender, model: self.model!)
        }
    }
    private func addGestureRecognizerToFileView() {
        if self.acceptFileRequestTap == nil {
            self.fileView!.isUserInteractionEnabled = true
            self.acceptFileRequestTap = UITapGestureRecognizer(target: self, action: #selector(acceptFileRequest(_:)))
            self.fileView!.addGestureRecognizer(self.acceptFileRequestTap!)
        }
    }
    @objc func acceptFileRequest(_ sender: UITapGestureRecognizer) {
        self.delegate?.acceptFileRequestTouched?(sender: self, projectId: self.model!.projectId!, fileName: self.model!.fileName!)
    }
    @objc public var delegate: FileTransferRecordCellDelegate?
    @objc(updateCellWithModel:) public func updateCellWithModel(model: UIFileTransferRecordModel) {
        self.withLock(self.lock, f: {
            self.model = model
            switch self.model!.fileStatus {
            case.CompletedAccept:
                self.fileRecieveFlg!.text = "已接收"
                self.fileRecieveFlg!.textColor = .green
                self.removeGestureRecognizerFromFileView()
                self.acceptFileRequestTap = nil
                if longPressGesture == nil {
                    self.addGestureRecognizerForLongPressToFileView()
                }
            case .FailedAccept:
                self.fileRecieveFlg!.textColor = .gray
                if self.model!.disrupttedType == ActiveCancel {
                    self.fileRecieveFlg!.text = "取消发送"
                }
                else if self.model!.disrupttedType == AnswerFileRequestOnOtherDevice {
                    self.fileRecieveFlg!.text = "其他设备处理"
                }
                else {
                    self.fileRecieveFlg!.text = "传输失败"
                }
                self.removeGestureRecognizerFromFileView()
            case .NotStartingAccept:
                self.fileRecieveFlg!.text = "未接受"
                self.fileRecieveFlg!.textColor = .blue
                self.addGestureRecognizerToFileView()
            case .StartingAccept:
                self.fileRecieveFlg!.text = "正在接收"
                self.removeGestureRecognizerFromFileView()
            case .CompletedSend:
                self.fileRecieveFlg!.text = "发送完成"
                self.fileRecieveFlg!.textColor = .green
                self.removeGestureRecognizerFromFileView()
                self.acceptFileRequestTap = nil
            case .NotStartingSend:
                self.fileRecieveFlg!.text = "发送文件"
                self.fileRecieveFlg!.textColor = .blue
                self.removeGestureRecognizerFromFileView()
                self.acceptFileRequestTap = nil
                //这里要加取消发送按钮
            case .StartingSend:
                self.fileRecieveFlg!.text = "正在发送"
                self.removeGestureRecognizerFromFileView()
                self.acceptFileRequestTap = nil
            case .FailedSend:
                //这里加上失败的集中判断
                self.fileRecieveFlg!.textColor = .gray
                if self.model!.disrupttedType == ActiveCancel {
                    self.fileRecieveFlg!.text = "取消发送"
                }
                else if self.model!.disrupttedType == AnswerFileRequestOnOtherDevice {
                    self.fileRecieveFlg!.text = "其他设备处理"
                }
                else if self.model!.disrupttedType == RejectAccepting {
                    self.fileRecieveFlg!.text = "拒绝接收"
                }
                else if self.model!.disrupttedType == DestCancel {
                    self.fileRecieveFlg!.text = "取消接收";
                }
                else {
                    self.fileRecieveFlg!.text = "传输失败";
                }
                self.removeGestureRecognizerFromFileView()
            @unknown default:
                print("unknown type")
            }
        })
        
    }
    private func setupUI() {
        imgBubble.contentMode = .scaleToFill
        self.selectionStyle = .none
        self.setChatRecord()
        if self.model != nil {
            let isMe: Bool = self.isMeByUnit(model!.speaker!)
            let targetIsMe = model!.destUnit!.ID == model!.speaker!.ID
            //表明自己给自己发送文件
            if isMe || (targetIsMe && isMe) {
                self.contentView.addSubview(imgUnitHeadImage)
                imgUnitHeadImage.snp.remakeConstraints( {maker in
                    maker.top.equalTo(self.contentView).offset(5)
                    maker.right.equalTo(self.contentView).offset(-5)
                    maker.width.height.equalTo(30)
                })
                imgUnitHeadImage.layer.cornerRadius = 15
                imgUnitHeadImage.layer.masksToBounds = true
                fileView = UIView()
                self.contentView.addSubview(fileView!)
                fileView!.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.bottom).offset(-15)
                    maker.right.equalTo(imgUnitHeadImage.snp.left).offset(-15)
                    maker.left.equalTo(self.contentView).offset(60)
                    maker.bottom.equalTo(self.contentView).offset(-10)
                })
                fileView?.setContentHuggingPriority(.required, for: .vertical)
                var bkImage: UIImage? = UIImage(named: "meChatBackgroud")
                let edge: UIEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
                bkImage = bkImage?.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                imgBubble.image = bkImage
                self.contentView.addSubview(imgBubble)
                imgBubble.snp.remakeConstraints({maker in
                    maker.right.equalTo(imgUnitHeadImage.snp.left).offset(-5)
                    maker.top.equalTo(fileView!.snp.top).offset(-5)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-5)
                    maker.left.equalTo(fileView!.snp.left).offset(-5)
                })
                self.contentView.bringSubviewToFront(fileView!)
                let fileIcon: UIImageView = UIImageView(image: UIImage(named: "file"))
                self.contentView.addSubview(fileIcon)
                fileIcon.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.bottom).offset(-15)
                    maker.left.equalTo(fileView!.snp.left)
                    maker.bottom.equalTo(self.contentView).offset(-10)
                })
                let fileName: UILabel = UILabel()
                fileName.text = self.model!.fileName
                fileName.font = UIFont.systemFont(ofSize: 10)
                fileName.textColor = .black
                fileName.numberOfLines = 1
                fileName.lineBreakMode = .byWordWrapping
                fileView?.addSubview(fileName)
                fileName.snp.remakeConstraints({maker in
                    maker.left.equalTo(fileIcon.snp.right).offset(10)
                    maker.top.equalTo(fileView!.snp.top).offset(3)
                    maker.right.lessThanOrEqualTo(fileView!.snp.right).offset(-10)
                })
                fileSize = UILabel()
                fileSize!.font = UIFont.systemFont(ofSize: 10)
                fileSize!.textColor = .black
                fileSize!.numberOfLines = 1
                fileSize!.text = String(format: "%.2f kb", Double(self.model!.fileTotalSize) / 1024.0)
                fileView?.addSubview(fileSize!)
                fileSize!.snp.remakeConstraints({maker in
                    maker.left.equalTo(fileIcon.snp.right).offset(10)
                    maker.bottom.equalTo(fileView!.snp.bottom).offset(-3)
                })
                fileRecieveFlg = UILabel()
                fileRecieveFlg!.lineBreakMode = .byWordWrapping
                fileRecieveFlg!.font = UIFont.systemFont(ofSize: 10)
                self.updateCellWithModel(model: model!)
                fileView!.addSubview(self.fileRecieveFlg!)
                self.fileRecieveFlg!.snp.remakeConstraints({maker in
                    maker.right.equalTo(self.fileView!.snp.right).offset(-10)
                    maker.bottom.equalTo(self.fileView!.snp.bottom).offset(-3)
                })
            }
            else {
                self.contentView.addSubview(imgUnitHeadImage)
                imgUnitHeadImage.snp.remakeConstraints({maker in
                    maker.left.top.equalTo(self.contentView).offset(5)
                    maker.width.height.equalTo(30)
                })
                imgUnitHeadImage.layer.cornerRadius = 15
                imgUnitHeadImage.layer.masksToBounds = true
                self.fileView = UIView()
                self.contentView.addSubview(self.fileView!)
                fileView!.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.bottom).offset(-15)
                    maker.left.equalTo(imgUnitHeadImage.snp.right).offset(15)
                    maker.right.equalTo(self.contentView).offset(-60)
                    maker.bottom.equalTo(self.contentView).offset(-10)
                })
                self.fileView!.setContentHuggingPriority(.required, for: .horizontal)
                var bkImage: UIImage? = UIImage(named: "otherChatBackground")
                let edge: UIEdgeInsets = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
                bkImage = bkImage?.resizableImage(withCapInsets: edge, resizingMode: .stretch)
                imgBubble.image = bkImage
                self.contentView.addSubview(imgBubble)
                imgBubble.snp.remakeConstraints({maker in
                    maker.left.equalTo(imgUnitHeadImage.snp.right).offset(5)
                    maker.top.equalTo(fileView!.snp.top).offset(-5)
                    maker.bottom.equalTo(self.contentView.snp.bottom).offset(-5)
                    maker.right.equalTo(fileView!.snp.right).offset(5)
                })
                self.contentView.bringSubviewToFront(fileView!)
                let fileIcon: UIImageView = UIImageView(image: UIImage(named: "file"))
                self.contentView.addSubview(fileIcon)
                fileIcon.snp.remakeConstraints({maker in
                    maker.top.equalTo(imgUnitHeadImage.snp.bottom).offset(-15)
                    maker.left.equalTo(imgUnitHeadImage.snp.right).offset(15)
                    maker.bottom.equalTo(self.contentView).offset(-10)
                })
                let fileName: UILabel = UILabel()
                fileName.text = self.model!.fileName
                fileName.font = UIFont.systemFont(ofSize: 10)
                fileName.textColor = .black
                fileName.numberOfLines = 1
                fileName.lineBreakMode = .byWordWrapping
                fileView!.addSubview(fileName)
                fileName.snp.remakeConstraints({maker in
                    maker.left.equalTo(fileIcon.snp.right).offset(10)
                    maker.top.equalTo(fileView!.snp.top).offset(3)
                    maker.right.lessThanOrEqualTo(fileView!.snp.right).offset(-10)
                })
                fileSize = UILabel()
                fileSize!.font = UIFont.systemFont(ofSize: 10)
                fileSize!.textColor = .black
                fileSize!.numberOfLines = 1
                fileSize!.text = String(format: "%.2f kb", Double(self.model!.fileTotalSize) / 1024.0)
                fileView!.addSubview(fileSize!)
                fileSize!.snp.remakeConstraints({maker in
                    maker.left.equalTo(fileIcon.snp.right).offset(10)
                    maker.bottom.equalTo(fileView!.snp.bottom).offset(-3)
                })
                fileRecieveFlg = UILabel()
                fileRecieveFlg!.lineBreakMode = .byCharWrapping
                fileRecieveFlg!.font = UIFont.systemFont(ofSize: 10)
                self.updateCellWithModel(model: self.model!)
                fileView!.addSubview(fileRecieveFlg!)
                fileRecieveFlg!.snp.remakeConstraints({maker in
                    maker.right.equalTo(fileView!.snp.right).offset(-10)
                    maker.bottom.equalTo(fileView!.snp.bottom).offset(-3)
                })
            }
        }
    }
    
    public override var canBecomeFirstResponder: Bool {
        return true
    }
}

