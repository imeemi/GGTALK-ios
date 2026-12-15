//
//  FindFirendViewController.h
//  OrayTalk
//
//  Created by ty on 2019/11/8.
//  Copyright © 2019 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
#import <Talkbase/TalkBase-Swift.h>
NS_ASSUME_NONNULL_BEGIN

@interface FindFirendViewController : OrayTalkBaseViewController

@end

@interface UIFriendTableViewCell: UITableViewCell
-(void)setDataModel:(id<IOrayTalkUnit>)unit;
@end
NS_ASSUME_NONNULL_END
