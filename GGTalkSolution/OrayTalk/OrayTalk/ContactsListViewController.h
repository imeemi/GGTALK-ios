//
//  FriendsListViewController.h
//  OrayTalk
//
//  Created by Ping Zhang on 13/06/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "OrayTalkBaseViewController.h"
#import <RATreeView/RATreeView.h>
@interface ContactsListViewController : OrayTalkBaseViewController
{
  
}
@property(nonatomic, strong)UnitListBox *friendListBox;
-(void)setNewFriendNotifyCount:(NSUInteger)count;
@property(nonatomic, strong)RecentListViewControllerNotify* notify;
@end
