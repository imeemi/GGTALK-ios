//
//  ApplyGroupViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 2020/12/5.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "OrayTalkBaseViewController.h"
#import "OrayTalkLoginUtility.h"
#import <TalkBase/TalkBase-Swift.h>
NS_ASSUME_NONNULL_BEGIN

@interface ApplyGroupViewController : OrayTalkBaseViewController<UITextViewDelegate>
{
    UITextView* commentField;
}
@property(nonatomic, strong)id<IOrayTalkGroup> group;
@end

NS_ASSUME_NONNULL_END
