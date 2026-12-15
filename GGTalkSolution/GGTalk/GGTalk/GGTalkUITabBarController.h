//
//UITabBarController.h

//
//  Created by Ping Zhang on 05/06/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "RecentChatListViewController.h"
#import "ContactsListViewController.h"
#import "GroupListViewController.h"
@interface GGTalkUITabBarController : UITabBarController
@property(nonatomic, strong)RecentChatListViewController* recentChatListViewController;
@property(nonatomic, strong)ContactsListViewController* contactsListViewController;
@property(nonatomic, strong)GroupListViewController* groupListViewController;
@end
