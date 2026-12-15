//
//  GroupListViewController.h

//
//  Created by Lawrence Zhang on 18/11/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "GGTalkBaseViewController.h"
@interface GroupListViewController : GGTalkBaseViewController
@property(nonatomic, strong)GroupListBox* groupListBox;
-(void)setNewGroupNotifyCount:(NSUInteger)count;
@end
