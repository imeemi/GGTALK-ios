//
//  RecentChatCell.swift
//  OrayTalkGUI
//
//  Created by Lawrence Zhang on 2021/8/8.
//

import Foundation
import UIKit
import SnapKit
import TalkBase
import RATreeView
@objc public class RecentChatCell: UITableViewCell {
    @objc @IBOutlet weak public var chatImage: UIImageView!
    @objc @IBOutlet weak public var chatOwnerTitle: UILabel!
    @objc @IBOutlet weak public var latestChatTime: UILabel!
    @objc @IBOutlet weak public var latestWords: UILabel!
    @objc @IBOutlet weak public var unreadCount: UILabel!
    
    @objc(treeViewCellWith:withIdentifier:) public static func treeViewCellWith(treeView: RATreeView, identifier: String) -> RecentChatCell?{
        var cell: RecentChatCell? = treeView.dequeueReusableCell(withIdentifier: identifier) as? RecentChatCell
        if cell == nil {
            let frameworkBundle: Bundle = Bundle(for: Self.self)
            cell = frameworkBundle.loadNibNamed("RecentChatCell", owner: self, options: nil)?.first as? RecentChatCell
        }
        
        return cell
    }
    
    private func mergeImage(headerImage: UIImage?, statusImage: UIImage?) -> UIImage?{
        if statusImage == nil || headerImage == nil {
            return headerImage
        }
        
        UIGraphicsBeginImageContext(headerImage!.size)
        headerImage!.draw(in: CGRect(x: 0, y: 0, width: headerImage!.size.width, height: headerImage!.size.height))
        statusImage!.draw(in: CGRect(x: headerImage!.size.width * 3 / 5, y: headerImage!.size.width * 3 / 5, width: 50, height: 50))
        let result: UIImage? = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return result;
    }
    
    private func setHeaderImage(item: ChatListSubItem) -> UIImage?{
        let unit: IOrayTalkUnit = item.tag as! IOrayTalkUnit
        if unit.isUser {
            return GlobalResourceManager.getHeadImageByUser(user: unit as! IOrayTalkUser)
        }
        else {
            var statusImage: UIImage? = nil
            if item.chatStatus == .Busy {
                statusImage = UIImage(named: "busy")
            }
            else if item.chatStatus == .Away {
                statusImage = UIImage(named: "away")
            }
            else if item.chatStatus == .DontDisturb {
                statusImage = UIImage(named: "notDistribute")
            }
            
            return self.mergeImage(headerImage: item.headImage, statusImage: statusImage)
        }
    }
    
    private func convertTimeToString(myDate: Date?) -> String {
        if myDate == nil {
            return ""
        }
        
        let currentDate: Date = Date()
        let format: DateFormatter = DateFormatter()
        if myDate!.isThisYear {
            if myDate!.isToday {
                format.dateFormat = "aaa hh:mm:ss"
                format.amSymbol = "上午"
                format.pmSymbol = "下午"
            }
            else if myDate!.isYesterday {
                format.dateFormat = "昨天 hh:mm"
            }
            else if myDate!.isTheDayBeforeYesterday {
                format.dateFormat = "前天 hh:mm";
            }
            else {
                //如果和今天是同一个星期
                if myDate!.sameWeekWithDateInThisYear(date: currentDate) {
                    return myDate!.weekdayInChinese
                }
                else {
                    format.dateFormat = "yy-MM-dd hh:mm";
                }
            }
            
        } else {
            format.dateFormat = "yy-MM-dd hh:mm";
        }
        
        return format.string(from: myDate!)
    }
    
    @objc(setWithItem:) public func setWithItem(item: ChatListSubItem) {
        self.chatImage!.image = self.setHeaderImage(item: item)
        self.chatOwnerTitle.text = item.displayName
        self.latestChatTime.text = self.convertTimeToString(myDate: item.latestChatTime)
        self.chatImage!.snp.remakeConstraints({maker in
            maker.left.equalTo(5)
            maker.width.height.equalTo(50)
            maker.centerY.equalTo(self.snp.centerY)
        })
        self.chatImage!.layer.cornerRadius = 25
        self.chatImage!.layer.masksToBounds = true
        
        self.latestChatTime.font = UIFont.systemFont(ofSize: 11)
        self.latestChatTime.textColor = UIColor(displayP3Red: 190.0/255.0, green: 196/255.0, blue: 202/255.0, alpha: 1.0)
        self.latestChatTime.snp.remakeConstraints({maker in
            maker.width.equalTo(self.getStringWidth(str: self.latestChatTime.text!, font: self.latestChatTime.font) + 5)
            maker.trailing.equalTo(-15)
            maker.top.equalTo(16)
        })
        self.chatOwnerTitle.font = UIFont.systemFont(ofSize: 14)
        self.chatOwnerTitle.lineBreakMode = .byTruncatingTail
        self.chatOwnerTitle.numberOfLines = 1
        self.chatOwnerTitle.textColor = UIColor(displayP3Red: 34/255.0, green: 34/255.0, blue: 34/255.0, alpha: 1.0)
        self.chatOwnerTitle.snp.remakeConstraints({maker in
            maker.top.equalTo(17)
            maker.leading.equalTo(self.chatImage!.snp.trailing).offset(10)
            maker.trailing.equalTo(self.latestChatTime.snp.leading).offset(-10)
        })
        if item.unreadCount == 0 {
            self.unreadCount.isHidden = true
        }
        else {
            self.unreadCount.isHidden = false
            self.unreadCount.font = UIFont.systemFont(ofSize: 11)
            self.unreadCount.text = "\(item.unreadCount > 99 ? 99 : item.unreadCount)"
            self.unreadCount.backgroundColor = UIColor.red
            self.unreadCount.textColor = UIColor.white
            self.unreadCount.textAlignment = .center
            self.unreadCount.snp.remakeConstraints({maker in
                maker.bottom.equalTo(-13)
                maker.right.equalTo(-16)
                maker.width.height.equalTo(15)
            })
            self.unreadCount.layer.cornerRadius = 7.5
            self.unreadCount.layer.masksToBounds = true
        }
        self.latestWords.text = item.lastWords
        self.latestWords.font = UIFont.systemFont(ofSize: 12)
        self.latestWords.textColor = UIColor(displayP3Red: 145/255.0, green: 146/255.0, blue: 152/255.0, alpha: 1.0)
        self.latestWords.numberOfLines = 1
        self.latestWords.snp.remakeConstraints({maker in
            maker.bottom.equalTo(-15)
            maker.leading.equalTo(self.chatImage!.snp.trailing).offset(10)
            if item.unreadCount > 0 {
                maker.trailing.equalTo(self.unreadCount.snp.leading).offset(-6)
            }
            else {
                maker.trailing.equalTo(self).offset(-15)
            }
        })
        self.setNeedsUpdateConstraints()
        self.updateConstraintsIfNeeded()
    }
    
    private func getStringWidth(str: String, font: UIFont) -> CGFloat {
        let size: CGSize = str.size(withAttributes: [.font: font])
        return size.width
    }
}



// MARK:- 一、Date 基本的扩展
public extension Date {
    // MARK: 1.1、获取当前 秒级 时间戳 - 10 位
    /// 获取当前 秒级 时间戳 - 10 位
    static var secondStamp : String {
        let timeInterval: TimeInterval = Self().timeIntervalSince1970
        return "\(Int(timeInterval))"
    }

    // MARK: 1.2、获取当前 毫秒级 时间戳 - 13 位
    /// 获取当前 毫秒级 时间戳 - 13 位
    static var milliStamp : String {
        let timeInterval: TimeInterval = Self().timeIntervalSince1970
        let millisecond = CLongLong(round(timeInterval*1000))
        return "\(millisecond)"
   }

    // MARK: 1.3、获取当前的时间 Date
    /// 获取当前的时间 Date
    static var currentDate : Date {
        return Self()
    }

    // MARK: 1.4、从 Date 获取年份
    /// 从 Date 获取年份
    var year: Int {
        return Calendar.current.component(Calendar.Component.year, from: self)
    }

    // MARK: 1.5、从 Date 获取月份
    /// 从 Date 获取年份
    var month: Int {
        return Calendar.current.component(Calendar.Component.month, from: self)
    }

    // MARK: 1.6、从 Date 获取 日
    /// 从 Date 获取 日
    var day: Int {
        return Calendar.current.component(.day, from: self)
    }

    // MARK: 1.7、从 Date 获取 小时
    /// 从 Date 获取 日
    var hour: Int {
        return Calendar.current.component(.hour, from: self)
    }

    // MARK: 1.8、从 Date 获取 分钟
    /// 从 Date 获取 分钟
    var minute: Int {
        return Calendar.current.component(.minute, from: self)
    }

    // MARK: 1.9、从 Date 获取 秒
    /// 从 Date 获取 秒
    var second: Int {
        return Calendar.current.component(.second, from: self)
    }

    // MARK: 1.9、从 Date 获取 毫秒
    /// 从 Date 获取 毫秒
    var nanosecond: Int {
        return Calendar.current.component(.nanosecond, from: self)
    }

    // MARK: 1.10、从日期获取 星期(英文)
    /// 从日期获取 星期
    var weekdayInEnglish: String {
        let format: DateFormatter = DateFormatter()
        format.dateFormat = "EEEE"
        return format.string(from: self)
    }
    
    var weekdayInChinese: String {
        let format: DateFormatter = DateFormatter()
        format.dateFormat = "yyyy-MM-dd"
        let myCalendar = Calendar(identifier: .gregorian)
        let weekDay: Int = myCalendar.component(.weekday, from: self)

        return format.standaloneWeekdaySymbols[weekDay]
    }

    // MARK: 1.11、从日期获取 月(英文)
    /// 从日期获取 月(英文)
    var monthAsString: String {
        let format: DateFormatter = DateFormatter()
        format.dateFormat = "MMMM"
        return format.string(from: self)
    }
    
    var weekIndexInYear: UInt {
        guard let calendar = NSCalendar(identifier: NSCalendar.Identifier.gregorian) else {
                   return 0
        }
        let components = calendar.components([.weekOfYear,.weekOfMonth,.weekday,.weekdayOrdinal], from: self)
        return UInt(components.weekOfYear!)
    }
    
    func sameWeekWithDateInThisYear(date: Date) -> Bool {
        if self.isThisYear && date.isThisYear {
            if self.weekIndexInYear == date.weekIndexInYear {
                return true
            }
        }
        return false
    }
}
//MARK: - 二、时间格式的转换
public extension Date {

    // MARK: 2.1、时间戳 按照对应的格式 转化为 对应时间的字符串，支持10位 和 13位
    /// 时间戳 按照对应的格式 转化为 对应时间的字符串，支持10位 和 13位 如：1603849053 按照 "yyyy-MM-dd HH:mm:ss" 转化后为：2020-10-28 09:37:33
    /// - Parameters:
    ///   - timestamp: 时间戳
    ///   - format: 格式
    /// - Returns: 对应时间的字符串
    static func timestampToFormatterTimeString(timestamp: String, format: String = "yyyy-MM-dd HH:mm:ss") -> String {
        // 时间戳转为Date
        let date = timestampToFormatterDate(timestamp: timestamp)
        let dateFormatter = DateFormatter()
        // 设置 dateFormat
        dateFormatter.dateFormat = format
        // 按照dateFormat把Date转化为String
        return dateFormatter.string(from: date)
    }

    // MARK: 2.2、时间戳 转 Date, 支持 10 位 和 13 位
    /// 时间戳 转 Date, 支持 10 位 和 13 位
    /// - Parameter timestamp: 时间戳
    /// - Returns: 返回 Date
    static func timestampToFormatterDate(timestamp: String) -> Date {
        guard timestamp.count == 10 ||  timestamp.count == 13 else {
            #if DEBUG
            fatalError("时间戳位数不是 10 也不是 13")
            #else
            return Date()
            #endif
        }
        
        let timestampValue = timestamp.count == 10 ? Double(timestamp)! : Double(timestamp)! / 1000
        // 时间戳转为Date
        let date = Date(timeIntervalSince1970: timestampValue)
        return date
    }

    // MARK: 2.3、Date 转换为相应格式的时间字符串，如 Date 转为 2020-10-28
    /// Date 转换为相应格式的字符串，如 Date 转为 2020-10-28
    /// - Parameter format: 转换的格式
    /// - Returns: 返回具体的字符串
    func toformatterTimeString(formatter: String = "yyyy-MM-dd HH:mm:ss") -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.timeZone = TimeZone.autoupdatingCurrent
        dateFormatter.dateFormat = formatter
        return dateFormatter.string(from: self)
    }

    // MARK: 2.4、带格式的时间转 时间戳，支持返回 13位 和 10位的时间戳
    /// 带格式的时间转 时间戳，支持返回 13位 和 10位的时间戳，时间字符串和时间格式必须保持一致
    /// - Parameters:
    ///   - timeString: 时间字符串，如：2020-10-26 16:52:41
    ///   - formatter: 时间格式，如：yyyy-MM-dd HH:mm:ss
    ///   - timestampType: 返回的时间戳类型，默认是秒 10 为的时间戳字符串
    /// - Returns: 返回转化后的时间戳
    static func formatterTimeStringToTimestamp(timesString: String, formatter: String, timestampType: TimestampType = .second) -> String {
        let date = formatterTimeStringToDate(timesString: timesString, formatter: formatter)
        if timestampType == .second {
            return "\(Int(date.timeIntervalSince1970))"
        }
        return "\(Int((date.timeIntervalSince1970) * 1000))"
    }

    // MARK: 2.5、带格式的时间转 Date，支持返回 13位 和 10位的时间戳
    /// 带格式的时间转 Date，支持返回 13位 和 10位的时间戳
    /// - Parameters:
    ///   - timesString: 时间字符串
    ///   - formatter: 格式
    /// - Returns: 返回 Date
    static func formatterTimeStringToDate(timesString: String, formatter: String) -> Date {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = formatter
        guard let date = dateFormatter.date(from: timesString) else {
            #if DEBUG
            fatalError("时间有问题")
            #else
            return Date()
            #endif
        }
        return date
    }
}

public enum TimestampType: Int {
    // 秒
    case second
    // 毫秒
    case millisecond
}

public extension Date {

    // MARK: 3.1、今天的日期
    /// 今天的日期
    var todayDate: Date {
        return Date()
    }

    // MARK: 3.2、昨天的日期
    /// 昨天的日期
    var yesterDayDate: Date? {
        return adding(day: -1)
    }

    // MARK: 3.3、明天的日期
    /// 明天的日期
    var tomorrowDate: Date? {
        return adding(day: 1)
    }

    // MARK: 3.4、前天的日期
    /// 前天的日期
    var theDayBeforYesterDayDate: Date? {
        return adding(day: -2)
    }

    // MARK: 3.5、后天的日期
    /// 后天的日期
    var theDayAfterYesterDayDate: Date? {
        return adding(day: 2)
    }

    // MARK: 3.6、是否为今天（只比较日期，不比较时分秒）
    /// 是否为今天（只比较日期，不比较时分秒）
    /// - Returns: bool
    var isToday: Bool {
        let date = Date()
        if self.toformatterTimeString(formatter: "yyyyMMdd") == date.toformatterTimeString(formatter: "yyyyMMdd") {
            return true
        }
        return false
    }

    // MARK: 3.7、是否为昨天
    /// 是否为昨天
    var isYesterday: Bool {
        // 1.先拿到昨天的 date
        guard let date = Date().yesterDayDate else {
            return false
        }
        // 2.比较当前的日期和昨天的日期
        return isSameYeaerMountDay(date)
    }

    // MARK: 3.8、是否为前天
    /// 是否为前天
    var isTheDayBeforeYesterday: Bool  {
        // 1.先拿到前天的 date
        guard let date = Date().theDayBeforYesterDayDate else {
            return false
        }
        // 2.比较当前的日期和昨天的日期
        return isSameYeaerMountDay(date)
    }

    // MARK: 3.9、是否为今年
    /// 是否为今年
    var isThisYear: Bool  {
        let calendar = Calendar.current
        let nowCmps = calendar.dateComponents([.year], from: Date())
        let selfCmps = calendar.dateComponents([.year], from: self)
        let result = nowCmps.year == selfCmps.year
        return result
    }

    // MARK: 3.10、是否为 同一年 同一月 同一天
    /// 是否为  同一年  同一月 同一天
    /// - Returns: bool
    var isSameYearMonthDayWithToday: Bool {
        return isSameYeaerMountDay(Date())
    }

    /// 日期的加减操作
    /// - Parameter day: 天数变化
    /// - Returns: date
    private func adding(day: Int) -> Date? {
        return Calendar.current.date(byAdding: DateComponents(day:day), to: self)
    }

    /// 是否为  同一年  同一月 同一天
    /// - Parameter date: date
    /// - Returns: 返回bool
    private func isSameYeaerMountDay(_ date: Date) -> Bool {
        let com = Calendar.current.dateComponents([.year, .month, .day], from: self)
        let comToday = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return (com.day == comToday.day &&
            com.month == comToday.month &&
        com.year == comToday.year )
    }
}


