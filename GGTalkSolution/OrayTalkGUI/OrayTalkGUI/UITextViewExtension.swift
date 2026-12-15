//
//  UITextViewExtension.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/22.
//

import Foundation
import UIKit
import TalkBase
extension UITextView {
    @objc public func getContent() -> TextChatBoxContent? {
        if self.text == "" || self.attributedText == nil {
            return nil
        }
        
        var rawString: String = String()
        
        let chatBoxContent: TextChatBoxContent = TextChatBoxContent()
        
        self.attributedText.enumerateAttribute(NSAttributedString.Key.attachment, in: NSRange(location: 0, length: self.attributedText.length), options: .longestEffectiveRangeNotRequired, using: {(value: Any?, range: NSRange, stop: UnsafeMutablePointer<ObjCBool>) in
            if value != nil && type(of: value!) == OrayTextAttachment.self {
                rawString.append(" ")
                let attach: OrayTextAttachment = value as! OrayTextAttachment
                chatBoxContent.addEmotion(pos: Int32(range.location), emotionIndex: attach.emotionIndex - 1)
            }
            else {
                rawString.append(self.attributedText.attributedSubstring(from: range).string)
            }
        })
       
        chatBoxContent.text = rawString
        if !chatBoxContent.hasAddedNonTextItem() {
            chatBoxContent.nonTextItemDictionary = nil
        }
        
        return chatBoxContent
    }
    
    @objc public func clear() {
        self.text = ""
    }
    
    
    @objc public func getSnapchatContent(createId: String, tag: String?) -> SnapChatMessageBoxContent? {
        var snapChat: SnapChatMessageBoxContent? = nil
        let textChatBoxContent: TextChatBoxContent? = self.getContent()
        
        if textChatBoxContent != nil {
            let format: DateFormatter = DateFormatter()
            format.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let startDate: Date = format.date(from: "0001-01-01 00:00:00")!
            let snapchatId: String = "\(UInt64(Date().timeIntervalSince(startDate) * 10000000))"
            snapChat = SnapChatMessageBoxContent()
            snapChat?.chatBoxContent = textChatBoxContent!
            snapChat?.id = snapchatId
            snapChat?.creatorId = createId
            snapChat?.tag = tag
        }
        
        return snapChat
    }
}

extension UISearchBar {
    @objc(setLeftPlaceholder:) public func setLeftPlaceholder(placeholder: String) {
        self.placeholder = placeholder
        let selector: Selector = NSSelectorFromString("setCenterPlaceholder:")
        if self.responds(to: selector) {
            let centeredPlaceholder: Bool = false
            self.perform(selector, with: centeredPlaceholder)
        }
    }
}
/*
 -(void)setLeftPlaceholder:(NSString *)placeholder {
     self.placeholder = placeholder;
     
     SEL centerSelector = NSSelectorFromString([NSString stringWithFormat:@"%@%@", @"setCenter", @"Placeholder:"]);
     if ([self respondsToSelector:centerSelector]) {
         BOOL centeredPlaceholder = NO;
         NSMethodSignature *signature = [[UISearchBar class] instanceMethodSignatureForSelector:centerSelector];
         NSInvocation *invocation = [NSInvocation invocationWithMethodSignature:signature];
         [invocation setTarget:self];
         [invocation setSelector:centerSelector];
         [invocation setArgument:&centeredPlaceholder atIndex:2];
         [invocation invoke];
     }
 }
 */

extension UIScrollView {
    open override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isMember(of: UIScrollView.self) {
            
        }
        else {
            self.next?.touchesBegan(touches, with: event)
            if super.responds(to: #selector(touchesBegan(_:with:))) {
                super.touchesBegan(touches, with: event)
            }
        }
    }
    
    open override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isMember(of: UIScrollView.self) {
            
        } else {
            self.next?.touchesMoved(touches, with: event)
            if super.responds(to: #selector(touchesBegan(_:with:))) {
                super.touchesMoved(touches, with: event)
            }
        }
    }
    
    open override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !self.isMember(of: UIScrollView.self) {
            
        } else {
            self.next?.touchesEnded(touches, with: event)
            if super.responds(to: #selector(touchesBegan(_:with:))) {
                super.touchesEnded(touches, with: event)
            }
        }
    }
}
@objc public protocol IOwnerForm {
    @objc func flashWindow()
    @objc(appendSysMessage:) func appendSysMessage(msg: String)
    @objc(addDisplayedViewWithTitle:viewController:) func addDisplayedViewWithTitle(title: String, view: UIView)
    @objc(removeDisplayedViewWithTitle:)func removeDisplayedViewWithTitle(title: String)
    @objc(getDisplayControllerByTitle:)func getDisplayControllerByTitle(title: String)
    @objc(contanisDisplayedViewControllerWithTitle:) func contanisDisplayedViewControllerWithTitle(title: String) -> Bool
}

