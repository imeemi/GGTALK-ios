//
//  ApplyGroupViewController.h

//
//  Created by Lawrence Zhang on 2020/12/5.
//  Copyright © 2020 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "GGTalkBaseViewController.h"
#import "GGTalkLoginUtility.h"
#import <TalkBase/TalkBase-Swift.h>
NS_ASSUME_NONNULL_BEGIN

@interface ApplyGroupViewController : GGTalkBaseViewController<UITextViewDelegate>
{
    UITextView* commentField;
}
@property(nonatomic, strong)id<IOrayGroup> group;
@end

NS_ASSUME_NONNULL_END
