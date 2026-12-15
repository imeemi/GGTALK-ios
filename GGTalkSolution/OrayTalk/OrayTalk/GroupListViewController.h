//
//  GroupListViewController.h
//  OrayTalk
//
//  Created by Lawrence Zhang on 18/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "OrayTalkBaseViewController.h"
@interface GroupListViewController : OrayTalkBaseViewController
@property(nonatomic, strong)GroupListBox* groupListBox;
-(void)setNewGroupNotifyCount:(NSUInteger)count;
@end
