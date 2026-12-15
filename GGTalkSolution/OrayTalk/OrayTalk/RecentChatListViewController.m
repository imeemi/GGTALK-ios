//
//  RecentChatListViewController.m
//  OrayTalk
//
//  Created by Ping Zhang on 12/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "RecentChatListViewController.h"
#import "OrayTalkLoginUtility.h"
#import "DefaultLastWordsComputer.h"
#import <Masonry/Masonry.h>
#import <TalkBase/OrayTalkParameter4.h>
#import "OrayTalkLoginUtility.h"
#import <TalkBase/UnhandleMessageBox.h>
@interface RecentChatListViewController ()<RecentListBoxOperationDelegate>
{
    RecentListBox* _recentListBox;
}
@end

@implementation RecentChatListViewController
@synthesize recentListBox = _recentListBox;
-(id)init
{
    if(self = [super init])
    {
        _recentListBox = [[RecentListBox alloc]winitWithCurrentUser:OrayTalkLoginUtility.sharedInstance.clientClobalCache.currentUser];
    }
    return self;
}
-(void)friendRTDataRefreshCompleted
{
    
}

-(void)orayTalkViewDidLoad
{
    _recentListBox.frame = self.view.frame;
    [self.view addSubview:_recentListBox];
    _recentListBox.recentListBoxOperationDelegate = self;
    
    _recentListBox.allowsMultipleSelection = NO;
    DefaultLastWordsComputer<OrayTalkUserEntity*, OrayTalkGroupEntity*, OrayTalkOrganization*>* computer = [[DefaultLastWordsComputer alloc]initByResourceCenter:OrayTalkLoginUtility.sharedInstance.resourceCenter];
    
    [_recentListBox clear];
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        int insertIndex = 0;
        NSArray<OrayTalkRecentEntity*>* recentUnitLIst = [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache getRecentList];
        
        for (OrayTalkRecentEntity* recent in recentUnitLIst) {
            id<IOrayTalkUnit> unit = nil;
            OrayTalkUnitType unitType = [OrayTalkLoginUtility.sharedInstance.resourceCenter.talkBaseHelper recognizeByUnitId:recent.unitId];
            if(unitType == OrayTalkUnitTypeUser)
                unit = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:recent.unitId];
            else if(unitType == OrayTalkUnitTypeGroup)
                unit = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:recent.unitId];
            if(!unit) continue;
            
            NSString* lastWords = [computer getLastWordsByRecentUnitEntity:recent];
            
            [_recentListBox addRecentUnit:unit index:insertIndex lastWords:lastWords chatTime:recent.occureTime unreadCount:(uint)recent.cachedMessageBox.count];
            insertIndex++;
        }
    });
    
    
    _recentListBox.treeFooterView = [[UIView alloc]init];
    
    _recentListBox.separatorInset = UIEdgeInsetsMake(0, 75, 0, 0);
}

-(void)asyncSaveMessageQueueMessage:(id<IOrayTalkUnit>)unit {
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        OrayTalkRecentEntity* entity = [OrayTalkLoginUtility.sharedInstance.clientClobalCache getRecentEntityById:unit.ID unitType:unit.unitType];
        if (entity.cachedMessageBox.count > 0) {
            
            if(entity.unitType == OrayTalkUnitTypeUser) {
                NSArray<OrayTalkParameter4*>* msgList = [(UnhandleFriendMessageBox*)entity.cachedMessageBox removeMessageObjectsFromList];
                
                for(OrayTalkParameter4* item in msgList) {
                    
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter asyncSaveChatMessageRecordFromSource:unit.ID toUnitId:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID
                                         chatContent:item.arg4 unitType:OrayTalkUnitTypeUser];
                    
                    if (item == [msgList lastObject]) {
                        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter setLastWordsRecordToUnitBySpeakUserId:unit.ID toAudience:OrayTalkLoginUtility.sharedInstance.resourceCenter.currentUserID chatContent:item.arg4 chatType:((ChatBoxContent*)item.arg4).chatboxContentType unitType:OrayTalkUnitTypeUser triggerRecentUI:NO];
                    }
                }
                [OrayTalkLoginUtility executeToUpdateUI:^{
                    [self setTotalMessageBadge:OrayTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount];
                }];

            }
            else if(entity.unitType == OrayTalkUnitTypeGroup) {
                NSArray<OrayTalkParameter3*>* msgList = [(UnhandleGroupMessageBox*)entity.cachedMessageBox removeMessageObjectsFromList];
                for (OrayTalkParameter3* item in msgList) {
                    [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter asyncSaveChatMessageRecordFromSource:item.arg1 toUnitId:unit.ID
                                         chatContent:item.arg3 unitType:OrayTalkUnitTypeGroup];
                    
                    if (item == [msgList lastObject]) {
                        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientOutter setLastWordsRecordToUnitBySpeakUserId:item.arg1 toAudience:unit.ID chatContent:item.arg3 chatType:((ChatBoxContent*)item.arg3).chatboxContentType unitType:OrayTalkUnitTypeGroup triggerRecentUI:NO];
                    }
                }
                [OrayTalkLoginUtility executeToUpdateUI:^{
                    [self setTotalMessageBadge:OrayTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount];
                }];
            }
        }
        [OrayTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache removeRecentItemById:unit.ID];
    });
    
}
-(void)deleteRecentChatItem:(ChatListSubItem *)chatItem
{
    [_recentListBox removeUnitById:((id<IOrayTalkUnit>)chatItem.tag).ID];
    id<IOrayTalkUnit> unit = (id<IOrayTalkUnit>)chatItem.tag;
    [self asyncSaveMessageQueueMessage:unit];
    
}
-(void)orayTalkViewWillDisappear:(BOOL)animated
{
}

-(void)setTotalMessageBadge:(NSUInteger)count
{
    if(count > 0)
    {
        self.tabBarItem.badgeValue = [NSString stringWithFormat:@"%lu", (unsigned long)count];
    }
    else
    {
        self.tabBarItem.badgeValue = nil;
    }
}


-(void)orayTalkViewWillAppear:(BOOL)animated
{
    
    self.tabBarController.navigationItem.title = @"会话";
    self.tabBarController.navigationController.navigationBarHidden = NO;
    self.tabBarController.navigationItem.hidesBackButton=YES;
    self.tabBarController.navigationItem.rightBarButtonItem = nil;
    UIColor * color = [UIColor whiteColor];
    //这里我们设置的是颜色，
    NSDictionary * dict = [NSDictionary dictionaryWithObject:color forKey:NSForegroundColorAttributeName];
    //大功告成
    self.navigationController.navigationBar.titleTextAttributes = dict;
    [_recentListBox mas_makeConstraints:^(MASConstraintMaker* make)
     {
        if ( UIDevice.currentDevice.systemVersion.floatValue >= 11.0f) {
            make.top.equalTo(self.mas_topLayoutGuide);
            make.bottom.equalTo(self.mas_bottomLayoutGuide);
        }
        else
        {
            make.top.bottom.equalTo(self.view);
            make.bottom.equalTo(self.view);
        }

         make.left.equalTo(self.view.mas_left);
         make.right.equalTo(self.view.mas_right);
     }];
    
   //[_recentListBox reloadData];
}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
