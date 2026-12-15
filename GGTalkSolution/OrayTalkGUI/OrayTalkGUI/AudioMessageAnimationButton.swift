//
//  AudioMessageAnimationButton.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/22.
//

import Foundation
import UIKit
@objc public class AudioMessageAnimationButton: UIButton {
    private var playingAnimation: Bool = false
    
    private static var _activePlayingButton: AudioMessageAnimationButton?
    @objc public static var activePlayingButton: AudioMessageAnimationButton? {
        set {
            self.withStaticLock(audioMessageAnimationButtonLock, f: {
              _activePlayingButton = newValue
            })
        }
        get {
            var tmp: AudioMessageAnimationButton? = nil
            self.withStaticLock(audioMessageAnimationButtonLock, f: {
                tmp = _activePlayingButton
            })
            return tmp
        }
    }
    private static var audioMessageAnimationButtonLock = NSLock()
    
    @objc public func startImageAnimation() {
        if !playingAnimation {
            playingAnimation = true
            self.imageView?.startAnimating()
        }
    }
    
    @objc(stopImageAnimation:) public func stopImageAnimation(callback: (() -> Void)?) {
        if playingAnimation {
            playingAnimation = false
            self.imageView?.stopAnimating()
        }
        
        if callback != nil {
            callback!()
        }
    }
    @objc public var animationImageArray: Array<UIImage>? {
        set {
            if newValue != nil {
                self.imageView?.animationImages = Array(newValue!)
                self.imageView?.animationDuration = 1
                self.imageView?.animationRepeatCount = 0
            }
            
        }
        get {
            return self.imageView?.animationImages
        }
    }
}


@objc public class SelectedUserCollectionViewCell: UICollectionViewCell {
    @objc public var headImage: UIImageView?
}
