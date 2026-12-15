//
//  GlobalResourceManager.swift
//  ESFrameworkBoots
//
//  Created by Lawrence Zhang on 2020/12/23.
//  Copyright © 2020 Lawrence Zhang. All rights reserved.
//

import Foundation
import AVFoundation
import CoreGraphics
import UIKit
import TalkCommon
@objc public class ImageHelper: NSObject {
    
    @objc(convertToGreyFromImage:) static public func convertToGreyFromImage(origin: UIImage!) -> UIImage? {
        let bitmapInfo: CGImageAlphaInfo = CGImageAlphaInfo.none
        let width: CGFloat = origin.size.width
        let height: CGFloat = origin.size.height
        let scale: CGFloat = UIScreen.main.scale
        let colorSpace: CGColorSpace = CGColorSpaceCreateDeviceGray()
        let context: CGContext = CGContext.init(data: nil, width: Int(width * scale), height: Int(height * scale), bitsPerComponent: 8, bytesPerRow: Int(width * scale * 4), space: colorSpace, bitmapInfo: bitmapInfo.rawValue)!
        context.draw(origin.cgImage!, in: CGRect(x: 0, y: 0, width: width*scale, height: height*scale))
        let cgImage: CGImage = context.makeImage()!
        return UIImage(cgImage: cgImage)
    }
}

@objc public class GlobalResourceManager: NSObject {
    @objc(headImageGreyAtIndex:)static public func headImageGreyAtIndex(index: UInt32) -> UIImage? {
        var img: UIImage? = nil
        if(index < _headImagesGreyFileList.count)
        {
            let imagePath: String = _headImagesGreyFileList[Int(index)]
            img = UIImage(contentsOfFile: imagePath)
            img = ImageHelper.convertToGreyFromImage(origin: img)
        }
        
        return img
    }
    
    @objc(getHeadImageByUser:isMine:) static public func getHeadImageByUser(user: IOrayUser, mine: Bool) -> UIImage? {
    
        //let greyImage: Bool = mine ? !user.onlineOrHide : user.offlineOrHide;
        let greyImage: Bool = false
        if(user.headImageIndex >= 0){
            if (user.headImageIndex < _headImagesFileList.count){
                if (greyImage) {
                    return self.headImageGreyAtIndex(index: UInt32(user.headImageIndex))
                }
                else {
                    return self.headImageAtIndex(index: UInt32(user.headImageIndex))
                }
            }
            return self.headImageGreyAtIndex(index: 0)
        }
        else {
            if(greyImage) {
                return user.headImageGrey;
            }
            else {
                return user.headImage;
            }
        }
    }
    @objc(getHeadImageByUser:) static public func getHeadImageByUser(user: IOrayUser) ->UIImage? {
        return self.getHeadImageByUser(user: user, mine: false)
    }
    
    @objc(getHeadImageByUnit:)static public func getHeadImageByUnit(unit:IOrayUnit)->UIImage? {
        if (unit.unitType == OrayUnitType.Group) {
            return UIImage(named: "Group1")
        }
        
        if (unit.unitType == OrayUnitType.Org) {
            return UIImage(named: "org")
        }
        
        
        return self.getHeadImageOnlineByUser(user: unit as? IOrayUser)
    }
    @objc(getHeadImageOnlineByUser:) static public func getHeadImageOnlineByUser(user: IOrayUser?) -> UIImage? {
        if (user == nil) {
            return nil
        }
        
        if user!.headImageIndex >= 0 {
            if user!.headImageIndex < _headImagesFileList.count {
                return self .headImageAtIndex(index: UInt32(user!.headImageIndex))
            }
            
            return self.headImageAtIndex(index: 0)
        }
        
        return user!.headImage
    }
  

    
    static private var _headImagesFileList: [String] = {
        var list: [String]? = FileHelper.getOffspringFilesInPath(path: _headerDir!)
        var picList: [String] = Array()
        for it in list! {
            let name: String = it.lowercased()
            if (name.hasSuffix(".bmp") || name.hasSuffix(".jpg") || name.hasSuffix(".jpeg") || name.hasSuffix("png")) {
                picList.append(_headerDir!.appending("/\(name)"))
            }
        }
        picList.sort(by: { (obj1: String, obj2: String) -> Bool in
            return obj1 < obj2
        })
        return picList
    }()
    static private var _headImagesGreyFileList: [String] = Array()
    @objc static public let emotionImagesDictionary: Dictionary<UInt32, UIImage> = {
        var result: Dictionary<UInt32, UIImage> = Dictionary()
        for index in 0...99 {
            let img: UIImage? = UIImage(named: String(format: "%02d", index))
            if( img != nil) {
                result[UInt32(index)] = img
            }
        }
        
        return result
    }()
    static private var _softwareName: String =  "傲瑞通"
    static private var _resourceDir: String = Bundle.main.path(forResource: "Resources", ofType: "bundle")!
    static private var _headerDir: String? = Bundle.main.path(forResource: "Header", ofType: "bundle")
    static private var _audioFilePath: String = _resourceDir.appending("/ring.wav")
        
    static private var _companyUrl: String = ""
    static private var _groupImage: UIImage?
    static private var _orgImage: UIImage?
    static private var _avplayer: AVAudioPlayer?
    private static var _audioPlayer: AVAudioPlayer? = {
        _avplayer = try? AVAudioPlayer(contentsOf: URL(fileURLWithPath: _audioFilePath))
        _avplayer?.numberOfLoops = 0
        
        _avplayer?.prepareToPlay()
        
        return _avplayer

    }()
    
    @objc public static func getUserStatusName(status: OrayUserStatus) -> String {
        if(status == .Online)
        {
            return  "在线";
        }
        if(status == .Away)
        {
            return "离开";
        }
        
        if(status == .Busy)
        {
            return "忙碌";
        }
        if (status == .DontDisturb)
        {
            return "请勿打扰";
        }
        
        return "隐身或离线";
    }
    
    /*
    @objc static public func getHeadImageOnlineByUser(user: IOrayUser) {
        
    }*/
    
    @objc(headImageAtIndex:) static public func headImageAtIndex(index: UInt32) -> UIImage? {
        var img: UIImage? = nil
        
        if (index < _headImagesFileList.count) {
            let imagePath: String = _headImagesFileList[Int(index)]
            img = UIImage(contentsOfFile: imagePath)
        }
        return img
    }
    
    @objc static public func playNotificationAsync() {
        if !SystemSettings.singleton.playAudio4Message || (_audioPlayer != nil && _audioPlayer!.isPlaying) || _audioFilePath == nil {
            return
        }
        
        DispatchQueue.global(qos: .default).async {
            _audioPlayer?.play()
        }
    }
    
    @objc static public func playCallInAudioAsync() {
        try! AVAudioSession.sharedInstance().setCategory(.playback)
        
        if (self._audioPlayer!.isPlaying) {
            stopCallInAudio()
        }
        print("start play")
        _audioPlayer?.currentTime = 0
        _audioPlayer!.play()
    }
   
    @objc static public func stopCallInAudio() {
        
        if _audioPlayer != nil && _audioPlayer!.isPlaying {
            print("stop play")
            _audioPlayer!.stop()
        }
    }
}
