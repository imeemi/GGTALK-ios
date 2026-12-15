//
//  RecentChatListViewController.m

//
//  Created by Ping Zhang on 12/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import "RecentChatListViewController.h"
#import "GGTalkLoginUtility.h"
#import "DefaultLastWordsComputer.h"
#import <Masonry/Masonry.h>
#import <TalkBase/OrayParameter4.h>
#import "GGTalkLoginUtility.h"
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
        _recentListBox = [[RecentListBox alloc]winitWithCurrentUser:GGTalkLoginUtility.sharedInstance.clientClobalCache.currentUser];
    }
    return self;
}
-(void)friendRTDataRefreshCompleted
{
    
}

-(void)ggTalkViewDidLoad
{
    _recentListBox.frame = self.view.frame;
    [self.view addSubview:_recentListBox];
    _recentListBox.recentListBoxOperationDelegate = self;
    
    _recentListBox.allowsMultipleSelection = NO;
    DefaultLastWordsComputer<GGTalkUserEntity*, GGTalkGroupEntity*, GGTalkOrganization*>* computer = [[DefaultLastWordsComputer alloc]initByResourceCenter:GGTalkLoginUtility.sharedInstance.resourceCenter];
    
    [_recentListBox clear];
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        int insertIndex = 0;
        NSArray<OrayRecentEntity*>* recentUnitLIst = [GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache getRecentList];
        
        for (OrayRecentEntity* recent in recentUnitLIst) {
            id<IOrayUnit> unit = nil;
            OrayUnitType unitType = [GGTalkLoginUtility.sharedInstance.resourceCenter.talkBaseHelper recognizeByUnitId:recent.unitId];
            if(unitType == OrayUnitTypeUser)
                unit = [GGTalkLoginUtility.sharedInstance.clientClobalCache getUserByID:recent.unitId];
            else if(unitType == OrayUnitTypeGroup)
                unit = [GGTalkLoginUtility.sharedInstance.clientClobalCache getGroupByID:recent.unitId];
            if(!unit) continue;
            
            NSString* lastWords = [computer getLastWordsByRecentUnitEntity:recent];
            
            [_recentListBox addRecentUnit:unit index:insertIndex lastWords:lastWords chatTime:recent.occureTime unreadCount:(uint)recent.cachedMessageBox.count];
            insertIndex++;
        }
    });
    
    
    _recentListBox.treeFooterView = [[UIView alloc]init];
    
    _recentListBox.separatorInset = UIEdgeInsetsMake(0, 75, 0, 0);
}

-(void)asyncSaveMessageQueueMessage:(id<IOrayUnit>)unit {
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        OrayRecentEntity* entity = [GGTalkLoginUtility.sharedInstance.clientClobalCache getRecentEntityById:unit.ID unitType:unit.unitType];
        if (entity.cachedMessageBox.count > 0) {
            
            if(entity.unitType == OrayUnitTypeUser) {
                NSArray<OrayParameter4*>* msgList = [(UnhandleFriendMessageBox*)entity.cachedMessageBox removeMessageObjectsFromList];
                
                for(OrayParameter4* item in msgList) {
                    
                    [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter asyncSaveChatMessageRecordFromSource:unit.ID toUnitId:GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID
                                         chatContent:item.arg4 unitType:OrayUnitTypeUser];
                    
                    if (item == [msgList lastObject]) {
                        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter setLastWordsRecordToUnitBySpeakUserId:unit.ID toAudience:GGTalkLoginUtility.sharedInstance.resourceCenter.currentUserID chatContent:item.arg4 chatType:((ChatBoxContent*)item.arg4).chatboxContentType unitType:OrayUnitTypeUser triggerRecentUI:NO];
                    }
                }
                [GGTalkLoginUtility executeToUpdateUI:^{
                    [self setTotalMessageBadge:GGTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount];
                }];

            }
            else if(entity.unitType == OrayUnitTypeGroup) {
                NSArray<OrayParameter3*>* msgList = [(UnhandleGroupMessageBox*)entity.cachedMessageBox removeMessageObjectsFromList];
                for (OrayParameter3* item in msgList) {
                    [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter asyncSaveChatMessageRecordFromSource:item.arg1 toUnitId:unit.ID
                                         chatContent:item.arg3 unitType:OrayUnitTypeGroup];
                    
                    if (item == [msgList lastObject]) {
                        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientOutter setLastWordsRecordToUnitBySpeakUserId:item.arg1 toAudience:unit.ID chatContent:item.arg3 chatType:((ChatBoxContent*)item.arg3).chatboxContentType unitType:OrayUnitTypeGroup triggerRecentUI:NO];
                    }
                }
                [GGTalkLoginUtility executeToUpdateUI:^{
                    [self setTotalMessageBadge:GGTalkLoginUtility.sharedInstance.clientClobalCache.originUserLocalPersistence.recentMessagesCount];
                }];
            }
        }
        [GGTalkLoginUtility.sharedInstance.resourceCenter.clientGlobalCache removeRecentItemById:unit.ID];
    });
    
}
-(void)deleteRecentChatItem:(ChatListSubItem *)chatItem
{
    [_recentListBox removeUnitById:((id<IOrayUnit>)chatItem.tag).ID];
    id<IOrayUnit> unit = (id<IOrayUnit>)chatItem.tag;
    [self asyncSaveMessageQueueMessage:unit];
    
}
-(void)ggTalkViewWillDisappear:(BOOL)animated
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


-(void)ggTalkViewWillAppear:(BOOL)animated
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
